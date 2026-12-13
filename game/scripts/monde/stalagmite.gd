class_name Stalagmite
extends StaticBody2D
## Une stalagmite de la Gueule (fiche docs/fiches/gueule.md) : petite (1 case) ou grande (1 case au sol, 2 de haut).
## Elle bloque le passage ; on passe devant ou derrière (tri par Y). Elle ne se casse pas.
## Images : assets/sprites/decors/grotte/stalagmite_*.png (dessinées par art/outils/generer_grotte.py).
##
## L'origine est au pied (bas de l'image).

var grande := false


func _init(est_grande := false) -> void:
	grande = est_grande


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/grotte/stalagmite_%s.png" % ("grande" if grande else "petite"))
	sprite.centered = false
	sprite.offset = Vector2(-8, -sprite.texture.get_height() + 2)   # la base un peu sous le pied, comme posée
	add_child(sprite)
	# La collision : un petit rectangle à la base (le héros peut passer juste devant ou juste derrière).
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(12 if grande else 10, 6)
	forme.shape = rectangle
	forme.position = Vector2(0, -3)
	add_child(forme)
