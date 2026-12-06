class_name ControlesTactiles
extends Node2D
## Commandes tactiles : joystick flottant (moitié gauche de l'écran) et trois boutons :
## « course » (en bas à droite, à maintenir), « main » (à gauche du bouton course : ramasser)
## et « sac » (en haut à droite, à côté de l'horloge : ouvrir / fermer l'inventaire).
## Rien n'est affiché tant qu'on n'a pas touché l'écran.
## Sur PC, un clic de souris fait comme un doigt : pratique pour tester.
##
## Chaque bouton « appuie » sur une action du jeu (comme une touche du clavier) tant qu'on le touche.

const RAYON := 20.0       # jusqu'où le pouce peut s'éloigner du centre du joystick
const ZONE_MORTE := 0.15  # en dessous, on considère que le pouce ne pousse pas
const PAPIER := Color("F9F6EF")

var _doigt_joystick := -1  # numéro du doigt qui tient le joystick (-1 : aucun)
var _centre := Vector2.ZERO
var _pouce := Vector2.ZERO
var _doigts_boutons := {}  # action → numéro du doigt qui appuie dessus
var _ecran_touche := false
var _icone_main: Texture2D = load("res://assets/interface/main.png")
var _icone_sac: Texture2D = load("res://assets/interface/sac.png")


## Les boutons : action du jeu, centre (selon la taille de l'écran), rayon.
func _boutons() -> Array:
	var taille := get_viewport_rect().size
	return [
		{"action": "courir", "centre": Vector2(taille.x - 28, taille.y - 28), "rayon": 14.0},
		{"action": "action", "centre": Vector2(taille.x - 62, taille.y - 22), "rayon": 14.0},
		{"action": "inventaire", "centre": Vector2(taille.x - 33, 12), "rayon": 9.0},
	]


func _input(evenement: InputEvent) -> void:
	if evenement is InputEventScreenTouch:
		_ecran_touche = true
		if evenement.pressed:
			var sur_bouton := false
			for bouton in _boutons():
				if not _doigts_boutons.has(bouton.action) and evenement.position.distance_to(bouton.centre) < bouton.rayon * 1.5:
					_doigts_boutons[bouton.action] = evenement.index
					Input.action_press(bouton.action)
					sur_bouton = true
			if not sur_bouton and _doigt_joystick == -1 and evenement.position.x < get_viewport_rect().size.x / 2:
				_doigt_joystick = evenement.index
				_centre = evenement.position
				_pouce = evenement.position
		else:
			if evenement.index == _doigt_joystick:
				_doigt_joystick = -1
				Commandes.vecteur_tactile = Vector2.ZERO
			for action in _doigts_boutons.keys():
				if _doigts_boutons[action] == evenement.index:
					_doigts_boutons.erase(action)
					Input.action_release(action)
		queue_redraw()
	elif evenement is InputEventScreenDrag and evenement.index == _doigt_joystick:
		var ecart: Vector2 = (evenement.position - _centre).limit_length(RAYON)
		_pouce = _centre + ecart
		var vecteur := ecart / RAYON
		Commandes.vecteur_tactile = vecteur if vecteur.length() > ZONE_MORTE else Vector2.ZERO
		queue_redraw()


func _draw() -> void:
	if not _ecran_touche:
		return
	if _doigt_joystick != -1:
		draw_arc(_centre, RAYON, 0, TAU, 32, Color(PAPIER, 0.4), 1.0)
		draw_circle(_pouce, 7, Color(PAPIER, 0.5))
	for bouton in _boutons():
		var centre: Vector2 = bouton.centre
		draw_circle(centre, bouton.rayon, Color(PAPIER, 0.55 if _doigts_boutons.has(bouton.action) else 0.3))
		match bouton.action:
			"courir":
				for decalage in [-3, 2]:  # deux chevrons « >> »
					var pointe := centre + Vector2(decalage + 2, 0)
					draw_line(pointe + Vector2(-3, -4), pointe, Color(PAPIER, 0.9), 1.0)
					draw_line(pointe + Vector2(-3, 4), pointe, Color(PAPIER, 0.9), 1.0)
			"action":
				draw_texture(_icone_main, (centre - Vector2(4, 4)).round())
			"inventaire":
				draw_texture(_icone_sac, (centre - Vector2(7, 7)).round())
