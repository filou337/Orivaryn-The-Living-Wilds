extends Node2D
## Scène principale du prototype : la zone où est le héros (la Lisière ou la Gueule), la lumière du jour/nuit
## et l'interface. Au lancement, elle relit la partie (reprise ou sauvegarde) ; en passant par une entrée, elle
## fait le fondu et change de zone (fiche docs/fiches/passage_grotte.md).

## Teinte de pleine nuit : vers le bleu nuit #2E3A55, en plus clair pour rester lisible.
const TEINTE_NUIT := Color(0.38, 0.44, 0.64)
## Teinte chaude du crépuscule et de l'aube (vers l'abricot).
const TEINTE_CHAUDE := Color(1.0, 0.78, 0.58)
## Teinte sous terre, de jour comme de nuit : presque noir (fiche docs/fiches/gueule.md) ; on n'y voit que ce
## qu'éclairent les lumières (halo du héros, torche, feu, lucioles, bassins qui luisent, jour par l'ouverture).
const TEINTE_GROTTE := Color(0.05, 0.05, 0.08)
## Durée de chaque moitié du fondu du passage (s'assombrir, se rallumer).
const FONDU_PASSAGE_S := 0.5

var _lumiere: CanvasModulate
var _zone: Zone
var _voile: ColorRect   # écran noir de la mort (provisoire)
var _parametres: FenetreParametres
var _en_passage := false   # pendant le fondu d'un passage : pas de second passage, pas de reprise
var _place_reprise = null  # la place du héros lue dans une reprise (sinon null : au dernier feu)


func _ready() -> void:
	Sons.ambiance_active = true   # forêt, nuit ou grotte en fond (fiche docs/fiches/sons.md)
	EtatJoueur.en_jeu = true
	_zone = _creer_zone(_lire_partie(), null)
	for nom in Zone.ZONES:
		CacheSol.preparer(nom)   # le sol des autres zones se dessine en arrière-plan : passages sans attente
	# CanvasModulate teinte tout le monde (mais pas l'interface, qui est sur un autre calque).
	_lumiere = CanvasModulate.new()
	_lumiere.add_to_group("lumiere_monde")   # Mitis s'en sert pour que ses yeux brillent la nuit
	add_child(_lumiere)
	var interface := CanvasLayer.new()
	add_child(interface)
	interface.add_child(Instinct.new())   # en premier : sous les jauges et les boutons
	interface.add_child(Horloge.new())
	interface.add_child(Jauges.new())
	interface.add_child(Inventaire.new())
	interface.add_child(ControlesTactiles.new())
	interface.add_child(PanneauCabane.new())   # après les commandes tactiles : il reçoit les touchers avant elles
	_voile = ColorRect.new()
	_voile.color = Color("2A2620", 0.0)
	_voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voile.set_anchors_preset(Control.PRESET_FULL_RECT)
	interface.add_child(_voile)
	# Ajoutée en dernier : dessinée par-dessus tout, et reçoit les touches avant les commandes tactiles.
	_parametres = FenetreParametres.new()
	interface.add_child(_parametres)
	EtatJoueur.mort.connect(_mourir)


## Relit la partie : la reprise (le jeu a été interrompu) passe avant la sauvegarde des feux, et ne sert
## qu'une fois. Remet le joueur et l'heure, retient l'état des zones, et dit dans quelle zone commencer.
func _lire_partie() -> String:
	var donnees := {}
	if Sauvegarde.reprise_existe():
		donnees = Sauvegarde.lire(Sauvegarde.CHEMIN_REPRISE)
		Sauvegarde.effacer_reprise()
	elif Sauvegarde.existe():
		donnees = Sauvegarde.lire()
	Sauvegarde.memoriser(donnees)
	if donnees.is_empty():
		return "lisiere"
	EtatJoueur.depuis_dict(donnees.get("joueur", {}))
	Temps.secondes = float(donnees.get("temps", {}).get("secondes", 0.0))
	Temps.total = float(donnees.get("temps", {}).get("total", 0.0))
	var place = donnees.get("heros")
	if place is Dictionary:
		_place_reprise = Vector2(float(place.x), float(place.y))
	var nom: String = donnees.get("zone_actuelle", "lisiere")
	return nom if Zone.ZONES.has(nom) else "lisiere"


## Construit une zone et la met en premier (sous la lumière et l'interface). arrivee : voir Zone.arrivee
## (au lancement : la place de la reprise s'il y en a une).
func _creer_zone(nom: String, arrivee) -> Zone:
	var zone := Zone.new()
	zone.nom = nom
	zone.etat_depart = Sauvegarde.zones.get(nom, {})
	zone.arrivee = arrivee if arrivee != null else _place_reprise
	_place_reprise = null
	zone.passage.connect(_passer)
	add_child(zone)
	move_child(zone, 0)
	return zone


