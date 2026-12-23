class_name Inventaire
extends Node2D
## La fenêtre du sac : 2 rangées de places, chacune avec l'icône de l'objet et sa quantité.
## S'ouvre et se ferme avec I / Tab (ou le bouton « sac » en tactile). Le jeu continue pendant ce temps.
## Cliquer ou toucher une place (ou touches 1 à 8) la choisit et affiche le nom de l'objet ; la survoler à la souris
## l'entoure seulement de papier (sinon, en allant vers un bouton, on choisirait la dernière place survolée).
## Un objet qui se mange : Action (E / Espace / bouton main) ou le bouton « Manger » sous la grille.
## Un objet « plaçable » (la torche) : boutons « Gauche » / « Droite » (ou G / H) pour le tenir en main
## (fiche docs/fiches/torche.md). Une torche montre ce qui lui reste (petite barre sous l'icône).
## Deux onglets en haut : « Sac » et « Fabriquer » (toucher le nom, ou R). Fabriquer (fiche docs/fiches/fabrication.md) :
## les recettes à la main en cases (grisées s'il manque quelque chose) ; la recette choisie montre ses ingrédients
## (ce qu'on a / ce qu'il faut) ; « Fabriquer » ou Action : le sac se ferme et le héros commence.
## Près d'un établi, un 3e onglet « Établi » (fiche docs/fiches/etabli.md) : ses recettes, qui peuvent demander
## un outil (« outil : hache », pas retiré). Un objet « à poser » (établi, feu de camp) : bouton « Poser ».
## Le contenu vient de EtatJoueur.sac. Fiches : docs/fiches/recolte.md, docs/fiches/jauges_survie.md

const COLONNES := 4            # le sac : 2 rangées de 4
const COLONNES_RECETTES := 6   # les recettes : plus large et moins haut, pour tenir dans les 180 pixels de l'écran
const CASE := 20        # taille d'une place, en pixels
const ECART := 2
const MARGE := 6
const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const GRIS := Color("8A8378")

var ouvert := false
var onglet := "Sac"

var _choisie := -1      # place cliquée ou touchée (-1 : aucune)
var _survolee := -1     # place sous la souris : un contour papier, rien d'autre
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
		_survolee = -1
	if ouvert and not onglet in _onglets():
		_changer_onglet("Sac")   # on s'est éloigné de l'établi
	if ouvert and Input.is_action_just_pressed("onglet"):
		var liste := _onglets()
		_changer_onglet(liste[(liste.find(onglet) + 1) % liste.size()])
	if veut_action() and Input.is_action_just_pressed("action"):
		_agir()
	if ouvert:
		# Collée au bord droit, sous l'horloge : le héros, au centre de l'écran, reste visible.
		# Si elle est trop haute, elle remonte : son bas (le bouton « Fabriquer ») ne sort jamais de l'écran.
		var ecran := get_viewport_rect().size
		position = Vector2(ecran.x - _taille().x - 6, minf(24 * Parametres.echelle_interface(), ecran.y - _taille().y)).round()
		queue_redraw()


func _input(evenement: InputEvent) -> void:
	if not ouvert:
		return
	if evenement is InputEventKey and evenement.pressed and not evenement.echo:
		var chiffre: int = evenement.physical_keycode - KEY_1   # touches 1 à 9 (rangée du haut)
		if chiffre >= 0 and chiffre < mini(9, _nombre_cases()):   # (pas plus : les lettres suivent, Q choisirait la 17e)
			_choisie = chiffre
	if evenement is InputEventScreenTouch and evenement.pressed:
		for i in _onglets().size():
			if _rect_onglet(i).has_point(evenement.position - position):
				_changer_onglet(_onglets()[i])
				get_viewport().set_input_as_handled()
				return
	if evenement is InputEventScreenTouch and evenement.pressed and veut_action() \
			and _zone_doigt(_rect_bouton_manger()).has_point(evenement.position - position):
		_agir()
		get_viewport().set_input_as_handled()
		return
	if evenement is InputEventScreenTouch and evenement.pressed and place_placable() != -1:
		for main in ["gauche", "droite"]:
			if _zone_doigt(_rect_bouton_main(main)).has_point(evenement.position - position):
				EtatJoueur.placer_en_main(_choisie, main)
				get_viewport().set_input_as_handled()
				return
	if evenement is InputEventMouseMotion:
		_survolee = _place_sous(evenement.position - position)
	# Le clic de la souris arrive aussi ici (le projet change les clics en touchers).
	if evenement is InputEventScreenTouch and evenement.pressed:
		var place := _place_sous(evenement.position - position)
		if place != -1:
			_choisie = place


## Le sac est ouvert et Action y sert : la place choisie se mange, ou la recette choisie peut être fabriquée.
func veut_action() -> bool:
	if not ouvert or _choisie == -1:
		return false
	if onglet != "Sac":
		return EtatJoueur.peut_fabriquer(_recettes()[_choisie])
	if EtatJoueur.sac[_choisie].is_empty():
		return false
	return EtatJoueur.est_mangeable(EtatJoueur.sac[_choisie].id) or _a_poser() or _texte_bouton() in ["Boire", "Soigner"]


