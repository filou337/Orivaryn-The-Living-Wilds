class_name ArbreRefuge
extends Arbre
## L'arbre-refuge : un vieux chêne (espèce « refuge » d'Arbre) où le héros grimpe pour échapper aux loups et à l'ours.
## Fiche : docs/fiches/arbre_refuge.md — images : assets/sprites/decors/arbres/refuge_grand_*.png
##
## C'est un arbre comme les autres (vent, feuilles, transparence, frappe), avec en plus :
##   - le groupe « interactifs » : le héros voit l'icône main au pied du tronc et grimpe avec Action
##     (c'est le héros qui gère la montée, voir Heros._commencer_montee) ;
##   - le héros assis dans la fourche, dessiné ENTRE le feuillage et une touffe de devant (qui cache ses jambes).
##     Pendant qu'il est perché, le héros lui-même est caché : c'est l'arbre qui le dessine.

## Où s'assoit le héros, par rapport au pied de l'arbre (le bas de ses pieds, assis).
const SIEGE := Vector2(0, -38)

## Pour la recherche du héros (comme les objets à ramasser) : toujours disponible, icône main à cette hauteur.
var disponible := true
var hauteur := 24.0

var _assis_jour: Sprite2D
var _assis_nuit: Sprite2D
var _devant: Sprite2D


func _init() -> void:
	super("refuge", "grand")


func _ready() -> void:
	super()
	add_to_group("interactifs")
	add_to_group("refuges")
	# Ajoutés après le feuillage : dessinés par-dessus, dans cet ordre (héros assis, puis touffe de devant).
	_assis_jour = _creer_assis("jour")
	_assis_nuit = _creer_assis("nuit")
	_devant = Sprite2D.new()
	_devant.texture = load("res://assets/sprites/decors/arbres/refuge_grand_devant.png")
	_devant.centered = false
	_devant.offset = Vector2(-32, -88)   # le bas de l'image au pied de l'arbre
	add_child(_devant)
	montrer_heros(false)


func _process(delta: float) -> void:
	super(delta)
	_assis_nuit.modulate.a = Temps.facteur_nuit   # cheveux de nuit en fondu, comme le héros


## Le héros perché : visible dans la fourche (ou non).
func montrer_heros(oui: bool) -> void:
	_assis_jour.visible = oui
	_assis_nuit.visible = oui


## Rien ici : c'est le héros qui grimpe (Heros._commencer_montee), mais la recherche d'interactifs attend cette fonction.
func interagir() -> void:
	pass


func _creer_assis(variante: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/heros/%s/heros_assis_bas.png" % variante)
	sprite.centered = false
	sprite.offset = SIEGE + Vector2(-8, -15)   # comme dans l'aperçu : le siège est 15 px sous le haut de l'image
	add_child(sprite)
	return sprite
