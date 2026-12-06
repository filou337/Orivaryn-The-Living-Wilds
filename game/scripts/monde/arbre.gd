class_name Arbre
extends StaticBody2D
## Un arbre : tronc + feuillage qui ondule au vent, feuilles qui tombent de temps en temps,
## feuillage à moitié transparent quand le héros passe derrière.
## Fiche : docs/fiches/arbre.md — images : assets/sprites/decors/arbres/<espece>_<taille>_*.png
##
## L'origine est au pied du tronc (bas de l'image).

const DUREE_IMAGE_VENT := 0.45   # secondes par image d'ondulation
const OPACITE_DERRIERE := 0.45   # opacité du feuillage quand le héros est derrière
## Couleurs des feuilles qui tombent, par espèce.
const FEUILLES := {
	"chene": [Color("7E8F55"), Color("A7B067")],                   # vert tendre, vert lumière
	"bouleau": [Color("A7B067"), Color("E3CD8B"), Color("7E8F55")],  # vert lumière, sable, vert tendre
}
## Hauteur du tronc visible sous le feuillage, en pixels (sert à savoir où commence le feuillage).
const TRONC_VISIBLE := {"grand": 26, "petit": 16}
## Taille de la collision (base du tronc), par espèce et par taille.
const COLLISION := {
	"chene": {"grand": Vector2(10, 4), "petit": Vector2(6, 3)},
	"bouleau": {"grand": Vector2(6, 3), "petit": Vector2(4, 2)},
}

var espece := "chene"
var taille := "grand"

var _tronc: Sprite2D
var _feuillage: Sprite2D
var _couche_feuilles: Node2D
var _vent := 0.0
var _prochaine_feuille := 0.0
## Feuilles en train de tomber : { "pos", "age", "sol" (hauteur où elle se pose) }
var _feuilles: Array[Dictionary] = []


func _init(quelle_espece := "chene", quelle_taille := "grand") -> void:
	espece = quelle_espece
	taille = quelle_taille


func _ready() -> void:
	var chemin := "res://assets/sprites/decors/arbres/%s_%s_" % [espece, taille]
	_tronc = _creer_sprite(load(chemin + "tronc.png"), 1)
	_feuillage = _creer_sprite(load(chemin + "feuillage.png"), 4)
	_couche_feuilles = Node2D.new()
	_couche_feuilles.draw.connect(_dessiner_feuilles)
	add_child(_tronc)
	add_child(_feuillage)
	add_child(_couche_feuilles)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = COLLISION[espece][taille]
	forme.shape = rectangle
	forme.position = Vector2(0, -rectangle.size.y / 2)
	add_child(forme)
	_vent = randf() * 4.0  # chaque arbre ondule à son propre rythme
	_prochaine_feuille = randf_range(2.0, 12.0)


func _process(delta: float) -> void:
	_vent += delta / DUREE_IMAGE_VENT
	_feuillage.frame = int(_vent) % 4
	_regler_transparence(delta)
	_faire_tomber_feuilles(delta)


func _regler_transparence(delta: float) -> void:
	var cible := 1.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.position.y < position.y:
		var largeur := _feuillage.texture.get_width() / 4.0
		var hauteur := float(_feuillage.texture.get_height())
		var zone := Rect2(position + Vector2(-largeur / 2, -hauteur), Vector2(largeur, hauteur - TRONC_VISIBLE[taille]))
		if zone.has_point(heros.position + Vector2(0, -8)):
			cible = OPACITE_DERRIERE
	_feuillage.modulate.a = move_toward(_feuillage.modulate.a, cible, 3.0 * delta)


func _faire_tomber_feuilles(delta: float) -> void:
	_prochaine_feuille -= delta
	if _prochaine_feuille <= 0.0:
		_prochaine_feuille = randf_range(5.0, 14.0)
		var largeur := _feuillage.texture.get_width() / 4.0
		_feuilles.append({
			"pos": Vector2(randf_range(-largeur * 0.35, largeur * 0.35), -TRONC_VISIBLE[taille] - randf_range(0, 8)),
			"age": 0.0, "sol": randf_range(-2.0, 5.0), "couleur": FEUILLES[espece].pick_random()})
	for feuille in _feuilles:
		feuille.age += delta
		if feuille.pos.y < feuille.sol:
			feuille.pos += Vector2(sin(feuille.age * 3.0) * 10.0, 14.0) * delta
	_feuilles = _feuilles.filter(func(f): return f.age < 9.0)  # elle disparaît après un moment au sol
	_couche_feuilles.queue_redraw()


func _dessiner_feuilles() -> void:
	for feuille in _feuilles:
		var opacite := clampf(9.0 - feuille.age, 0.0, 1.0)
		_couche_feuilles.draw_rect(Rect2(feuille.pos.round(), Vector2(2, 1)), Color(feuille.couleur, opacite))


## Ombre au sol (dessinée sous le tronc et le feuillage).
func _draw() -> void:
	var rayon := 12.0 if taille == "grand" else 7.0
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), rayon, rayon * 0.3), Color("2A2620", 0.3))


func _creer_sprite(texture: Texture2D, images: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = images
	sprite.centered = false
	sprite.offset = Vector2(-texture.get_width() / images / 2.0, -texture.get_height())
	return sprite
