class_name FenetreTouches
extends Node2D
## La fenêtre « Touches », ouverte depuis les Paramètres (PC) : une ligne par commande, avec deux touches.
## Toucher une case (ou la choisir au clavier, puis Action / Entrée) : la touche suivante la remplace.
## Échap annule, Retour arrière vide la case. Si la touche sert déjà ailleurs : échange automatique.
## Le jeu reste en pause (ce nœud tourne toujours : process_mode = ALWAYS).
## Les touches vivent dans l'autoload Commandes ; Parametres les enregistre. Fiche : docs/fiches/parametres.md

const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const LARGEUR := 170
const LIGNE := 10   # 10 px : 12 commandes + 2 boutons tiennent dans les 180 px de haut
const MARGE := 6
const HAUT_TITRE := 14
const BAS_MESSAGE := 10        # la ligne de message, sous les boutons
const COLONNES := [70, 118]    # où commencent les deux cases de touches (depuis le bord gauche)
const LARGEUR_CASE := 44

## Les commandes, dans l'ordre affiché, et leur nom.
const NOMS := {
	"haut": "Haut", "bas": "Bas", "gauche": "Gauche", "droite": "Droite", "courir": "Courir", "dash": "Dash/roulade",
	"frapper": "Frapper", "action": "Action", "inventaire": "Sac",
	"main_gauche": "Main gauche", "main_droite": "Main droite", "parametres": "Paramètres",
}
const BOUTONS := ["Touches par défaut", "Retour"]

var ouvert := false

var _ligne := 0            # ligne choisie (les commandes, puis les deux boutons)
var _colonne := 0          # case choisie sur la ligne : 0 = touche principale, 1 = seconde
var _attend := false       # vrai : on attend la touche à mettre dans la case choisie
var _message := ""
var _message_reste := 0.0
var _confirmer := 0.0      # > 0 : « Touches par défaut » touché une fois, on attend la confirmation


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func ouvrir() -> void:
	ouvert = true
	_ligne = 0
	_colonne = 0
	_attend = false
	_message = ""


func _process(delta: float) -> void:
	_message_reste = maxf(_message_reste - delta, 0.0)
	_confirmer = maxf(_confirmer - delta, 0.0)
	queue_redraw()


func _commandes() -> Array:
	return NOMS.keys()


func _nombre_lignes() -> int:
	return _commandes().size() + BOUTONS.size()


func _input(evenement: InputEvent) -> void:
	if not ouvert:
		return
	get_viewport().set_input_as_handled()   # tant que la fenêtre est ouverte, rien ne passe derrière
	if _attend:
		_attendre_touche(evenement)
		return
	if evenement is InputEventScreenTouch and evenement.pressed:
		_toucher(evenement.position)
	elif evenement.is_action_pressed("parametres") or (evenement is InputEventKey and evenement.pressed \
			and evenement.physical_keycode == KEY_ESCAPE):
		ouvert = false   # retour aux Paramètres
	elif evenement.is_action_pressed("haut"):
		_ligne = posmod(_ligne - 1, _nombre_lignes())
	elif evenement.is_action_pressed("bas"):
		_ligne = posmod(_ligne + 1, _nombre_lignes())
	elif evenement.is_action_pressed("gauche") or evenement.is_action_pressed("droite"):
		_colonne = 1 - _colonne
	elif evenement.is_action_pressed("action") or evenement.is_action_pressed("entree"):
		_valider()


## Pendant l'attente : la prochaine touche pressée va dans la case. Échap annule, Retour arrière vide.
func _attendre_touche(evenement: InputEvent) -> void:
	if evenement is InputEventScreenTouch and evenement.pressed:
		_attend = false   # toucher ailleurs annule
		return
	if not (evenement is InputEventKey and evenement.pressed and not evenement.echo):
		return
	var touche: int = evenement.physical_keycode
	var action: String = _commandes()[_ligne]
	_attend = false
	match touche:
		KEY_ESCAPE:
			return
		KEY_BACKSPACE:
			_dire(Commandes.vider(action, _colonne))
		_:
			_dire(Commandes.assigner(action, _colonne, touche))
	Parametres.ecrire()


