class_name Inventaire
extends Node2D
## La fenêtre du sac : 2 rangées de places, chacune avec l'icône de l'objet et sa quantité.
## S'ouvre et se ferme avec I / Tab (ou le bouton « sac » en tactile). Le jeu continue pendant ce temps.
## Survoler ou toucher une place (ou touches 1 à 8) la choisit et affiche le nom de l'objet.
## Un objet qui se mange : Action (E / Espace / bouton main) ou le bouton « Manger » sous la grille.
## Un objet « plaçable » (la torche) : boutons « Gauche » / « Droite » (ou G / H) pour le tenir en main
## (fiche docs/fiches/torche.md). Une torche montre ce qui lui reste (petite barre sous l'icône).
## Deux onglets en haut : « Sac » et « Fabriquer » (toucher le nom, ou R). Fabriquer (fiche docs/fiches/fabrication.md) :
## les recettes à la main en cases (grisées s'il manque quelque chose) ; la recette choisie montre ses ingrédients
## (ce qu'on a / ce qu'il faut) ; « Fabriquer » ou Action : le sac se ferme et le héros commence.
## Le contenu vient de EtatJoueur.sac. Fiches : docs/fiches/recolte.md, docs/fiches/jauges_survie.md

const COLONNES := 4
const CASE := 20        # taille d'une place, en pixels
const ECART := 2
const MARGE := 6
const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const GRIS := Color("8A8378")
const ONGLETS := ["Sac", "Fabriquer"]

var ouvert := false
var onglet := "Sac"

var _choisie := -1      # place survolée ou touchée (-1 : aucune)
static var _icones := {}   # nom d'icône → Texture2D


func _ready() -> void:
	visible = false
	add_to_group("inventaire")
	EtatJoueur.inventaire_change.connect(queue_redraw)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("inventaire"):
		ouvert = not ouvert
		visible = ouvert
		_choisie = -1
	if ouvert and Input.is_action_just_pressed("onglet"):
		_changer_onglet("Fabriquer" if onglet == "Sac" else "Sac")
	if veut_action() and Input.is_action_just_pressed("action"):
		_agir()
	if ouvert:
		# Collée au bord droit, sous l'horloge : le héros, au centre de l'écran, reste visible.
		position = Vector2(get_viewport_rect().size.x - _taille().x - 6, 24 * Parametres.echelle_interface()).round()
		queue_redraw()


func _input(evenement: InputEvent) -> void:
	if not ouvert:
		return
	if evenement is InputEventKey and evenement.pressed and not evenement.echo:
		var chiffre: int = evenement.physical_keycode - KEY_1   # touches 1 à 8 (rangée du haut)
		if chiffre >= 0 and chiffre < _nombre_cases():
			_choisie = chiffre
	if evenement is InputEventScreenTouch and evenement.pressed:
		for i in ONGLETS.size():
			if _rect_onglet(i).has_point(evenement.position - position):
				_changer_onglet(ONGLETS[i])
				get_viewport().set_input_as_handled()
				return
	if evenement is InputEventScreenTouch and evenement.pressed and veut_action() \
			and _rect_bouton_manger().has_point(evenement.position - position):
		_agir()
		get_viewport().set_input_as_handled()
		return
	if evenement is InputEventScreenTouch and evenement.pressed and place_placable() != -1:
		for main in ["gauche", "droite"]:
			if _rect_bouton_main(main).has_point(evenement.position - position):
				EtatJoueur.placer_en_main(_choisie, main)
				get_viewport().set_input_as_handled()
				return
	if evenement is InputEventMouseMotion or (evenement is InputEventScreenTouch and evenement.pressed):
		var place := _place_sous(evenement.position - position)
		if place != -1:
			_choisie = place


## Le sac est ouvert et Action y sert : la place choisie se mange, ou la recette choisie peut être fabriquée.
func veut_action() -> bool:
	if not ouvert or _choisie == -1:
		return false
	if onglet == "Fabriquer":
		return EtatJoueur.peut_fabriquer(_recettes()[_choisie])
	return not EtatJoueur.sac[_choisie].is_empty() and EtatJoueur.est_mangeable(EtatJoueur.sac[_choisie].id)


