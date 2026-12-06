class_name Decor
extends StaticBody2D
## Arbre ou rocher en forme provisoire. L'origine est au pied : la collision n'occupe que
## la base, le héros peut donc passer derrière le feuillage.

const ENCRE := Color("2A2620")
const KRAFT := Color("6E4A38")
const SAUGE := Color("5D7052")
const FEUILLAGE := Color("3F4F38")  # sauge assombrie (provisoire)
const GRIS := Color("8A8378")
const TAUPE := Color("6A645A")

var genre := "arbre"  # "arbre" ou "rocher"


func _init(quel_genre := "arbre") -> void:
	genre = quel_genre


func _ready() -> void:
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(6, 4) if genre == "arbre" else Vector2(12, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -rectangle.size.y / 2)
	add_child(forme)


func _draw() -> void:
	if genre == "arbre":
		draw_colored_polygon(ellipse(Vector2(0, -1), 8, 3), Color(ENCRE, 0.3))
		draw_rect(Rect2(-3, -9, 6, 9), ENCRE)
		draw_rect(Rect2(-2, -9, 4, 8), KRAFT)
		draw_circle(Vector2(0, -19), 12, ENCRE)
		draw_circle(Vector2(0, -19), 11, FEUILLAGE)
		draw_circle(Vector2(-3, -22), 6, SAUGE)
	else:
		draw_colored_polygon(ellipse(Vector2(0, -1), 8, 2), Color(ENCRE, 0.3))
		draw_colored_polygon(ellipse(Vector2(0, -4), 7, 5), ENCRE)
		draw_colored_polygon(ellipse(Vector2(0, -4), 6, 4), TAUPE)
		draw_colored_polygon(ellipse(Vector2(-1, -6), 3, 2), GRIS)


## Points d'une ellipse (pour les ombres et les formes arrondies).
static func ellipse(centre: Vector2, rayon_x: float, rayon_y: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 16:
		var angle := TAU * i / 16.0
		points.append(centre + Vector2(cos(angle) * rayon_x, sin(angle) * rayon_y))
	return points
