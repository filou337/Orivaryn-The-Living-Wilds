class_name Buche
extends StaticBody2D
## Un tronc tombé (2 cases de long), avec ou sans champignons.
## Obstacle à contourner ; plus tard : source de bois, cachette, champignons à cueillir.
## Fiche : docs/fiches/sol.md — images : assets/sprites/decors/sol/buche*.png
##
## L'origine est au milieu du bas de la bûche.

var champignons := false

var _sprite: Sprite2D


func _init(avec_champignons := false) -> void:
	champignons = avec_champignons


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-16, -16)
	add_child(_sprite)
	_montrer_champignons(champignons)
	if champignons:
		add_child(Recoltable.new("champignons", 14))  # on cueille les champignons
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(28, 6)
	forme.shape = rectangle
	forme.position = Vector2(0, -4)
	add_child(forme)


## Champignons cueillis : la bûche redevient une bûche simple, jusqu'à la repousse.
func quand_recolte() -> void:
	_montrer_champignons(false)


func quand_repousse() -> void:
	_montrer_champignons(true)


func _montrer_champignons(avec: bool) -> void:
	_sprite.texture = load("res://assets/sprites/decors/sol/%s.png" % ("buche_champignons" if avec else "buche"))


## Ombre au sol.
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, 0), 15, 3), Color("2A2620", 0.3))
