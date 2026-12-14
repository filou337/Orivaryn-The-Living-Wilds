class_name FenetreParametres
extends Node2D
## L'engrenage (en haut à droite, à gauche du sac) et la fenêtre Paramètres qu'il ouvre.
## Ouvrir / fermer : toucher l'engrenage, Échap ou P. Entrée ouvre aussi ; une fois ouvert, Entrée valide la ligne choisie. Pendant que la fenêtre est ouverte, le jeu est en PAUSE
## (get_tree().paused) ; ce nœud continue de tourner (process_mode = ALWAYS).
## Toucher une ligne fait défiler sa valeur. Clavier : haut / bas pour choisir, gauche / droite ou Action pour changer.
## Fiche : docs/fiches/parametres.md

const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const LARGEUR := 170
const LIGNE := 11       # hauteur d'une ligne (10 si toutes les lignes ne tiennent pas, voir _ligne_h)
const MARGE := 6
const HAUT_TITRE := 14

## Les lignes : un paramètre (clé de Parametres), la difficulté, ou un bouton. "pc" : seulement sur ordinateur.
const LIGNES := [
	{"cle": "difficulte", "nom": "Difficulté", "jeu": true},
	{"cle": "gaucher", "nom": "Gaucher"},
	{"cle": "taille_boutons", "nom": "Taille des boutons"},
	{"cle": "boutons_visibles", "nom": "Boutons visibles"},
	{"cle": "tactile_pc", "nom": "Boutons tactiles", "pc": true},
	{"cle": "plein_ecran", "nom": "Plein écran (F11)", "pc": true},
	{"cle": "taille_interface", "nom": "Taille interface"},
	{"cle": "horloge", "nom": "Horloge"},
	{"cle": "vibrations", "nom": "Vibrations"},
	{"cle": "volume_effets", "nom": "Volume des effets"},
	{"cle": "volume_ambiance", "nom": "Volume de l'ambiance"},
	{"cle": "tremblement", "nom": "Tremblement écran"},
	{"cle": "touches", "nom": "Touches", "bouton": true, "pc": true},
	{"cle": "menu_principal", "nom": "Menu principal", "bouton": true, "jeu": true},
	{"cle": "reprendre", "nom": "Reprendre", "bouton": true},
]
## Ce qu'on écrit pour chaque valeur.
const TEXTES := {
	true: "Oui", false: "Non", "normale": "Normale", "grande": "Grande", "petite": "Petite",
	"moyen": "Moyen", "beaucoup": "Beaucoup", "peu": "Peu", "auto": "Auto", "toujours": "Toujours",
	"jamais": "Jamais", "facile": "Facile", "difficile": "Difficile",
	"100": "100", "75": "75", "50": "50", "25": "25", "0": "Coupé",   # en %, mais la police maison n'a pas « % »
}
const DIFFICULTES := ["facile", "moyen", "difficile"]

var ouvert := false
## Vrai dans le menu principal : pas d'engrenage, pas de touches pour ouvrir (le menu a son bouton),
## et pas les lignes marquées "jeu" (difficulté, menu principal).
var dans_menu := false

var _choisie := 0         # ligne choisie au clavier
var _confirmer := 0.0     # > 0 : « Menu principal » touché une fois, on attend la confirmation (secondes)
var _touches: FenetreTouches   # la fenêtre « Touches » (PC), ouverte par-dessus celle-ci


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_touches = FenetreTouches.new()
	add_child(_touches)   # enfant : il reçoit les touches avant ce nœud, et se dessine par-dessus


func _process(delta: float) -> void:
	_confirmer = maxf(_confirmer - delta, 0.0)
	queue_redraw()


func _lignes() -> Array:
	return LIGNES.filter(func(l): return not (l.get("pc", false) and Parametres.est_mobile()) \
		and not (l.get("jeu", false) and dans_menu))


func _input(evenement: InputEvent) -> void:
	if dans_menu and not ouvert:
		return   # dans le menu, c'est le bouton « Paramètres » qui ouvre la fenêtre
	if evenement.is_action_pressed("entree"):
		get_viewport().set_input_as_handled()
		if ouvert:
			_activer(_choisie, 1)   # comme E / Espace : change la valeur, ou appuie sur le bouton
		else:
			_basculer()
		return
	if evenement.is_action_pressed("parametres"):
		_basculer()
		get_viewport().set_input_as_handled()
		return
	if evenement is InputEventScreenTouch and evenement.pressed:
		if not dans_menu and _centre_engrenage().distance_to(evenement.position) < 9.0 * Parametres.echelle_interface() * 1.5:
			_basculer()
			get_viewport().set_input_as_handled()
			return
		if ouvert:
			get_viewport().set_input_as_handled()   # la fenêtre « mange » les touches : rien ne passe au jeu
			var ligne := _ligne_sous(evenement.position)
			if ligne != -1:
				_choisie = ligne
				_activer(ligne, 1)   # (« Menu principal » change de scène : ce nœud n'existe alors plus)
		return
	if not ouvert:
		return
	if evenement.is_action_pressed("haut"):
		_choisie = posmod(_choisie - 1, _lignes().size())
	elif evenement.is_action_pressed("bas"):
		_choisie = posmod(_choisie + 1, _lignes().size())
	elif evenement.is_action_pressed("droite") or evenement.is_action_pressed("action"):
		get_viewport().set_input_as_handled()
		_activer(_choisie, 1)
		return
	elif evenement.is_action_pressed("gauche"):
		get_viewport().set_input_as_handled()
		_activer(_choisie, -1)
		return
	else:
		return
	get_viewport().set_input_as_handled()


