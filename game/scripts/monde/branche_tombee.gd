class_name BrancheTombee
extends Node2D
## Une branche tombée d'un arbre frappé (fiche docs/fiches/recolte_progressive.md).
## Elle tombe du feuillage jusqu'au sol, puis se ramasse comme les autres objets (Recoltable, source « branche »).
## Une fois ramassée, elle disparaît pour de bon : c'est l'arbre qui en refait (Arbre._branches).
## Elle n'est pas sauvegardée : au rechargement, une branche laissée au sol a disparu.

const HAUTEUR_CHUTE := 18.0   # pixels : elle part du bas du feuillage
const DUREE_CHUTE := 0.35

var _sprite: Sprite2D


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/sol/branche.png")
	_sprite.centered = false
	_sprite.offset = Vector2(-6, -8)   # le bas de l'image sur l'origine
	add_child(_sprite)
	add_child(Recoltable.new("branche", 6))
	# La chute : de HAUTEUR_CHUTE pixels plus haut jusqu'au sol, en accélérant.
	_sprite.position.y = -HAUTEUR_CHUTE
	create_tween().tween_property(_sprite, "position:y", 0.0, DUREE_CHUTE) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Ramassée : elle disparaît (le Recoltable appelle cette fonction).
func quand_recolte() -> void:
	queue_free()


func quand_repousse() -> void:
	pass   # jamais : elle a disparu
