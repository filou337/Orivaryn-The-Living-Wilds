class_name HerbesHautes
extends Node2D
## Une case d'herbes hautes : elle cache le bas du corps du héros quand il est dedans,
## et ondule (plus vite quand il bouge dedans).
## Fiche : docs/fiches/sol.md
##
## L'origine est en bas de la case : le héros, dont les pieds sont plus haut dans la case,
## est donc dessiné DERRIÈRE les herbes (tri par Y), ce qui cache ses jambes.

## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "herbes"
const DUREE_IMAGE_CALME := 0.6   # secondes par image quand rien ne bouge
const DUREE_IMAGE_FROLEE := 0.12 # secondes par image quand le héros marche dedans

var _sprite: Sprite2D
var _temps := 0.0
var _image := 0
var _feuilles: FeuillesVolantes   # les feuilles qui s'envolent quand il tremble
var _secousse := 0.0   # > 0 : frappée, elle ondule vite et tremble (secondes restantes)


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/sol/herbes_hautes.png")
	_sprite.hframes = 4
	_sprite.centered = false
	_sprite.offset = Vector2(-8, -16)
	add_child(_sprite)
	add_to_group("herbes_hautes")
	add_to_group("frappables")
	add_to_group("frissonnants")   # tremblent quand Mitis passe à côté la nuit
	_feuilles = FeuillesVolantes.new()
	add_child(_feuilles)
	add_child(Recoltable.new("herbes_hautes", 12))  # on peut en arracher des fibres
	_temps = randf() * DUREE_IMAGE_CALME  # chaque touffe ondule à son rythme


func _process(delta: float) -> void:
	_secousse = maxf(_secousse - delta, 0.0)
	_sprite.position.x = roundf(sin(_secousse * 60.0)) if _secousse > 0.0 else 0.0
	var duree := DUREE_IMAGE_FROLEE if _heros_bouge_dedans() or _secousse > 0.0 else DUREE_IMAGE_CALME
	_temps += delta
	if _temps >= duree:
		_temps = 0.0
		_image = (_image + 1) % 4
		_sprite.frame = _image


## Arrachée : la touffe disparaît, et la cachette avec, jusqu'à la repousse.
func quand_recolte() -> void:
	visible = false
	remove_from_group("herbes_hautes")


func quand_repousse() -> void:
	visible = true
	add_to_group("herbes_hautes")


## Frappée : les brins bougent (effet visuel seulement).
func recevoir_frappe() -> bool:
	if not visible:
		return false
	_secousse = 0.35
	_feuilles.lancer(2, 10.0)
	return true


## Le héros est-il dans cette case ?
func contient(point: Vector2) -> bool:
	return Rect2(position + Vector2(-8, -16), Vector2(16, 16)).has_point(point)


func _heros_bouge_dedans() -> bool:
	var heros := get_tree().get_first_node_in_group("heros") as CharacterBody2D
	return heros != null and contient(heros.position) and heros.velocity.length() > 1.0


## Mitis passe à côté, la nuit (fiche docs/fiches/indices_mitis.md) : il tremble et 2 ou 3 feuilles s'envolent.
func frissonner() -> void:
	if not visible or _secousse > 0.1:
		return   # il tremble déjà
	_secousse = 0.35
	_feuilles.lancer(randi_range(2, 3), 10.0)
