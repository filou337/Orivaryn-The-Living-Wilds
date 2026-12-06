class_name Arbre
extends StaticBody2D
## Un arbre : tronc + feuillage qui ondule au vent, feuilles (ou pommes de pin) qui tombent de temps en temps,
## feuillage à moitié transparent quand le héros passe derrière.
## Fiche : docs/fiches/arbre.md — images : assets/sprites/decors/arbres/<espece>_<taille>_*.png
##
## L'origine est au pied du tronc (bas de l'image).

const DUREE_IMAGE_VENT := 0.45   # secondes par image d'ondulation
const OPACITE_DERRIERE := 0.45   # opacité du feuillage quand le héros est derrière
## Réglages de chaque espèce :
## - collision : taille de la base du tronc, par taille d'arbre
## - tronc_visible : hauteur de tronc visible sous le feuillage (pixels), pour la transparence
## - chute : ce qui tombe de l'arbre (feuilles ou pommes de pin) : couleurs, taille en pixels,
##   délai entre deux chutes (min, max), balancement pendant la chute, durée au sol
const ESPECES := {
	"chene": {
		"collision": {"grand": Vector2(10, 4), "petit": Vector2(6, 3)},
		"tronc_visible": {"grand": 26, "petit": 16},
		"chute": {"couleurs": [Color("7E8F55"), Color("A7B067")], "taille": Vector2(2, 1),
			"delai": Vector2(5, 14), "balancement": 10.0, "duree": 9.0},
	},
	"bouleau": {
		"collision": {"grand": Vector2(6, 3), "petit": Vector2(4, 2)},
		"tronc_visible": {"grand": 26, "petit": 17},
		"chute": {"couleurs": [Color("A7B067"), Color("E3CD8B"), Color("7E8F55")], "taille": Vector2(2, 1),
			"delai": Vector2(5, 14), "balancement": 10.0, "duree": 9.0},
	},
	"pin": {
		"collision": {"grand": Vector2(8, 4), "petit": Vector2(4, 3)},
		"tronc_visible": {"grand": 12, "petit": 7},
		"chute": {"couleurs": [Color("6E4A38"), Color("8F6243")], "taille": Vector2(2, 2),
			"delai": Vector2(20, 45), "balancement": 0.0, "duree": 25.0},
	},
	"saule": {
		"collision": {"grand": Vector2(8, 4), "petit": Vector2(6, 3)},
		"tronc_visible": {"grand": 6, "petit": 4},  # les rideaux descendent presque jusqu'au sol
		"chute": {"couleurs": [Color("5D7052"), Color("B3AC9E"), Color("7E8F55")], "taille": Vector2(1, 2),
			"delai": Vector2(6, 14), "balancement": 8.0, "duree": 9.0},
	},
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
	rectangle.size = ESPECES[espece].collision[taille]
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
		var zone := Rect2(position + Vector2(-largeur / 2, -hauteur), Vector2(largeur, hauteur - ESPECES[espece].tronc_visible[taille]))
		if zone.has_point(heros.position + Vector2(0, -8)):
			cible = OPACITE_DERRIERE
	_feuillage.modulate.a = move_toward(_feuillage.modulate.a, cible, 3.0 * delta)


func _faire_tomber_feuilles(delta: float) -> void:
	var chute: Dictionary = ESPECES[espece].chute
	_prochaine_feuille -= delta
	if _prochaine_feuille <= 0.0:
		_prochaine_feuille = randf_range(chute.delai.x, chute.delai.y)
		var largeur := _feuillage.texture.get_width() / 4.0
		_feuilles.append({
			"pos": Vector2(randf_range(-largeur * 0.35, largeur * 0.35), -ESPECES[espece].tronc_visible[taille] - randf_range(0, 8)),
			"age": 0.0, "sol": randf_range(-2.0, 5.0), "couleur": chute.couleurs.pick_random()})
	for feuille in _feuilles:
		feuille.age += delta
		if feuille.pos.y < feuille.sol:
			feuille.pos += Vector2(sin(feuille.age * 3.0) * chute.balancement, 14.0 + 30.0 * float(chute.balancement == 0.0)) * delta
	_feuilles = _feuilles.filter(func(f): return f.age < chute.duree)  # disparaît après un moment au sol
	_couche_feuilles.queue_redraw()


func _dessiner_feuilles() -> void:
	var chute: Dictionary = ESPECES[espece].chute
	for feuille in _feuilles:
		var opacite := clampf(chute.duree - feuille.age, 0.0, 1.0)
		_couche_feuilles.draw_rect(Rect2(feuille.pos.round(), chute.taille), Color(feuille.couleur, opacite))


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
