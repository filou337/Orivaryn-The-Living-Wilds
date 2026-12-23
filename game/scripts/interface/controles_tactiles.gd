class_name ControlesTactiles
extends Node2D
## Commandes tactiles : joystick flottant (moitié gauche de l'écran) et quatre boutons :
## « course » (en bas à droite, à maintenir), « dash » (au-dessus de course : élan rapide),
## « main » (à gauche du bouton course : ramasser), « poing » (au-dessus de main : frapper)
## et « sac » (en haut à droite, à côté de l'horloge : ouvrir / fermer l'inventaire).
## Rien n'est affiché tant qu'on n'a pas touché l'écran.
## Sur PC, un clic de souris fait comme un doigt : pratique pour tester.
## Toucher (ou cliquer) un objet à portée de main tient Action dessus, comme le bouton « main » (fiche
## docs/fiches/clic_objets.md) ; ce doigt-là ne sert pas au joystick. Même sur PC réglé sur « Jamais ».
##
## Chaque bouton « appuie » sur une action du jeu (comme une touche du clavier) tant qu'on le touche.
##
## Sac ouvert : seul le bouton « sac » reste (pas de joystick ni d'autres boutons), pour que les boutons du sac
## (« Fabriquer », « Poser »…) ne tombent jamais sur un bouton de déplacement.
##
## Paramètres (fiche docs/fiches/parametres.md) : gaucher (joystick à droite, boutons courir et main à gauche),
## taille et visibilité des boutons, affichage sur PC (auto / toujours / jamais), taille de l'interface (bouton sac).

const RAYON := 20.0       # jusqu'où le pouce peut s'éloigner du centre du joystick
const ZONE_MORTE := 0.15  # en dessous, on considère que le pouce ne pousse pas
const PAPIER := Color("F9F6EF")

var _doigt_joystick := -1  # numéro du doigt qui tient le joystick (-1 : aucun)
var _centre := Vector2.ZERO
var _pouce := Vector2.ZERO
var _doigts_boutons := {}  # action → numéro du doigt qui appuie dessus
var _ecran_touche := false
var _loin := {}            # un doigt posé sur un objet hors de portée : { doigt, pos, debut (ms), bouge }
var _icone_main: Texture2D = load("res://assets/interface/main.png")
var _icone_sac: Texture2D = load("res://assets/interface/sac.png")


func _ready() -> void:
	add_to_group("controles_tactiles")
	_ecran_touche = Parametres.val("tactile_pc") == "toujours" and not Parametres.est_mobile()


## Les boutons : action du jeu, centre (selon la taille de l'écran), rayon.
func _boutons() -> Array:
	var taille := get_viewport_rect().size
	var t := Parametres.echelle_boutons()
	var i := Parametres.echelle_interface()
	var courir := Vector2(taille.x - 28 * t, taille.y - 28 * t)
	var action := Vector2(taille.x - (34 + 28 * t), taille.y - 22 * t)
	if Parametres.val("gaucher"):   # en miroir : les boutons passent à gauche
		courir.x = taille.x - courir.x
		action.x = taille.x - action.x
	var dash := courir - Vector2(0, 30 * t)
	var frapper := action - Vector2(0, 30 * t)
	var sac := {"action": "inventaire", "centre": Vector2(taille.x - 33 * i, 12 * i), "rayon": 9.0 * i}
	if _sac_ouvert():
		return [sac]
	return [
		{"action": "courir", "centre": courir, "rayon": 14.0 * t},
		{"action": "dash", "centre": dash, "rayon": 10.0 * t},
		{"action": "action", "centre": action, "rayon": 14.0 * t},
		{"action": "frapper", "centre": frapper, "rayon": 12.0 * t},
		sac,
	]


func _sac_ouvert() -> bool:
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	return inventaire != null and inventaire.ouvert


## Les commandes tactiles sont-elles actives ? Sur PC, « Jamais » les coupe (souris comprise).
func _actives() -> bool:
	return Parametres.est_mobile() or Parametres.val("tactile_pc") != "jamais"


## Lâche tout (à l'ouverture des paramètres : sinon le héros continuerait de marcher pendant la pause).
func tout_lacher() -> void:
	_doigt_joystick = -1
	Commandes.vecteur_tactile = Vector2.ZERO
	for action in _doigts_boutons:
		Input.action_release(action)
	_doigts_boutons.clear()
	_loin = {}
	queue_redraw()


func _process(_delta: float) -> void:
	if _sac_ouvert() and (_doigt_joystick != -1 or _doigts_boutons.keys().any(func(a): return a != "inventaire")):
		tout_lacher()   # le sac vient de s'ouvrir : on lâche le joystick et les boutons tenus
	queue_redraw()   # suit les changements de paramètres


