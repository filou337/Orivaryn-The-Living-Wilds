class_name Buche
extends StaticBody2D
## Un tronc tombé (2 cases de long), avec ou sans champignons.
## Obstacle à contourner ; plus tard : source de bois, cachette, champignons à cueillir.
## Fiche : docs/fiches/sol.md — images : assets/sprites/decors/sol/buche*.png
##
## L'origine est au milieu du bas de la bûche.

var champignons := false


func _init(avec_champignons := false) -> void:
	champignons = avec_champignons


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/sol/%s.png" % ("buche_champignons" if champignons else "buche"))
	sprite.centered = false
	sprite.offset = Vector2(-16, -16)
	add_child(sprite)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(28, 6)
	forme.shape = rectangle
	forme.position = Vector2(0, -4)
	add_child(forme)


## Ombre au sol.
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, 0), 15, 3), Color("2A2620", 0.3))