## Quitte la zone actuelle (son état est gardé en mémoire) et construit l'autre.
## remove_child d'abord : sinon l'ancienne zone resterait dans les groupes (« feux »…) jusqu'à la fin de l'image.
func _changer_zone(nom: String, arrivee) -> void:
	Sauvegarde.zones[_zone.nom] = _zone.etat_zone()
	var ancienne := _zone
	remove_child(ancienne)
	ancienne.queue_free()
	_zone = _creer_zone(nom, arrivee)


## Le héros marche dans une entrée : l'écran s'assombrit, la zone change, l'écran se rallume.
## Le monde est figé pendant le fondu (ni le héros ni les bêtes ne bougent).
func _passer(vers: String) -> void:
	if _en_passage or not EtatJoueur.en_vie:
		return
	_en_passage = true
	# La nuit, si Mitis le poursuit tout près de l'ouverture, elle le suivra (fiche docs/fiches/passage_grotte.md).
	var mitis := get_tree().get_first_node_in_group("mitis") as Mitis
	var suivi := mitis != null and mitis.suit_le_heros()
	_zone.process_mode = Node.PROCESS_MODE_DISABLED
	var fondu := create_tween()
	fondu.tween_property(_voile, "color:a", 1.0, FONDU_PASSAGE_S)
	fondu.tween_callback(func():
		_changer_zone(vers, "entree")
		if suivi:
			var la_suivante := get_tree().get_first_node_in_group("mitis") as Mitis
			if la_suivante:
				la_suivante.arriver_derriere()   # elle arrive par l'ouverture, 2 à 3 s après lui
		_zone.process_mode = Node.PROCESS_MODE_DISABLED)
	fondu.tween_property(_voile, "color:a", 0.0, FONDU_PASSAGE_S)
	fondu.tween_callback(func():
		_zone.process_mode = Node.PROCESS_MODE_INHERIT
		_en_passage = false)


## La mort : l'écran s'assombrit, la zone s'occupe du reste (baluchon, malus), le héros revient au dernier
## feu (dans l'autre zone s'il y est), puis l'écran se rallume. Fiche : docs/fiches/mort_reapparition.md
func _mourir() -> void:
	var fondu := create_tween()
	fondu.tween_property(_voile, "color:a", 1.0, 1.2)
	fondu.tween_callback(_apres_mort)
	fondu.tween_interval(0.6)
	fondu.tween_property(_voile, "color:a", 0.0, 1.0)


func _apres_mort() -> void:
	_zone.mourir()
	var cible := EtatJoueur.zone_feu if EtatJoueur.dernier_feu != "" else "lisiere"
	if cible != _zone.nom:
		_changer_zone(cible, null)
	_zone.revenir_au_feu()


## Le système prévient le jeu : on écrit la reprise quand le téléphone met le jeu en arrière-plan (appel, autre
## appli) ou quand on ferme la fenêtre ; au retour, la reprise ne sert plus et le jeu attend en pause.
## Fiche : docs/fiches/mort_reapparition.md (sauvegarde d'interruption)
func _notification(quoi: int) -> void:
	match quoi:
		NOTIFICATION_APPLICATION_PAUSED:   # téléphone : le jeu passe en arrière-plan
			if not _en_passage:
				_zone.sauvegarder_reprise()
			_parametres.ouvrir()   # ouvrir les Paramètres met le jeu en pause
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST:   # fermer la fenêtre, touche Retour
			if not _en_passage:
				_zone.sauvegarder_reprise()
		NOTIFICATION_APPLICATION_RESUMED:   # téléphone : on revient dans le jeu, la partie continue
			Sauvegarde.effacer_reprise()


## F9 (outil de test) : efface la sauvegarde et recommence une partie neuve.
func _unhandled_input(evenement: InputEvent) -> void:
	if evenement.is_action_pressed("effacer_sauvegarde"):
		Sauvegarde.nouvelle_partie(get_tree())
	elif evenement.is_action_pressed("mitis_fantome"):
		_basculer_fantome()


## F8 (outil de test) : fait venir Mitis 6 cases à droite du héros ; pendant 60 s, elle se comporte
## comme la nuit (elle rôde et écoute), même en plein jour.
func _basculer_fantome() -> void:
	var mitis := get_tree().get_first_node_in_group("mitis") as Mitis
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if mitis == null or heros == null:
		return
	mitis.global_position = heros.global_position + Vector2(6 * 16, 0)
	mitis.visible = true
	mitis.modulate.a = 1.0
	mitis.test_reste = 60.0
	mitis.etat = Mitis.Etat.CHERCHE



func _process(_delta: float) -> void:
	CacheSol.ranger()
	if Temps.sous_terre:
		_lumiere.color = TEINTE_GROTTE
		return
	var couleur := Color.WHITE.lerp(TEINTE_NUIT, Temps.facteur_nuit)
	couleur = couleur.lerp(couleur * TEINTE_CHAUDE, Temps.chaleur * 0.7)
	_lumiere.color = couleur


## En quittant la scène (ou le jeu) : on attend les dessins du sol encore en cours (voir CacheSol).
func _exit_tree() -> void:
	CacheSol.attendre_tout()
	Sons.ambiance_active = false
