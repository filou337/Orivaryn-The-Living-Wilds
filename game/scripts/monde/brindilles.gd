class_name Brindilles
extends Node2D
## Un petit tas de branches mortes au sol : se ramasse à la main et donne du bois.
## Placé automatiquement au pied de certains arbres, ou à la main (lettre « , »).
## Fiche : docs/fiches/recolte.md

var _sprite: Sprite2D


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/sol/brindilles.png")
	_sprite.centered = false
	_sprite.offset = Vector2(-6, -8)
	add_child(_sprite)
	add_child(Recoltable.new("brindilles", 8))


func quand_recolte() -> void:
	visible = false


func quand_repousse() -> void:
	visible = true