func _input(evenement: InputEvent) -> void:
	if not _actives():
		# PC réglé sur « Jamais » : pas de joystick ni de boutons, mais le clic sur un objet reste.
		if evenement is InputEventScreenTouch and evenement.pressed:
			_toucher_le_monde(evenement)
		elif evenement is InputEventScreenTouch:
			_lacher_doigt(evenement.index)
		return
	if Parametres.val("tactile_pc") == "toujours":
		_ecran_touche = true
	if evenement is InputEventScreenTouch:
		_ecran_touche = true
		if evenement.pressed:
			var sur_bouton := false
			for bouton in _boutons():
				if not _doigts_boutons.has(bouton.action) and evenement.position.distance_to(bouton.centre) < bouton.rayon * 1.5:
					_doigts_boutons[bouton.action] = evenement.index
					Input.action_press(bouton.action)
					sur_bouton = true
			var cote_joystick: bool = evenement.position.x < get_viewport_rect().size.x / 2
			if Parametres.val("gaucher"):
				cote_joystick = not cote_joystick
			var jauges := get_tree().get_first_node_in_group("jauges")
			if jauges and jauges.sur_une_main(evenement.position):
				sur_bouton = true   # les places des mains (en haut à gauche) : pas le joystick
			if not sur_bouton and _toucher_le_monde(evenement):
				sur_bouton = true   # un objet à portée : ce doigt tient Action, pas le joystick
			if not sur_bouton and _doigt_joystick == -1 and cote_joystick and not _sac_ouvert():
				_doigt_joystick = evenement.index
				_centre = evenement.position
				_pouce = evenement.position
		else:
			if evenement.index == _doigt_joystick:
				_doigt_joystick = -1
				Commandes.vecteur_tactile = Vector2.ZERO
			_lacher_doigt(evenement.index)
		queue_redraw()
	elif evenement is InputEventScreenDrag and not _loin.is_empty() and evenement.index == _loin.doigt:
		_loin.bouge = _loin.bouge or evenement.position.distance_to(_loin.pos) > 4.0   # le doigt glisse : c'est le joystick, pas un toucher sur l'objet lointain
	if evenement is InputEventScreenDrag and evenement.index == _doigt_joystick:
		var rayon := RAYON * Parametres.echelle_boutons()
		var ecart: Vector2 = (evenement.position - _centre).limit_length(rayon)
		_pouce = _centre + ecart
		var vecteur := ecart / rayon
		Commandes.vecteur_tactile = vecteur if vecteur.length() > ZONE_MORTE else Vector2.ZERO
		queue_redraw()


## Un doigt (ou un clic) qui se pose : sur un objet à portée, il tient Action (vrai : le doigt est pris).
## Sur un objet trop loin, on retient le doigt : s'il se lève vite sans glisser, le héros dit « Trop loin ».
func _toucher_le_monde(evenement: InputEventScreenTouch) -> bool:
	var heros := get_tree().get_first_node_in_group("heros")
	if heros == null or _sac_ouvert() or _doigts_boutons.has("action"):
		return false
	match heros.clic_monde(evenement.position):
		"portee":
			_doigts_boutons["action"] = evenement.index
			Input.action_press("action")
			return true
		"loin":
			_loin = {"doigt": evenement.index, "pos": evenement.position, "debut": Time.get_ticks_msec(), "bouge": false}
	return false


## Un doigt se lève : on lâche ce qu'il tenait (bouton, Action sur un objet) ; « Trop loin » si c'était un toucher bref.
func _lacher_doigt(doigt: int) -> void:
	for action in _doigts_boutons.keys():
		if _doigts_boutons[action] == doigt:
			_doigts_boutons.erase(action)
			Input.action_release(action)
	if not _loin.is_empty() and _loin.doigt == doigt:
		var heros := get_tree().get_first_node_in_group("heros")
		if heros and not _loin.bouge and Time.get_ticks_msec() - _loin.debut < 350:
			heros.trop_loin()
		_loin = {}


func _draw() -> void:
	if not _ecran_touche or not _actives():
		return
	var o := Parametres.opacite_boutons()
	if _doigt_joystick != -1:
		draw_arc(_centre, RAYON * Parametres.echelle_boutons(), 0, TAU, 32, Color(PAPIER, minf(0.4 * o, 1.0)), 1.0)
		draw_circle(_pouce, 7 * Parametres.echelle_boutons(), Color(PAPIER, minf(0.5 * o, 1.0)))
	for bouton in _boutons():
		var centre: Vector2 = bouton.centre
		draw_circle(centre, bouton.rayon, Color(PAPIER, minf((0.55 if _doigts_boutons.has(bouton.action) else 0.3) * o, 1.0)))
		match bouton.action:
			"courir":
				for decalage in [-3, 2]:  # deux chevrons « >> »
					_dessiner_chevron(centre + Vector2(decalage + 2, 0), 4)
			"action":
				draw_texture(_icone_main, (centre - Vector2(4, 4)).round())
			"dash":
				for decalage in [-4, 0, 4]:  # trois petits chevrons « >>> »
					_dessiner_chevron(centre + Vector2(decalage + 1, 0), 3)
			"frapper":   # un poing : le dos de la main et trois doigts repliés
				var c := centre.round()
				draw_rect(Rect2(c + Vector2(-4, -3), Vector2(8, 6)), Color(PAPIER, 0.9), false, 1.0)
				for x in [-1, 2]:
					draw_line(c + Vector2(x, -3), c + Vector2(x, 0), Color(PAPIER, 0.9), 1.0)
				draw_line(c + Vector2(-5, 3), c + Vector2(-5, 5), Color(PAPIER, 0.9), 1.0)
			"inventaire":
				var i := Parametres.echelle_interface()
				draw_texture_rect(_icone_sac, Rect2((centre - Vector2(7, 7) * i).round(), Vector2(14, 14) * i), false)


## Un chevron « > », la pointe à droite, pixel par pixel : une ligne oblique de 1 pixel ne s'affichait pas.
func _dessiner_chevron(pointe: Vector2, taille: int) -> void:
	for i in range(-taille, taille + 1):
		draw_rect(Rect2((pointe + Vector2(-absi(i), i)).round(), Vector2.ONE), Color(PAPIER, 0.9))