## Action ou le bouton : manger (onglet Sac) ; fabriquer (onglet Fabriquer : le sac se ferme, le héros commence).
func _agir() -> void:
	if onglet == "Sac":
		EtatJoueur.manger(EtatJoueur.sac[_choisie].id)
		return
	var heros := get_tree().get_first_node_in_group("heros")
	if heros:
		heros.commencer_fabrication(_recettes()[_choisie])
	ouvert = false
	visible = false
	_choisie = -1


func _changer_onglet(nom: String) -> void:
	onglet = nom
	_choisie = -1
	queue_redraw()


func _recettes() -> Array:
	return Reglages.recettes_a_la_main()


## Nombre de cases de l'onglet ouvert (places du sac, ou recettes).
func _nombre_cases() -> int:
	return EtatJoueur.sac.size() if onglet == "Sac" else _recettes().size()


## Le nom d'un onglet, en haut (zone à toucher un peu plus grande que le texte).
func _rect_onglet(i: int) -> Rect2:
	var x := MARGE + (0 if i == 0 else Texte.largeur("Sac") + 8)
	return Rect2(x - 2, 0, Texte.largeur(ONGLETS[i]) + 4, MARGE + 8)


## La place choisie, si le sac est ouvert et qu'elle contient un objet qu'on peut tenir en main (-1 sinon).
func place_placable() -> int:
	if ouvert and onglet == "Sac" and _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty() \
			and Reglages.objet(EtatJoueur.sac[_choisie].id).get("placable", false):
		return _choisie
	return -1


## Les boutons « Gauche » et « Droite », sur la dernière ligne, à droite (après le mot « Main »).
func _rect_bouton_main(main: String) -> Rect2:
	var taille := _taille()
	var largeur := Texte.largeur("Droite") + 6
	var x := taille.x - MARGE - largeur * (2 if main == "gauche" else 1) - (2 if main == "gauche" else 0)
	return Rect2(x, taille.y - MARGE - 8, largeur, 10)


## « Manger » (sur la ligne du nom) ou « Fabriquer » (sur la dernière ligne).
func _rect_bouton_manger() -> Rect2:
	var taille := _taille()
	var texte := "Manger" if onglet == "Sac" else "Fabriquer"
	var largeur := Texte.largeur(texte) + 6
	return Rect2(taille.x - MARGE - largeur, taille.y - MARGE - (20 if onglet == "Sac" else 8), largeur, 10)


func _rangees() -> int:
	return ceili(EtatJoueur.sac.size() / float(COLONNES))


func _taille() -> Vector2:
	return Vector2(MARGE * 2 + COLONNES * CASE + (COLONNES - 1) * ECART,
		MARGE * 2 + 9 + _rangees() * CASE + (_rangees() - 1) * ECART + 10 + 12)   # + 12 : la ligne des mains


func _coin_place(i: int) -> Vector2:
	return Vector2(MARGE + (i % COLONNES) * (CASE + ECART), MARGE + 9 + (i / COLONNES) * (CASE + ECART))


func _place_sous(point: Vector2) -> int:
	for i in _nombre_cases():
		if Rect2(_coin_place(i), Vector2(CASE, CASE)).has_point(point):
			return i
	return -1


