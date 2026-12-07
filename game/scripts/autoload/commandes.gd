extends Node
## Déclare les commandes du jeu (clavier) et reçoit celles du tactile.
##
## Les touches sont déclarées par leur POSITION sur le clavier : la touche « W » d'un clavier
## QWERTY est la touche « Z » d'un clavier AZERTY. ZQSD marche donc en AZERTY, WASD en QWERTY.

## Direction donnée par le joystick tactile (longueur de 0 à 1). Vector2.ZERO si on ne le touche pas.
var vecteur_tactile := Vector2.ZERO


func _ready() -> void:
	_ajouter("haut", [KEY_W, KEY_UP])
	_ajouter("bas", [KEY_S, KEY_DOWN])
	_ajouter("gauche", [KEY_A, KEY_LEFT])
	_ajouter("droite", [KEY_D, KEY_RIGHT])
	_ajouter("courir", [KEY_SHIFT])
	_ajouter("action", [KEY_E, KEY_SPACE])        # ramasser (et plus tard : boire, parler…)
	_ajouter("inventaire", [KEY_I, KEY_TAB])      # ouvrir / fermer le sac
	_ajouter("parametres", [KEY_ESCAPE, KEY_P])   # ouvrir / fermer les paramètres (met le jeu en pause)
	_ajouter("entree", [KEY_ENTER, KEY_KP_ENTER])  # ouvre les paramètres ; dedans, valide la ligne choisie
	_ajouter("plein_ecran", [KEY_F11])
	_ajouter("accelerer_temps", [KEY_T])  # outil de test
	_ajouter("effacer_sauvegarde", [KEY_F9])  # outil de test : nouvelle partie


## Direction voulue par le joueur, clavier ou tactile (longueur de 0 à 1).
func direction() -> Vector2:
	if vecteur_tactile != Vector2.ZERO:
		return vecteur_tactile
	return Input.get_vector("gauche", "droite", "haut", "bas")


func _ajouter(action: String, touches: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for touche in touches:
		var evenement := InputEventKey.new()
		evenement.physical_keycode = touche
		InputMap.action_add_event(action, evenement)
