class_name EntreeGrotte
extends Node2D
## L'entrée de la Gueule (fiche docs/fiches/passage_grotte.md). C'est la zone qui fait le passage quand le héros
## marche dans l'ouverture ; ce nœud ne fait que la montrer :
## - dehors : l'amas rocheux de 3 × 2 cases, l'ouverture sombre en bas au milieu ;
## - dedans : la lumière du jour qui entre par l'ouverture (forte le jour, à peine la nuit), sur 4 à 5 cases.
##   (Provisoire : l'ouverture vue de l'intérieur sera dessinée avec le décor de la Gueule, étape 2 de gueule.md.)
##
## L'origine est au pied de la case de l'ouverture.

const SABLE := Color("E3CD8B")
## Portée de la lumière du jour, dedans, en cases.
const PORTEE_JOUR_CASES := 5.0

var _dedans := false
var _lumiere: PointLight2D


func _init(dedans := false) -> void:
	_dedans = dedans


func _ready() -> void:
	if not _dedans:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/sprites/decors/grotte/entree_grotte.png")
		sprite.centered = false
		sprite.offset = Vector2(-24, -38)   # le milieu de l'ouverture sur la case « E », le bas sur le sol
		add_child(sprite)
		return
	_lumiere = PointLight2D.new()
	_lumiere.texture = FeuDeCamp._texture_halo()
	_lumiere.color = SABLE
	_lumiere.texture_scale = PORTEE_JOUR_CASES * Zone.CASE * 2.0 / 64.0
	_lumiere.position = Vector2(0, -Zone.CASE)   # un peu à l'intérieur
	add_child(_lumiere)


func _process(_delta: float) -> void:
	if _lumiere:
		_lumiere.energy = lerpf(0.9, 0.12, Temps.facteur_nuit)   # le jour dehors, la nuit dehors
