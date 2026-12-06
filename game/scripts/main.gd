extends Node2D
## Scène principale du prototype : la zone de test, la lumière du jour/nuit et l'interface.

## Teinte de pleine nuit : vers le bleu nuit #2E3A55, en plus clair pour rester lisible.
const TEINTE_NUIT := Color(0.38, 0.44, 0.64)
## Teinte chaude du crépuscule et de l'aube (vers l'abricot).
const TEINTE_CHAUDE := Color(1.0, 0.78, 0.58)

var _lumiere: CanvasModulate


func _ready() -> void:
	add_child(Zone.new())
	# CanvasModulate teinte tout le monde (mais pas l'interface, qui est sur un autre calque).
	_lumiere = CanvasModulate.new()
	add_child(_lumiere)
	var interface := CanvasLayer.new()
	add_child(interface)
	interface.add_child(Horloge.new())
	interface.add_child(Inventaire.new())
	interface.add_child(ControlesTactiles.new())


func _process(_delta: float) -> void:
	var couleur := Color.WHITE.lerp(TEINTE_NUIT, Temps.facteur_nuit)
	couleur = couleur.lerp(couleur * TEINTE_CHAUDE, Temps.chaleur * 0.7)
	_lumiere.color = couleur
