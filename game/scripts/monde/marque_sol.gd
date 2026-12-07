class_name MarqueSol
extends Sprite2D
## Une marque posée sur le sol (sous tout le reste) qui s'en va après un temps de jeu :
## le trou creusé à la pelle, le tas de terre d'une souche arrachée. Fiche docs/fiches/pioche_pelle.md

var _fin := 0.0   # moment (Temps.total) où elle disparaît


func _init(image: String, jours: float) -> void:
	texture = load("res://assets/sprites/decors/sol/%s.png" % image)
	_fin = Temps.total + jours * Temps.duree_jour()


func _process(_delta: float) -> void:
	if Temps.total >= _fin:
		queue_free()
