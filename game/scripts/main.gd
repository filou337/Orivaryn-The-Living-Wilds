extends Node2D
## Scène principale du prototype : la zone de test, la lumière du jour/nuit et l'interface.

## Teinte de pleine nuit : vers le bleu nuit #2E3A55, en plus clair pour rester lisible.
const TEINTE_NUIT := Color(0.38, 0.44, 0.64)
## Teinte chaude du crépuscule et de l'aube (vers l'abricot).
const TEINTE_CHAUDE := Color(1.0, 0.78, 0.58)

var _lumiere: CanvasModulate
var _zone: Zone
var _voile: ColorRect   # écran noir de la mort (provisoire)


func _ready() -> void:
	EtatJoueur.en_jeu = true
	_zone = Zone.new()
	add_child(_zone)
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
	interface.add_child(FenetreParametres.new())
	EtatJoueur.mort.connect(_mourir)


## La mort : l'écran s'assombrit, la zone s'occupe du reste (baluchon, retour au dernier feu, malus),
## puis l'écran se rallume. Fiche : docs/fiches/mort_reapparition.md
func _mourir() -> void:
	var fondu := create_tween()
	fondu.tween_property(_voile, "color:a", 1.0, 1.2)
	fondu.tween_callback(_zone.mourir)
	fondu.tween_interval(0.6)
	fondu.tween_property(_voile, "color:a", 0.0, 1.0)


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
	var couleur := Color.WHITE.lerp(TEINTE_NUIT, Temps.facteur_nuit)
	couleur = couleur.lerp(couleur * TEINTE_CHAUDE, Temps.chaleur * 0.7)
	_lumiere.color = couleur
