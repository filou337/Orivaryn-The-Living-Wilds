class_name Roseaux
extends Node2D
## Une touffe de roseaux au bord de l'eau : elle ondule au vent, plus vite quand le héros passe dedans.
## Ne bloque pas le passage. Plus tard : récolte (fibres, tiges). Fiche : docs/fiches/eau.md
##
## L'origine est en bas de la case (comme les herbes hautes).

const DUREE_IMAGE_CALME := 0.5
const DUREE_IMAGE_FROLEE := 0.12

var _sprite: Sprite2D
var _temps := 0.0
var _image := 0


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/eau/roseaux.png")
	_sprite.hframes = 4
	_sprite.centered = false
	_sprite.offset = Vector2(-8, -24)
	add_child(_sprite)
	_temps = randf() * DUREE_IMAGE_CALME
	_image = randi() % 4
	add_child(Recoltable.new("roseaux", 20))  # on peut en arracher des fibres


## Arrachés : la touffe disparaît jusqu'à la repousse.
func quand_recolte() -> void:
	visible = false


func quand_repousse() -> void:
	visible = true


func _process(delta: float) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as CharacterBody2D
	var frole := heros != null and Rect2(position + Vector2(-8, -16), Vector2(16, 16)).has_point(heros.position) \
		and heros.velocity.length() > 1.0
	_temps += delta
	if _temps >= (DUREE_IMAGE_FROLEE if frole else DUREE_IMAGE_CALME):
		_temps = 0.0
		_image = (_image + 1) % 4
		_sprite.frame = _image
