class_name Jauges
extends Node2D
## Les trois jauges de survie, en haut à gauche : cœur (vie), pain (faim), goutte (soif),
## chacune suivie d'une petite barre. Une jauge basse clignote ; l'icône « malade » s'ajoute si besoin.
## Fiche : docs/fiches/jauges_survie.md

const LONGUEUR := 30   # longueur d'une barre pleine, en pixels
const ENCRE := Color("2A2620")
const COULEURS := {"vie": Color("F0BE86"), "faim": Color("E3CD8B"), "soif": Color("8FB0A4")}

var _icones := {}
var _malade: Texture2D = load("res://assets/interface/malade.png")


func _ready() -> void:
	position = Vector2(5, 5)
	for nom in COULEURS:
		_icones[nom] = load("res://assets/interface/jauge_%s.png" % nom)


func _process(_delta: float) -> void:
	scale = Vector2.ONE * Parametres.echelle_interface()   # « Taille de l'interface : Grande » : × 2
	queue_redraw()


func _draw() -> void:
	var valeurs := {"vie": EtatJoueur.vie, "faim": EtatJoueur.faim, "soif": EtatJoueur.soif}
	var clignote := sin(Time.get_ticks_msec() / 150.0) > 0.0
	var i := 0
	for nom in COULEURS:
		var haut := i * 9
		var valeur: float = valeurs[nom]
		draw_texture(_icones[nom], Vector2(0, haut))
		draw_rect(Rect2(9, haut + 2, LONGUEUR + 2, 4), Color(ENCRE, 0.7))   # fond (et contour)
		var couleur: Color = COULEURS[nom]
		if valeur < Reglages.val("survie", "seuil_bas") and clignote:
			couleur = couleur.lightened(0.6)
		var plein := roundi(LONGUEUR * valeur / EtatJoueur.JAUGE_MAX)
		draw_rect(Rect2(10, haut + 3, plein, 2), couleur)
		if nom == "vie" and EtatJoueur.vie_max < EtatJoueur.JAUGE_MAX:
			# Malus après la mort : la partie de la vie qu'on ne peut pas encore retrouver est hachurée.
			var limite := roundi(LONGUEUR * EtatJoueur.vie_max / EtatJoueur.JAUGE_MAX)
			for x in range(limite, LONGUEUR):
				for y in 2:
					if (x + y) % 2 == 0:
						draw_rect(Rect2(10 + x, haut + 3 + y, 1, 1), Color(couleur, 0.5))
		i += 1
	if EtatJoueur.malade > 0.0:
		draw_texture(_malade, Vector2(LONGUEUR + 14, 9))
