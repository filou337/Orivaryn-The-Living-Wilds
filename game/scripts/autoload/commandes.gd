extends Node
## Déclare les commandes du jeu (clavier) et reçoit celles du tactile.
##
## Les touches sont déclarées par leur POSITION sur le clavier : la touche « W » d'un clavier
## QWERTY est la touche « Z » d'un clavier AZERTY. ZQSD marche donc en AZERTY, WASD en QWERTY.

## Direction donnée par le joystick tactile (longueur de 0 à 1). Vector2.ZERO si on ne le touche pas.
var vecteur_tactile := Vector2.ZERO


## Les commandes que le joueur peut changer (fenêtre Touches des Paramètres), avec leurs deux touches par défaut
## (0 = pas de touche). Fiche : docs/fiches/parametres.md
const DEFAUT := {
	"haut": [KEY_W, KEY_UP],
	"bas": [KEY_S, KEY_DOWN],
	"gauche": [KEY_A, KEY_LEFT],
	"droite": [KEY_D, KEY_RIGHT],
	"courir": [KEY_SHIFT, 0],
	"dash": [KEY_C, 0],                  # élan rapide (fiche docs/fiches/dash.md)
	"frapper": [KEY_F, 0],               # coup de bâton (fiche docs/fiches/frappe.md)
	"action": [KEY_E, KEY_SPACE],        # ramasser, boire, allumer le feu…
	"inventaire": [KEY_I, KEY_TAB],      # ouvrir / fermer le sac
	"main_gauche": [KEY_G, 0],           # sac ouvert : tenir l'objet choisi en main gauche ; sinon : la ranger
	"main_droite": [KEY_H, 0],           # pareil, main droite (fiche docs/fiches/torche.md)
	"parametres": [KEY_ESCAPE, KEY_P],   # ouvrir / fermer les paramètres (met le jeu en pause)
}
## Touches qu'on ne peut pas choisir : Échap (annuler), Entrée (valider), outils de test, plein écran.
const RESERVEES := [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_F8, KEY_F9, KEY_F11, KEY_T, KEY_R]
## Noms affichés des touches spéciales (les lettres prennent le nom de ton clavier : Z en AZERTY).
const NOMS := {
	KEY_UP: "Fl. haut", KEY_DOWN: "Fl. bas", KEY_LEFT: "Fl. gauche", KEY_RIGHT: "Fl. droite",
	KEY_SPACE: "Espace", KEY_SHIFT: "Maj", KEY_TAB: "Tab", KEY_ESCAPE: "Échap", KEY_CTRL: "Ctrl",
	KEY_ALT: "Alt", KEY_CAPSLOCK: "Verr. maj", KEY_BACKSPACE: "Ret. arr.", KEY_DELETE: "Suppr",
	KEY_ENTER: "Entrée", KEY_KP_ENTER: "Entrée", KEY_INSERT: "Inser", KEY_HOME: "Début", KEY_END: "Fin",
	KEY_PAGEUP: "Page haut", KEY_PAGEDOWN: "Page bas",
}

## Les touches actuelles : { "haut": [touche principale, seconde touche], … } (positions sur le clavier).
var touches := {}


func _ready() -> void:
	par_defaut()
	_ajouter("entree", [KEY_ENTER, KEY_KP_ENTER])  # ouvre les paramètres ; dedans, valide la ligne choisie
	_ajouter("plein_ecran", [KEY_F11])
	_ajouter("onglet", [KEY_R])  # dans le sac : onglet « Sac » ↔ « Fabriquer » (fiche docs/fiches/fabrication.md)
	# Outils de test : dans le jeu publié, ces commandes existent toujours mais n'ont aucune touche
	# (sinon F9 effacerait la partie d'un joueur d'un seul appui).
	var essai := OS.is_debug_build()
	_ajouter("accelerer_temps", [KEY_T] if essai else [])
	_ajouter("effacer_sauvegarde", [KEY_F9] if essai else [])   # nouvelle partie


## Remet toutes les touches par défaut.
func par_defaut() -> void:
	touches = DEFAUT.duplicate(true)
	_appliquer()


## Reprend des touches sauvegardées (parametres.json). Une commande mal écrite garde ses touches par défaut.
func definir(sauvees: Dictionary) -> void:
	for action in DEFAUT:
		var paire = sauvees.get(action)
		if paire is Array and paire.size() == 2:
			touches[action] = [int(paire[0]), int(paire[1])]   # le JSON rend des décimaux
	_appliquer()


## Met la touche `touche` à la place `place` (0 ou 1) de `action`. Si une autre commande l'utilisait déjà,
## elle récupère l'ancienne touche (échange). Renvoie "" si c'est fait, sinon le message à afficher.
func assigner(action: String, place: int, touche: int) -> String:
	if touche in RESERVEES:
		return "Touche réservée"
	var ancienne: int = touches[action][place]
	for autre in touches:
		for autre_place in 2:
			if touches[autre][autre_place] == touche and not (autre == action and autre_place == place):
				# Sans ancienne touche à lui donner, l'autre commande ne doit pas se retrouver sans touche.
				if ancienne == 0 and touches[autre][1 - autre_place] == 0:
					return "Seule touche de cette commande"
				touches[autre][autre_place] = ancienne
	touches[action][place] = touche
	_appliquer()
	return ""


## Vide la place `place` de `action` (Retour arrière). Refusé si c'est la dernière touche de la commande.
func vider(action: String, place: int) -> String:
	if touches[action][1 - place] == 0:
		return "Il faut au moins une touche"
	touches[action][place] = 0
	_appliquer()
	return ""


## Le nom d'une touche, tel qu'il est écrit sur ton clavier.
func nom_touche(touche: int) -> String:
	if touche == 0:
		return "-"
	if NOMS.has(touche):
		return NOMS[touche]
	var etiquette := DisplayServer.keyboard_get_label_from_physical(touche) as Key
	var nom := OS.get_keycode_string(etiquette if etiquette != KEY_NONE else touche)
	return nom.left(10)


## Recrée les touches de chaque commande changeable dans Godot (InputMap).
func _appliquer() -> void:
	for action in touches:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		_ajouter(action, touches[action].filter(func(t): return t != 0))


## Direction voulue par le joueur, clavier ou tactile (longueur de 0 à 1).
func direction() -> Vector2:
	if vecteur_tactile != Vector2.ZERO:
		return vecteur_tactile
	return Input.get_vector("gauche", "droite", "haut", "bas")


func _ajouter(action: String, liste: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for touche in liste:
		var evenement := InputEventKey.new()
		evenement.physical_keycode = touche
		InputMap.action_add_event(action, evenement)
