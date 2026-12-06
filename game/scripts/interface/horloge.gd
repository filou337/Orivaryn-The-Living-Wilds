class_name Horloge
extends Node2D
## Petite icône en haut à droite : soleil le jour, lune la nuit.
## Fiche : docs/fiches/cycle_jour_nuit.md

const ENCRE := Color("2A2620")
const ABRICOT := Color("F0BE86")
const PAPIER := Color("F9F6EF")
const GRIS := Color("8A8378")


func _process(_delta: float) -> void:
	var echelle := Parametres.echelle_interface()   # « Taille de l'interface : Grande » : × 2
	scale = Vector2.ONE * echelle
	position = Vector2(get_viewport_rect().size.x - 12 * echelle, 12 * echelle)
	visible = Parametres.val("horloge")
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 8, Color(ENCRE, 0.55))
	if Temps.est_nuit():
		draw_circle(Vector2.ZERO, 4, PAPIER)
		draw_rect(Rect2(-2, -1, 1, 1), GRIS)  # cratères
		draw_rect(Rect2(1, 1, 2, 1), GRIS)
	else:
		draw_circle(Vector2.ZERO, 3, ABRICOT)
		for i in 8:  # rayons
			var direction := Vector2.from_angle(TAU * i / 8.0)
			draw_rect(Rect2((direction * 5.0).round(), Vector2(1, 1)), ABRICOT)