## L'objet choisi dans le sac se pose dans le monde (établi, feu de camp).
func _a_poser() -> bool:
	return onglet == "Sac" and _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty() \
		and Reglages.objet(EtatJoueur.sac[_choisie].id).get("a_poser", false)


## Les onglets : « Établi » seulement à côté d'un établi.
func _onglets() -> Array:
	var heros := get_tree().get_first_node_in_group("heros")
	if heros and heros.etabli_proche():
		return ["Sac", "Fabriquer", "Établi"]
	return ["Sac", "Fabriquer"]


## Appelée par l'établi (Action près de lui) : le sac s'ouvre sur cet onglet.
func ouvrir_onglet(nom: String) -> void:
	ouvert = true
	visible = true
	_changer_onglet(nom)


## Action ou le bouton : manger ou poser (onglet Sac) ; fabriquer (sinon : le sac se ferme, le héros commence).
func _agir() -> void:
	var heros := get_tree().get_first_node_in_group("heros")
	if _a_poser():
		if heros:
			heros.commencer_pose(EtatJoueur.sac[_choisie].id)   # un fantôme suit le héros ; Action : posé
	elif onglet == "Sac" and _texte_bouton() == "Boire":
		EtatJoueur.boire_gourde()   # fiche docs/fiches/cuisine_soins.md
		return
	elif onglet == "Sac" and _texte_bouton() == "Soigner":
		EtatJoueur.soigner()
		return
	elif onglet == "Sac":
		EtatJoueur.manger(EtatJoueur.sac[_choisie].id)
		return
	elif heros:
		heros.commencer_fabrication(_recettes()[_choisie])
	ouvert = false
	visible = false
	_choisie = -1


func _changer_onglet(nom: String) -> void:
	onglet = nom
	_choisie = -1
	_survolee = -1
	queue_redraw()


func _recettes() -> Array:
	return Reglages.recettes_etabli() if onglet == "Établi" else Reglages.recettes_a_la_main()


## Nombre de cases de l'onglet ouvert (places du sac, ou recettes).
func _nombre_cases() -> int:
	return EtatJoueur.sac.size() if onglet == "Sac" else _recettes().size()


## Le nom d'un onglet, en haut (zone à toucher un peu plus grande que le texte).
func _rect_onglet(i: int) -> Rect2:
	var liste := _onglets()
	var x := MARGE
	for j in i:
		x += Texte.largeur(liste[j]) + 8
	return Rect2(x - 2, 0, Texte.largeur(liste[i]) + 4, MARGE + 8)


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


## Un bouton du sac ne fait que 10 pixels de haut : au doigt, on accepte aussi un peu autour, surtout dessous.
func _zone_doigt(bouton: Rect2) -> Rect2:
	return bouton.grow_individual(1, 1, 1, 5)


## « Manger » / « Poser » (sur la ligne du nom) ou « Fabriquer » (sur la dernière ligne).
func _rect_bouton_manger() -> Rect2:
	var taille := _taille()
	var texte := _texte_bouton()
	var largeur := Texte.largeur(texte) + 6
	return Rect2(taille.x - MARGE - largeur, taille.y - MARGE - (20 if onglet == "Sac" else 8), largeur, 10)


func _texte_bouton() -> String:
	if onglet != "Sac":
		return "Fabriquer"
	if _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty():
		var place: Dictionary = EtatJoueur.sac[_choisie]
		if place.id == "gourde" and int(place.get("eau", 0)) > 0:
			return "Boire"
		if Reglages.objet(place.id).get("soigne", false):
			return "Soigner"
	return "Poser" if _a_poser() else "Manger"


func _colonnes() -> int:
	return COLONNES if onglet == "Sac" else COLONNES_RECETTES


func _rangees() -> int:
	return ceili(_nombre_cases() / float(_colonnes()))


## Sac : la grille, le nom, la ligne des mains. Recettes : la grille, puis assez de lignes pour la recette la
## plus longue (nom, ingrédients, outils) ; le bouton est à droite de la dernière ligne.
func _taille() -> Vector2:
	var grille := MARGE * 2 + 9 + _rangees() * CASE + (_rangees() - 1) * ECART
	var largeur := MARGE * 2 + _colonnes() * CASE + (_colonnes() - 1) * ECART
	if onglet == "Sac":
		return Vector2(largeur, grille + 10 + 12)   # + 12 : les mains
	var lignes := 1
	for recette in _recettes():
		lignes = maxi(lignes, 1 + recette.ingredients.size() + recette.get("outils", {}).size())
	return Vector2(largeur, grille + 4 + lignes * 8 + 2)


func _coin_place(i: int) -> Vector2:
	return Vector2(MARGE + (i % _colonnes()) * (CASE + ECART), MARGE + 9 + (i / _colonnes()) * (CASE + ECART))


func _place_sous(point: Vector2) -> int:
	for i in _nombre_cases():
		if Rect2(_coin_place(i), Vector2(CASE, CASE)).has_point(point):
			return i
	return -1


