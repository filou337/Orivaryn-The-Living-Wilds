class_name Morceaux
extends Node2D
## Petits morceaux qui s'envolent à l'endroit d'un coup, puis disparaissent (fiche docs/fiches/impact.md) :
## « poils » (touffes qui retombent), « poussiere » (petit nuage qui grossit et s'efface, sans tomber).
## Les feuilles des arbres et des buissons, les copeaux et les éclats de pierre ont déjà leurs propres effets.
## Usage : Morceaux.lancer(monde, point, "poils", Color("8A8378"), 3)

const GRAVITE := 140.0
var _morceaux: Array[Dictionary] = []   # { pos, vitesse, age, vie, couleur, taille }
var _sorte := ""


static func lancer(monde: Node, point: Vector2, sorte: String, couleur: Color, nombre: int) -> void:
	if monde == null or nombre <= 0:
		return
	var m := Morceaux.new()
	m._sorte = sorte
	m.position = point
	m.z_index = 20   # devant le décor
	for i in nombre:
		var piece := {"pos": Vector2(randf_range(-3, 3), randf_range(-3, 1)), "age": 0.0, "couleur": couleur,
			"vie": randf_range(0.45, 0.7), "taille": Vector2(2, 1)}
		match sorte:
			"poils":
				piece.vitesse = Vector2(randf_range(-35, 35), randf_range(-45, -20))
				piece.couleur = couleur.lerp(Color.WHITE, randf_range(0.0, 0.25))
			"poussiere":
				piece.vitesse = Vector2(randf_range(-14, 14), randf_range(-8, 0))
				piece.taille = Vector2(2, 2)
				piece.pos.y = 0.0
		m._morceaux.append(piece)
	monde.add_child(m)


func _process(delta: float) -> void:
	for p in _morceaux:
		p.age += delta
		if _sorte == "poussiere":
			p.vitesse *= 1.0 - 3.0 * delta   # le nuage freine
		else:
			p.vitesse.y += GRAVITE * delta   # les poils retombent
		p.pos += p.vitesse * delta
	_morceaux = _morceaux.filter(func(p): return p.age < p.vie)
	if _morceaux.is_empty():
		queue_free()
	queue_redraw()


func _draw() -> void:
	for p in _morceaux:
		var couleur: Color = p.couleur
		var taille: Vector2 = p.taille
		if _sorte == "poussiere":
			taille += Vector2.ONE * floorf(p.age / p.vie * 3.0)   # le nuage grossit
			couleur.a = 0.8 * (1.0 - p.age / p.vie)
		draw_rect(Rect2(p.pos.round() - (taille / 2.0).floor(), taille), couleur)
