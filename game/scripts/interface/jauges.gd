class_name Jauges
extends Node2D
## Les trois jauges de survie, en haut à gauche : cœur (vie), pain (faim), goutte (soif),
## chacune suivie d'une petite barre. Une jauge basse clignote ; l'icône « malade » s'ajoute si besoin.
## Fiche : docs/fiches/jauges_survie.md
## Dessous : les deux mains (fiche docs/fiches/torche.md). Toucher une main, ou G / H : l'objet retourne dans le sac.
## Sac ouvert avec un objet « plaçable » choisi : G / H le placent dans la main.

const LONGUEUR := 30   # longueur d'une barre pleine, en pixels
const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const MAINS := {"gauche": Vector2(0, 29), "droite": Vector2(20, 29)}   # coin de chaque place
const CASE_MAIN := 18
const COULEURS := {"vie": Color("F0BE86"), "faim": Color("E3CD8B"), "soif": Color("8FB0A4")}

var _icones := {}
var _malade: Texture2D = load("res://assets/interface/malade.png")


func _ready() -> void:
	add_to_group("jauges")
	position = Vector2(5, 5)
	for nom in COULEURS:
		_icones[nom] = load("res://assets/interface/jauge_%s.png" % nom)


func _process(_delta: float) -> void:
	scale = Vector2.ONE * Parametres.echelle_interface()   # « Taille de l'interface : Grande » : × 2
	for main in MAINS:
		if Input.is_action_just_pressed("main_" + main):
			_touche_main(main)
	queue_redraw()


func _input(evenement: InputEvent) -> void:
	if not EtatJoueur.en_jeu:
		return
	if evenement is InputEventScreenTouch and evenement.pressed:
		var main := _main_sous(evenement.position)
		if main != "":
			EtatJoueur.ranger_main(main)


## Ce point de l'écran est-il sur une des places des mains ? (les commandes tactiles n'y mettent pas le joystick)
func sur_une_main(point_ecran: Vector2) -> bool:
	return _main_sous(point_ecran) != ""


func _main_sous(point_ecran: Vector2) -> String:
	var point := (point_ecran - position) / scale
	for main in MAINS:
		if Rect2(MAINS[main], Vector2(CASE_MAIN, CASE_MAIN)).has_point(point):
			return main
	return ""


## G / H : sac ouvert sur un objet plaçable, il va dans la main ; sinon, ce que tient la main retourne au sac.
func _touche_main(main: String) -> void:
	var inventaire := get_tree().get_first_node_in_group("inventaire") as Inventaire
	var choisie := inventaire.place_placable() if inventaire else -1
	if choisie != -1:
		EtatJoueur.placer_en_main(choisie, main)
	else:
		EtatJoueur.ranger_main(main)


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
	if EtatJoueur.soin_reste > 0.0:
		# Un bandage agit : une petite croix sable au bout de la barre de vie (fiche docs/fiches/cuisine_soins.md).
		draw_rect(Rect2(LONGUEUR + 16, 0, 1, 5), Color("E3CD8B"))
		draw_rect(Rect2(LONGUEUR + 14, 2, 5, 1), Color("E3CD8B"))
	_dessiner_mains()


## Les deux places des mains : cadre encre, fond papier, l'icône de l'objet tenu ; une torche montre aussi
## ce qui lui reste (petite barre en bas).
func _dessiner_mains() -> void:
	for main in MAINS:
		var coin: Vector2 = MAINS[main]
		draw_rect(Rect2(coin, Vector2(CASE_MAIN, CASE_MAIN)), Color(PAPIER, 0.85))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE_MAIN - 1, CASE_MAIN - 1)), ENCRE, false, 1.0)
		var tenu: Dictionary = EtatJoueur.mains[main]
		if tenu.is_empty():
			Texte.dessiner(self, "G" if main == "gauche" else "D", coin + Vector2(7, 6), Color(ENCRE, 0.35), false)
			continue
		draw_texture(Inventaire.icone_objet(EtatJoueur.icone(tenu)), coin + Vector2(1, 1))
		if Reglages.objet(tenu.id).has("tir"):   # l'arc : combien de flèches dans le sac
			var n := str(EtatJoueur.quantite("fleche"))
			Texte.dessiner(self, n, coin + Vector2(CASE_MAIN - 1 - Texte.largeur(n), CASE_MAIN - 7), PAPIER)
		if tenu.has("reste"):
			Inventaire.dessiner_reste(self, tenu, coin + Vector2(2, CASE_MAIN - 3), CASE_MAIN - 4)