func _draw() -> void:
	var taille := _taille()
	draw_rect(Rect2(Vector2.ZERO, taille), Color(PAPIER, 0.95))
	draw_rect(Rect2(Vector2(0.5, 0.5), taille - Vector2.ONE), ENCRE, false, 1.0)
	var liste := _onglets()
	for i in liste.size():   # l'onglet ouvert en encre et souligné, les autres en gris
		var rect := _rect_onglet(i)
		var actif: bool = liste[i] == onglet
		Texte.dessiner(self, liste[i], rect.position + Vector2(2, MARGE - 1), ENCRE if actif else GRIS, false)
		if actif:
			draw_rect(Rect2(rect.position + Vector2(2, MARGE + 6), Vector2(Texte.largeur(liste[i]) - 1, 1)), ENCRE)
	if onglet != "Sac":
		_dessiner_fabriquer(taille)
		return
	for i in EtatJoueur.sac.size():
		var coin := _coin_place(i)
		var place: Dictionary = EtatJoueur.sac[i]
		draw_rect(Rect2(coin, Vector2(CASE, CASE)), Color(SABLE, 0.45))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), _bord(i), false, 1.0)
		if place.is_empty():
			continue
		draw_texture(icone_objet(EtatJoueur.icone(place)), coin + Vector2(2, 2))
		if EtatJoueur.est_unique(place):
			dessiner_reste(self, place, coin + Vector2(3, CASE - 4), CASE - 6)
		else:
			var nombre := str(place.quantite)
			Texte.dessiner(self, nombre, coin + Vector2(CASE - 1 - Texte.largeur(nombre), CASE - 7), PAPIER)
	# Nom de l'objet choisi, sous la grille (12 px plus haut : la dernière ligne est celle des mains).
	if _choisie != -1 and not EtatJoueur.sac[_choisie].is_empty():
		var id: String = EtatJoueur.sac[_choisie].id
		Texte.dessiner(self, Reglages.objet(id).get("nom", id), Vector2(MARGE, taille.y - MARGE - 18), ENCRE, false)
	if veut_action():
		_dessiner_bouton(_rect_bouton_manger(), _texte_bouton())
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
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), _bord(i), false, 1.0)
		draw_texture(icone_objet(recettes[i].donne), coin + Vector2(2, 2), Color(1, 1, 1, 1.0 if possible else 0.35))
	var y := MARGE + 9 + _rangees() * (CASE + ECART) + 2   # sous la grille
	if _choisie == -1:
		Texte.dessiner(self, "Choisis une recette", Vector2(MARGE, y), GRIS, false)
		return
	var recette: Dictionary = recettes[_choisie]
	var nom: String = Reglages.objet(recette.donne).get("nom", recette.donne)
	Texte.dessiner(self, "%s (%d s)" % [nom, int(recette.duree_s)], Vector2(MARGE, y), ENCRE, false)
	for id in recette.ingredients:
		y += 8
		var faut := int(recette.ingredients[id])
		var a := EtatJoueur.quantite(id)
		var ligne := "%d/%d %s" % [a, faut, Reglages.objet(id).get("nom" if faut == 1 else "pluriel", id)]
		Texte.dessiner(self, ligne, Vector2(MARGE + 2, y), ENCRE if a >= faut else GRIS, false)
	for outil in recette.get("outils", {}):   # un outil : il faut l'avoir, il n'est pas retiré
		y += 8
		var nom_outil: String = Reglages.objet(outil).get("nom", outil)
		Texte.dessiner(self, "outil : " + nom_outil, Vector2(MARGE + 2, y), ENCRE if EtatJoueur.a_l_outil(outil) else GRIS, false)
	if veut_action():
		_dessiner_bouton(_rect_bouton_manger(), "Fabriquer")


## Le bord d'une case : abricot si elle est choisie, papier si la souris la survole, encre sinon.
func _bord(i: int) -> Color:
	if i == _choisie:
		return ABRICOT
	return PAPIER if i == _survolee else ENCRE


func _dessiner_bouton(bouton: Rect2, texte: String) -> void:
	draw_rect(bouton, ABRICOT)
	draw_rect(Rect2(bouton.position + Vector2(0.5, 0.5), bouton.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, texte, bouton.position + Vector2(3, 2), ENCRE, false)


## Petite barre de ce qui reste à une torche, ou des gorgées d'une gourde (sable sur fond encre), de `largeur` pixels.
static func dessiner_reste(item: CanvasItem, place: Dictionary, coin: Vector2, largeur: int) -> void:
	var part := 0.0
	if place.has("eau"):
		part = clampf(float(place.eau) / Reglages.val("cuisine", "gorgees_gourde"), 0.0, 1.0)
	else:
		part = clampf(float(place.reste) / float(Reglages.objet(place.id).get("duree_s", 180)), 0.0, 1.0)
	item.draw_rect(Rect2(coin, Vector2(largeur, 2)), Color(ENCRE, 0.7))
	item.draw_rect(Rect2(coin, Vector2(roundi(largeur * part), 2)), SABLE)


static func icone_objet(nom: String) -> Texture2D:
	if not _icones.has(nom):
		_icones[nom] = load("res://assets/sprites/objets/icones/%s.png" % nom)
	return _icones[nom]
