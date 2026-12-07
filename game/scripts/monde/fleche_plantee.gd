class_name FlechePlantee
extends Node2D
## Une flèche plantée au sol, au pied d'un arbre ou d'un rocher, ou tombée d'une bête (fiche docs/fiches/arc.md).
## Action à côté pour la ramasser (tout de suite, comme une récolte sans attente). Elle disparaît au bout d'1 jour.

const IMAGE := preload("res://assets/sprites/objets/fleche_plantee.png")

var fin_a := 0.0          # Temps.total où elle disparaît


static func nouvelle(point: Vector2, quand_fin: float) -> FlechePlantee:
	var fleche := FlechePlantee.new()
	fleche.position = point
	fleche.fin_a = quand_fin
	return fleche


func _ready() -> void:
	add_to_group("fleches")
	var sprite := Sprite2D.new()
	sprite.texture = IMAGE
	sprite.offset = Vector2(0, -IMAGE.get_height() / 2.0 + 1.0)   # la pointe dans le sol, à l'origine
	add_child(sprite)
	add_child(_Ramasse.new())


func _process(_delta: float) -> void:
	if Temps.total >= fin_a:
		queue_free()


## Pour la sauvegarde.
func etat() -> Dictionary:
	return {"x": position.x, "y": position.y, "fin_a": fin_a}


static func depuis(donnees: Dictionary) -> FlechePlantee:
	return nouvelle(Vector2(float(donnees.get("x", 0.0)), float(donnees.get("y", 0.0))), float(donnees.get("fin_a", 0.0)))


## Ce que le héros ramasse : une flèche, sans attendre.
class _Ramasse extends Recoltable:
	func _init() -> void:
		super("", 6.0)

	func gain() -> Dictionary:
		return {"donne": "fleche", "quantite": 1, "duree_s": 0.0}

	func recolter() -> bool:
		if not EtatJoueur.ajouter_objet("fleche"):
			return false
		disponible = false
		get_parent().queue_free()
		return true