func _draw() -> void:
	var taille := _taille()
	draw_rect(Rect2(Vector2.ZERO, taille), Color(PAPIER, 0.95))
	draw_rect(Rect2(Vector2(0.5, 0.5), taille - Vector2.ONE), ENCRE, false, 1.0)
	for i in ONGLETS.size():   # l'onglet ouvert en encre et souligné, l'autre en gris
		var rect := _rect_onglet(i)
		var actif: bool = ONGLETS[i] == onglet
		Texte.dessiner(self, ONGLETS[i], rect.position + Vector2(2, MARGE - 1), ENCRE if actif else GRIS, false)
		if actif:
			draw_rect(Rect2(rect.position + Vector2(2, MARGE + 6), Vector2(Texte.largeur(ONGLETS[i]) - 1, 1)), ENCRE)
	if onglet == "Fabriquer":
		_dessiner_fabriquer(taille)
		return
	for i in EtatJoueur.sac.size():
		var coin := _coin_place(i)
		var place: Dictionary = EtatJoueur.sac[i]
		draw_rect(Rect2(coin, Vector2(CASE, CASE)), Color(SABLE, 0.45))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), ABRICOT if i == _choisie else ENCRE, false, 1.0)
		if place.is_empty():
			continue
		draw_texture(icone_objet(EtatJoueur.icone(place)), coin + Vector2(2, 2))
		if place.has("reste"):
			dessiner_reste(self, place, coin + Vector2(3, CASE - 4), CASE - 6)
		else:
			var nombre := str(place.quantite)
			Texte.dessiner(self, nombre, coin + Vector2(CASE - 1 - Texte.largeur(nombre), CASE - 7), PAPIER)
	# Nom de l'objet choisi, sous la grille (12 px plus haut : la dernière ligne est celle des mains).
	if _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty():
		var id: String = EtatJoueur.sac[_choisie].id
		Texte.dessiner(self, Reglages.objet(id).get("nom", id), Vector2(MARGE, taille.y - MARGE - 18), ENCRE, false)
	if veut_action():
		_dessiner_bouton(_rect_bouton_manger(), "Manger")
	if place_placable() != -1:
		Texte.dessiner(self, "Main", Vector2(MARGE, taille.y - MARGE - 6), ENCRE, false)
		_dessiner_bouton(_rect_bouton_main("gauche"), "Gauche")
		_dessiner_bouton(_rect_bouton_main("droite"), "Droite")


## L'onglet Fabriquer : une case par recette (grisée s'il manque un ingrédient), puis la recette choisie :
## son nom, sa durée, ses ingrédients (« 1/1 branche », en gris s'il en manque), et le bouton « Fabriquer ».
func _dessiner_fabriquer(taille: Vector2) -> void:
	var recettes := _recettes()
	for i in recettes.size():
		var coin := _coin_place(i)
		var possible := EtatJoueur.peut_fabriquer(recettes[i])
		draw_rect(Rect2(coin, Vector2(CASE, CASE)), Color(SABLE, 0.45))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), ABRICOT if i == _choisie else ENCRE, false, 1.0)
		draw_texture(icone_objet(recettes[i].donne), coin + Vector2(2, 2), Color(1, 1, 1, 1.0 if possible else 0.35))
	if _choisie == -1:
		Texte.dessiner(self, "Choisis une recette", Vector2(MARGE, MARGE + 9 + CASE + 4), GRIS, false)
		return
	var recette: Dictionary = recettes[_choisie]
	var y := MARGE + 9 + CASE + 4
	var nom: String = Reglages.objet(recette.donne).get("nom", recette.donne)
	Texte.dessiner(self, "%s (%d s)" % [nom, int(recette.duree_s)], Vector2(MARGE, y), ENCRE, false)
	for id in recette.ingredients:
		y += 8
		var faut := int(recette.ingredients[id])
		var a := EtatJoueur.quantite(id)
		var ligne := "%d/%d %s" % [a, faut, Reglages.objet(id).get("nom" if faut == 1 else "pluriel", id)]
		Texte.dessiner(self, ligne, Vector2(MARGE + 2, y), ENCRE if a >= faut else GRIS, false)
	if veut_action():
		_dessiner_bouton(_rect_bouton_manger(), "Fabriquer")


func _dessiner_bouton(bouton: Rect2, texte: String) -> void:
	draw_rect(bouton, ABRICOT)
	draw_rect(Rect2(bouton.position + Vector2(0.5, 0.5), bouton.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, texte, bouton.position + Vector2(3, 2), ENCRE, false)


## Petite barre de ce qui reste à une torche (sable sur fond encre), de `largeur` pixels.
static func dessiner_reste(item: CanvasItem, place: Dictionary, coin: Vector2, largeur: int) -> void:
	var part := clampf(float(place.reste) / Reglages.val("torche", "duree_s"), 0.0, 1.0)
	item.draw_rect(Rect2(coin, Vector2(largeur, 2)), Color(ENCRE, 0.7))
	item.draw_rect(Rect2(coin, Vector2(roundi(largeur * part), 2)), SABLE)


static func icone_objet(nom: String) -> Texture2D:
	if not _icones.has(nom):
		_icones[nom] = load("res://assets/sprites/objets/icones/%s.png" % nom)
	return _icones[nom]
