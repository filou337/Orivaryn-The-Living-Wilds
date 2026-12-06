class_name ControlesTactiles
extends Node2D
## Commandes tactiles : joystick flottant (moitié gauche de l'écran) et bouton « course »
## (en bas à droite, à maintenir). Rien n'est affiché tant qu'on n'a pas touché l'écran.
## Sur PC, un clic de souris fait comme un doigt : pratique pour tester.

const RAYON := 20.0       # jusqu'où le pouce peut s'éloigner du centre du joystick
const ZONE_MORTE := 0.15  # en dessous, on considère que le pouce ne pousse pas
const RAYON_BOUTON := 14.0
const PAPIER := Color("F9F6EF")

var _doigt_joystick := -1  # numéro du doigt qui tient le joystick (-1 : aucun)
var _centre := Vector2.ZERO
var _pouce := Vector2.ZERO
var _doigt_course := -1
var _ecran_touche := false


func _input(evenement: InputEvent) -> void:
	if evenement is InputEventScreenTouch:
		_ecran_touche = true
		if evenement.pressed:
			if _doigt_course == -1 and evenement.position.distance_to(_centre_bouton()) < RAYON_BOUTON * 1.5:
				_doigt_course = evenement.index
				Input.action_press("courir")
			elif _doigt_joystick == -1 and evenement.position.x < get_viewport_rect().size.x / 2:
				_doigt_joystick = evenement.index
				_centre = evenement.position
				_pouce = evenement.position
		else:
			if evenement.index == _doigt_joystick:
				_doigt_joystick = -1
				Commandes.vecteur_tactile = Vector2.ZERO
			if evenement.index == _doigt_course:
				_doigt_course = -1
				Input.action_release("courir")
		queue_redraw()
	elif evenement is InputEventScreenDrag and evenement.index == _doigt_joystick:
		var ecart: Vector2 = (evenement.position - _centre).limit_length(RAYON)
		_pouce = _centre + ecart
		var vecteur := ecart / RAYON
		Commandes.vecteur_tactile = vecteur if vecteur.length() > ZONE_MORTE else Vector2.ZERO
		queue_redraw()


func _centre_bouton() -> Vector2:
	var taille := get_viewport_rect().size
	return Vector2(taille.x - 28, taille.y - 28)


func _draw() -> void:
	if not _ecran_touche:
		return
	if _doigt_joystick != -1:
		draw_arc(_centre, RAYON, 0, TAU, 32, Color(PAPIER, 0.4), 1.0)
		draw_circle(_pouce, 7, Color(PAPIER, 0.5))
	var bouton := _centre_bouton()
	draw_circle(bouton, RAYON_BOUTON, Color(PAPIER, 0.55 if _doigt_course != -1 else 0.3))
	for decalage in [-3, 2]:  # deux chevrons « >> »
		var pointe := bouton + Vector2(decalage + 2, 0)
		draw_line(pointe + Vector2(-3, -4), pointe, Color(PAPIER, 0.9), 1.0)
		draw_line(pointe + Vector2(-3, 4), pointe, Color(PAPIER, 0.9), 1.0)
