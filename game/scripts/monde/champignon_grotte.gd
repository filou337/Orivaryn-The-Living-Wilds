class_name ChampignonGrotte
extends Node2D
## Une touffe de champignons de la Gueule (fiche docs/fiches/gueule.md, « Ce qu'on y trouve ») :
## - pied-pâle : comestible, blanc-sable et trapu ;
## - luisant : toxique (rend toujours malade, même grillé), fin, vert pâle ; il éclaire un tout petit peu
##   (≈ 1 case) là où il pousse.
## On les cueille à la main (Action) : 2 par touffe, repousse en 3 jours (objets.json, sources « pied_pale »
## et « luisant »). Ne bloque pas le passage. Images : generer_champignons_grotte.py.
##
## L'origine est au pied de la touffe.

const VERT_LUMIERE := Color("A7B067")

## « pied_pale » ou « luisant ».
var sorte := "pied_pale"
var _sprite: Sprite2D
var _lumiere: PointLight2D


func _init(quelle_sorte := "pied_pale") -> void:
	sorte = quelle_sorte


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/grotte/touffe_%s.png" % sorte)
	_sprite.centered = false
	_sprite.offset = Vector2(-8, -13)
	add_child(_sprite)
	if sorte == "luisant":
		_lumiere = PointLight2D.new()
		_lumiere.texture = FeuDeCamp._texture_halo()
		_lumiere.color = VERT_LUMIERE
		_lumiere.texture_scale = 1.5 * Zone.CASE * 2.0 / 64.0   # s'annule à 1,5 case : on voit bien la touffe
		_lumiere.energy = 0.5
		_lumiere.position = Vector2(0, -6)
		add_child(_lumiere)
	add_child(Recoltable.new(sorte, 12))


## Cueillie : la touffe disparaît (et le luisant n'éclaire plus) jusqu'à la repousse.
func quand_recolte() -> void:
	visible = false
	if _lumiere:
		_lumiere.enabled = false


func quand_repousse() -> void:
	visible = true
	if _lumiere:
		_lumiere.enabled = true
