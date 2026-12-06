class_name Inventaire
extends Node2D
## La fenêtre du sac : 2 rangées de places, chacune avec l'icône de l'objet et sa quantité.
## S'ouvre et se ferme avec I / Tab (ou le bouton « sac » en tactile). Le jeu continue pendant ce temps.
## Survoler ou toucher une place (ou touches 1 à 8) la choisit et affiche le nom de l'objet.
## Un objet qui se mange : Action (E / Espace / bouton main) ou le bouton « Manger » sous la grille.
## Tout en bas, « Nouvelle partie » (provisoire, en attendant le menu) : il faut le toucher deux fois
## (la première fois il affiche « Sûr ? ») pour effacer la sauvegarde et recommencer.
## Le contenu vient de EtatJoueur.sac. Fiches : docs/fiches/recolte.md, docs/fiches/jauges_survie.md

const COLONNES := 4
const CASE := 20        # taille d'une place, en pixels
const ECART := 2
const MARGE := 6
const BAS := 14         # hauteur de la bande du bas, qui porte le bouton « Nouvelle partie »
const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")

var ouvert := false

var _choisie := -1      # place survolée ou touchée (-1 : aucune)
var _icones := {}       # id d'objet → Texture2D
var _confirmer := 0.0   # > 0 : « Nouvelle partie » a été touché une fois, on attend la confirmation (secondes)


func _ready() -> void:
	visible = false
	add_to_group("inventaire")
	EtatJoueur.inventaire_change.connect(queue_redraw)


func _process(delta: float) -> void:
	_confirmer = maxf(_confirmer - delta, 0.0)
	if Input.is_action_just_pressed("inventaire"):
		ouvert = not ouvert
		visible = ouvert
		_choisie = -1
		_confirmer = 0.0
	if veut_action() and Input.is_action_just_pressed("action"):
		EtatJoueur.manger(EtatJoueur.sac[_choisie].id)
	if ouvert:
		# Collée au bord droit, sous l'horloge : le héros, au centre de l'écran, reste visible.
		position = Vector2(get_viewport_rect().size.x - _taille().x - 6, 24).round()
		queue_redraw()


func _input(evenement: InputEvent) -> void:
	if not ouvert:
		return
	if evenement is InputEventKey and evenement.pressed and not evenement.echo:
		var chiffre: int = evenement.physical_keycode - KEY_1   # touches 1 à 8 (rangée du haut)
		if chiffre >= 0 and chiffre < EtatJoueur.sac.size():
			_choisie = chiffre
	if evenement is InputEventScreenTouch and evenement.pressed \
			and _rect_bouton_nouvelle_partie().has_point(evenement.position - position):
		if _confirmer > 0.0:
			Sauvegarde.nouvelle_partie(get_tree())
		else:
			_confirmer = 3.0   # 3 secondes pour confirmer, sinon le bouton revient à la normale
		return
	if evenement is InputEventScreenTouch and evenement.pressed and veut_action() \
			and _rect_bouton_manger().has_point(evenement.position - position):
		EtatJoueur.manger(EtatJoueur.sac[_choisie].id)
		return
	if evenement is InputEventMouseMotion or (evenement is InputEventScreenTouch and evenement.pressed):
		var place := _place_sous(evenement.position - position)
		if place != -1:
			_choisie = place


## Le sac est ouvert et la place choisie contient quelque chose qui se mange.
func veut_action() -> bool:
	return ouvert and _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty() \
		and EtatJoueur.est_mangeable(EtatJoueur.sac[_choisie].id)


func _rect_bouton_manger() -> Rect2:
	var taille := _taille()
	var largeur := Texte.largeur("Manger") + 6
	return Rect2(taille.x - MARGE - largeur, taille.y - MARGE - 8 - BAS, largeur, 10)


func _rect_bouton_nouvelle_partie() -> Rect2:
	var taille := _taille()
	return Rect2(MARGE, taille.y - MARGE - 10, taille.x - MARGE * 2, 10)


func _rangees() -> int:
	return ceili(EtatJoueur.sac.size() / float(COLONNES))


func _taille() -> Vector2:
	return Vector2(MARGE * 2 + COLONNES * CASE + (COLONNES - 1) * ECART,
		MARGE * 2 + 9 + _rangees() * CASE + (_rangees() - 1) * ECART + 10 + BAS)


func _coin_place(i: int) -> Vector2:
	return Vector2(MARGE + (i % COLONNES) * (CASE + ECART), MARGE + 9 + (i / COLONNES) * (CASE + ECART))


func _place_sous(point: Vector2) -> int:
	for i in EtatJoueur.sac.size():
		if Rect2(_coin_place(i), Vector2(CASE, CASE)).has_point(point):
			return i
	return -1


func _draw() -> void:
	var taille := _taille()
	draw_rect(Rect2(Vector2.ZERO, taille), Color(PAPIER, 0.95))
	draw_rect(Rect2(Vector2(0.5, 0.5), taille - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, "Sac", Vector2(MARGE, MARGE - 1), ENCRE, false)
	for i in EtatJoueur.sac.size():
		var coin := _coin_place(i)
		var place: Dictionary = EtatJoueur.sac[i]
		draw_rect(Rect2(coin, Vector2(CASE, CASE)), Color(SABLE, 0.45))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), ABRICOT if i == _choisie else ENCRE, false, 1.0)
		if place.is_empty():
			continue
		draw_texture(_icone(place.id), coin + Vector2(2, 2))
		var nombre := str(place.quantite)
		Texte.dessiner(self, nombre, coin + Vector2(CASE - 1 - Texte.largeur(nombre), CASE - 7), PAPIER)
	# Nom de l'objet choisi, sous la grille.
	if _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty():
		var id: String = EtatJoueur.sac[_choisie].id
		Texte.dessiner(self, Reglages.objet(id).get("nom", id), Vector2(MARGE, taille.y - MARGE - 6 - BAS), ENCRE, false)
	if veut_action():
		var bouton := _rect_bouton_manger()
		draw_rect(bouton, ABRICOT)
		draw_rect(Rect2(bouton.position + Vector2(0.5, 0.5), bouton.size - Vector2.ONE), ENCRE, false, 1.0)
		Texte.dessiner(self, "Manger", bouton.position + Vector2(3, 2), ENCRE, false)
	# Bouton « Nouvelle partie » : discret (contour seul), abricot quand il attend la confirmation.
	var nouvelle := _rect_bouton_nouvelle_partie()
	var libelle := "Sûr ? Toucher encore" if _confirmer > 0.0 else "Nouvelle partie"
	if _confirmer > 0.0:
		draw_rect(nouvelle, ABRICOT)
	draw_rect(Rect2(nouvelle.position + Vector2(0.5, 0.5), nouvelle.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, libelle, nouvelle.position + Vector2(roundi((nouvelle.size.x - Texte.largeur(libelle)) / 2), 2), ENCRE, false)


func _icone(id: String) -> Texture2D:
	if not _icones.has(id):
		_icones[id] = load("res://assets/sprites/objets/icones/%s.png" % id)
	return _icones[id]
