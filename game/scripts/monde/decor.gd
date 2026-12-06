class_name Decor
## Outils de dessin communs aux décors et aux animaux (ombres au sol…).


## Points d'une ellipse (pour les ombres et les formes arrondies).
static func ellipse(centre: Vector2, rayon_x: float, rayon_y: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 16:
		var angle := TAU * i / 16.0
		points.append(centre + Vector2(cos(angle) * rayon_x, sin(angle) * rayon_y))
	return points
