class_name Buisson
extends StaticBody2D
## Buisson à baies : on y cueille 3 baies (Action), il se vide, puis se remplit 1 jour de jeu plus tard.
## Bloque le passage. Fiche : docs/fiches/buisson_baies.md — images : assets/sprites/decors/buisson/
##
## L'origine est au pied du buisson.

var _sprite: Sprite2D


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-10, -18)
	add_child(_sprite)
	_montrer_baies(true)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(12, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -2.5)
	add_child(forme)
	add_child(Recoltable.new("buisson_baies", 16))


func quand_recolte() -> void:
	_montrer_baies(false)


func quand_repousse() -> void:
	_montrer_baies(true)


func _montrer_baies(avec: bool) -> void:
	_sprite.texture = load("res://assets/sprites/decors/buisson/buisson_%s.png" % ("plein" if avec else "vide"))


## Ombre au sol.
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), 9, 2.5), Color("2A2620", 0.3))