func _toucher(point: Vector2) -> void:
	for i in _nombre_lignes():
		if i < _commandes().size():
			for colonne in 2:
				if _rect_case(i, colonne).has_point(point):
					_ligne = i
					_colonne = colonne
					_valider()
					return
		elif _rect_ligne(i).has_point(point):
			_ligne = i
			_valider()
			return


func _valider() -> void:
	if _ligne < _commandes().size():
		_attend = true
		return
	match BOUTONS[_ligne - _commandes().size()]:
		"Retour":
			ouvert = false
		"Touches par défaut":
			if _confirmer > 0.0:
				_confirmer = 0.0
				Commandes.par_defaut()
				Parametres.ecrire()
				_dire("Touches par défaut remises")
			else:
				_confirmer = 3.0


func _dire(texte: String) -> void:
	_message = texte
	_message_reste = 2.0 if texte != "" else 0.0


func _cadre() -> Rect2:
	var hauteur := MARGE * 2 + HAUT_TITRE + _nombre_lignes() * LIGNE + BAS_MESSAGE
	var ecran := get_viewport_rect().size
	return Rect2(((ecran - Vector2(LARGEUR, hauteur)) / 2).round(), Vector2(LARGEUR, hauteur))


func _rect_ligne(index: int) -> Rect2:
	var cadre := _cadre()
	return Rect2(cadre.position + Vector2(MARGE, MARGE + HAUT_TITRE + index * LIGNE), Vector2(LARGEUR - MARGE * 2, LIGNE - 1))


func _rect_case(index: int, colonne: int) -> Rect2:
	var ligne := _rect_ligne(index)
	return Rect2(Vector2(_cadre().position.x + COLONNES[colonne], ligne.position.y), Vector2(LARGEUR_CASE, LIGNE - 1))


func _draw() -> void:
	if not ouvert:
		return
	var cadre := _cadre()
	draw_rect(cadre, PAPIER)
	draw_rect(Rect2(cadre.position + Vector2(0.5, 0.5), cadre.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, "Touches", cadre.position + Vector2(MARGE, MARGE), ENCRE, false)
	Texte.dessiner(self, "1re", cadre.position + Vector2(COLONNES[0] + 2, MARGE), ENCRE, false)
	Texte.dessiner(self, "2e", cadre.position + Vector2(COLONNES[1] + 2, MARGE), ENCRE, false)
	var commandes := _commandes()
	for i in commandes.size():
		var ligne := _rect_ligne(i)
		Texte.dessiner(self, NOMS[commandes[i]], ligne.position + Vector2(2, 2), ENCRE, false)
		for colonne in 2:
			var case := _rect_case(i, colonne)
			var choisie := i == _ligne and colonne == _colonne
			draw_rect(case, ABRICOT if choisie and _attend else Color(SABLE, 0.8 if choisie else 0.35))
			draw_rect(Rect2(case.position + Vector2(0.5, 0.5), case.size - Vector2.ONE), ENCRE, false, 1.0)
			var nom := "..." if choisie and _attend else Commandes.nom_touche(Commandes.touches[commandes[i]][colonne])
			Texte.dessiner(self, nom, case.position + Vector2(roundi((LARGEUR_CASE - Texte.largeur(nom)) / 2.0), 2), ENCRE, false)
	for b in BOUTONS.size():
		var i := commandes.size() + b
		var rect := _rect_ligne(i)
		var attente: bool = BOUTONS[b] == "Touches par défaut" and _confirmer > 0.0
		draw_rect(rect, ABRICOT if attente or i == _ligne else Color(SABLE, 0.45))
		draw_rect(Rect2(rect.position + Vector2(0.5, 0.5), rect.size - Vector2.ONE), ENCRE, false, 1.0)
		var libelle: String = "Sûr ? Toucher encore" if attente else BOUTONS[b]
		Texte.dessiner(self, libelle, rect.position + Vector2(roundi((rect.size.x - Texte.largeur(libelle)) / 2.0), 2), ENCRE, false)
	# Ligne de message : consigne pendant l'attente, sinon le dernier message (« Touche réservée »…).
	var texte := "Appuie sur une touche (Échap : annuler)" if _attend else (_message if _message_reste > 0.0 else "")
	if texte != "":
		Texte.dessiner(self, texte, cadre.position + Vector2(MARGE, cadre.size.y - MARGE - 7), ENCRE, false)
