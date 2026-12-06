class_name Rocher
extends StaticBody2D
## Un rocher : caillou, rocher moyen, gros rocher ou affleurement de silex.
## Le gros rocher devient à moitié transparent quand le héros est derrière (cachette).
## Fiche : docs/fiches/rocher.md — images : assets/sprites/decors/rochers/
##
## L'origine est au pied du rocher (bas de l'image).

const OPACITE_DERRIERE := 0.45

## Réglages de chaque sorte : image(s), collision (Vector2.ZERO = aucune), cachette ou non.
const SORTES := {
	"caillou": {"images": ["caillou_1", "caillou_2", "caillou_3"], "collision": Vector2.ZERO, "cachette": false},
	"moyen": {"images": ["rocher_moyen_1", "rocher_moyen_2"], "collision": Vector2(12, 5), "cachette": false},
	"gros": {"images": ["gros_rocher"], "collision": Vector2(26, 8), "cachette": true},
	"silex": {"images": ["silex"], "collision": Vector2(11, 5), "cachette": false},
	# Rocher dans l'eau : l'eau bloque déjà le passage ; 2 images de remous qui alternent.
	"eau": {"images": ["../eau/rocher_eau"], "collision": Vector2.ZERO, "cachette": false, "remous": true},
}
const DUREE_IMAGE_REMOUS := 0.6

var sorte := "moyen"

var _sprite: Sprite2D
var _temps := 0.0


func _init(quelle_sorte := "moyen") -> void:
	sorte = quelle_sorte


func _ready() -> void:
	var reglages: Dictionary = SORTES[sorte]
	# Variante choisie selon la position : toujours la même au même endroit.
	var images: Array = reglages.images
	var numero := absi(int(position.x) * 7 + int(position.y) * 13) % images.size()
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/rochers/%s.png" % images[numero])
	_sprite.centered = false
	if reglages.get("remous", false):
		_sprite.hframes = 2
	_sprite.offset = Vector2(-_sprite.texture.get_width() / _sprite.hframes / 2.0, -_sprite.texture.get_height())
	add_child(_sprite)
	var taille: Vector2 = reglages.collision
	if taille != Vector2.ZERO:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = taille
		forme.shape = rectangle
		forme.position = Vector2(0, -taille.y / 2)
		add_child(forme)
	set_process(reglages.cachette or reglages.get("remous", false))
	if sorte == "caillou":
		add_child(Recoltable.new("caillou", 6))  # les cailloux se ramassent à la main


func _process(delta: float) -> void:
	if SORTES[sorte].get("remous", false):
		_temps += delta
		_sprite.frame = int(_temps / DUREE_IMAGE_REMOUS) % 2
		return
	var cible := 1.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.position.y < position.y:
		var taille := _sprite.texture.get_size()
		var zone := Rect2(position + Vector2(-taille.x / 2, -taille.y), taille)
		if zone.has_point(heros.position + Vector2(0, -6)):
			cible = OPACITE_DERRIERE
	_sprite.modulate.a = move_toward(_sprite.modulate.a, cible, 3.0 * delta)


## Récolté (cailloux seulement) : il disparaît, puis repousse plus tard.
func quand_recolte() -> void:
	visible = false


func quand_repousse() -> void:
	visible = true


## Ombre au sol, sous le rocher.
func _draw() -> void:
	var rayon := {"caillou": 0.0, "moyen": 8.0, "gros": 16.0, "silex": 7.0, "eau": 0.0}[sorte] as float
	if rayon > 0.0:
		draw_colored_polygon(Decor.ellipse(Vector2(0, -1), rayon, rayon * 0.25), Color("2A2620", 0.3))