## Ouvre la fenêtre (appelé par le bouton « Paramètres » du menu principal).
func ouvrir() -> void:
	if not ouvert:
		_basculer()


func _basculer() -> void:
	ouvert = not ouvert
	_touches.ouvert = false
	_confirmer = 0.0
	_choisie = 0
	get_tree().paused = ouvert
	if ouvert:
		get_tree().call_group("controles_tactiles", "tout_lacher")


func _activer(index: int, sens: int) -> void:
	var cle: String = _lignes()[index].cle
	match cle:
		"reprendre":
			_basculer()
		"touches":
			_touches.ouvrir()
		"menu_principal":
			# Pas de sauvegarde ici : la partie ne se sauvegarde qu'aux feux (« Continuer » reprend au dernier feu).
			if _confirmer > 0.0:
				get_tree().paused = false
				get_tree().change_scene_to_file("res://scenes/menu.tscn")
			else:
				_confirmer = 3.0   # 3 secondes pour confirmer, sinon le bouton revient à la normale
		"difficulte":
			# Vaut dès la prochaine mort ; gardée dans la sauvegarde (sans sauvegarder le reste).
			EtatJoueur.difficulte = DIFFICULTES[posmod(DIFFICULTES.find(EtatJoueur.difficulte) + sens, DIFFICULTES.size())]
			Sauvegarde.ecrire_difficulte(EtatJoueur.difficulte)
		_:
			Parametres.suivant(cle, sens)


func _centre_engrenage() -> Vector2:
	var i := Parametres.echelle_interface()
	return Vector2(get_viewport_rect().size.x - 54 * i, 12 * i)


func _cadre() -> Rect2:
	var hauteur := MARGE * 2 + HAUT_TITRE + _lignes().size() * _ligne_h()
	var ecran := get_viewport_rect().size
	return Rect2(((ecran - Vector2(LARGEUR, hauteur)) / 2).round(), Vector2(LARGEUR, hauteur))


func _rect_ligne(index: int) -> Rect2:
	var cadre := _cadre()
	return Rect2(cadre.position + Vector2(MARGE, MARGE + HAUT_TITRE + index * _ligne_h()), Vector2(LARGEUR - MARGE * 2, _ligne_h() - 1))


## Hauteur d'une ligne : 11 pixels, ou 10 quand il y a trop de lignes pour l'écran (sur PC en jeu, il y en a 15).
## Sur téléphone (moins de lignes), elles gardent 11 pixels : plus faciles à toucher.
func _ligne_h() -> int:
	var place := get_viewport_rect().size.y - MARGE * 2 - HAUT_TITRE
	return clampi(floori(place / _lignes().size()), 10, LIGNE)


func _ligne_sous(point: Vector2) -> int:
	for i in _lignes().size():
		if _rect_ligne(i).has_point(point):
			return i
	return -1


func _draw() -> void:
	if not dans_menu:
		_dessiner_engrenage()
	if not ouvert:
		return
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(ENCRE, 0.45))   # le jeu, assombri derrière
	if _touches.ouvert:
		return   # la fenêtre « Touches » se dessine à la place
	var cadre := _cadre()
	draw_rect(cadre, PAPIER)
	draw_rect(Rect2(cadre.position + Vector2(0.5, 0.5), cadre.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, "Paramètres", cadre.position + Vector2(MARGE, MARGE), ENCRE, false)
	var lignes := _lignes()
	for i in lignes.size():
		var ligne: Dictionary = lignes[i]
		var rect := _rect_ligne(i)
		if ligne.get("bouton", false):
			var attente: bool = ligne.cle == "menu_principal" and _confirmer > 0.0
			draw_rect(rect, ABRICOT if attente or i == _choisie else Color(SABLE, 0.45))
			draw_rect(Rect2(rect.position + Vector2(0.5, 0.5), rect.size - Vector2.ONE), ENCRE, false, 1.0)
			var libelle: String = "Sûr ? Toucher encore" if attente else ligne.nom
			Texte.dessiner(self, libelle, rect.position + Vector2(roundi((rect.size.x - Texte.largeur(libelle)) / 2.0), 2), ENCRE, false)
			continue
		if i == _choisie:
			draw_rect(rect, Color(SABLE, 0.6))
		Texte.dessiner(self, ligne.nom, rect.position + Vector2(2, 2), ENCRE, false)
		var valeur: Variant = EtatJoueur.difficulte if ligne.cle == "difficulte" else Parametres.val(ligne.cle)
		var texte := "< %s >" % TEXTES.get(valeur, str(valeur))
		Texte.dessiner(self, texte, rect.position + Vector2(rect.size.x - 2 - Texte.largeur(texte), 2), ENCRE, false)


## Engrenage : rond clair comme le bouton sac, roue dentée encre au centre.
func _dessiner_engrenage() -> void:
	var i := Parametres.echelle_interface()
	var centre := _centre_engrenage()
	draw_circle(centre, 9.0 * i, Color(PAPIER, 0.55 if ouvert else 0.3))
	for dent in 8:
		var direction := Vector2.from_angle(TAU * dent / 8.0)
		draw_rect(Rect2((centre + direction * 4.5 * i - Vector2.ONE * i).round(), Vector2(2, 2) * i), ENCRE)
	draw_circle(centre, 4.0 * i, ENCRE)
	draw_circle(centre, 1.5 * i, PAPIER)
