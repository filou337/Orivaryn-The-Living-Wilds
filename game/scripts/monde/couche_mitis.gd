class_name CoucheMitis
extends Node2D
## La couche de Mitis, au fond de la Gueule (fiche docs/fiches/gueule.md, « Mitis dans la Gueule ») :
## un creux de terre tassée, quelques os, et des empreintes tout autour (des indices, comme dehors).
## Posée sur le sol, sous tout le reste ; on peut marcher dessus. Mitis y dort le jour.
##
## L'origine est au milieu du creux (là où se pose Mitis).

const ENCRE := Color("2A2620")
const PIERRE_SOMBRE := Color("4A4640")
const KRAFT := Color("6E4A38")
const IMAGE_OS := preload("res://assets/sprites/decors/os.png")
## Les os : position (par rapport au milieu) et retourné ou non.
const LES_OS := [[Vector2(-20, 4), false], [Vector2(15, -6), true], [Vector2(19, 7), false]]
## Les empreintes autour : position, sens de la marche (elles vont et viennent vers le creux).
const EMPREINTES := [
	[Vector2(-34, -2), "droite"], [Vector2(-44, 3), "droite"], [Vector2(30, 10), "gauche"],
	[Vector2(40, 6), "gauche"], [Vector2(2, -20), "bas"], [Vector2(-4, -30), "bas"], [Vector2(6, 20), "haut"],
]


func _ready() -> void:
	for os in LES_OS:
		var sprite := Sprite2D.new()
		sprite.texture = IMAGE_OS
		sprite.position = os[0]
		sprite.flip_h = os[1]
		add_child(sprite)


func _draw() -> void:
	# Le creux : une ellipse de terre tassée, plus sombre au fond, avec un bord de terre remuée.
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 22, 9), Color(KRAFT, 0.55))
	draw_colored_polygon(Decor.ellipse(Vector2(0, 1), 17, 6), Color(PIERRE_SOMBRE, 0.8))
	draw_colored_polygon(Decor.ellipse(Vector2(1, 2), 11, 3.5), Color(ENCRE, 0.6))
	# Les empreintes, du même dessin que celles des chemins (traces.gd).
	for empreinte in EMPREINTES:
		var motif: Array = Traces.MOTIFS[empreinte[1]]
		var coin: Vector2 = (empreinte[0] - Vector2(motif[0].length(), motif.size()) / 2.0).round()
		for y in motif.size():
			for x in motif[y].length():
				if motif[y][x] == "x":
					draw_rect(Rect2(coin + Vector2(x, y), Vector2.ONE), Traces.COULEUR)
