class_name Baluchon
extends Node2D
## Le baluchon laissé sur le lieu de la mort, avec les objets perdus. Action : on reprend tout ce qui
## rentre dans le sac (le reste y demeure). Un seul baluchon à la fois : la zone efface l'ancien.
## Fiche : docs/fiches/mort_reapparition.md

## Les objets dedans : [{ "id": "bois", "quantite": 3 }, ...]
var contenu: Array = []
## Pour le héros : on peut interagir avec ; hauteur de l'icône « main ».
var disponible := true
var hauteur := 10.0


func _init(objets: Array = []) -> void:
	contenu = objets


func _ready() -> void:
	add_to_group("interactifs")
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/baluchon.png")
	sprite.centered = false
	sprite.offset = Vector2(-6, -11)
	add_child(sprite)


func interagir() -> void:
	for objet in contenu:
		if EtatJoueur.est_unique(objet):   # une torche, une gourde : elle reprend sa place entière, avec son état
			if EtatJoueur.ajouter_place(objet.duplicate()):
				objet.quantite = 0
			continue
		var nombre := mini(int(objet.quantite), EtatJoueur.place_libre(objet.id))
		if nombre > 0:
			EtatJoueur.ajouter_objet(objet.id, nombre)
			objet.quantite = int(objet.quantite) - nombre
	contenu = contenu.filter(func(o): return int(o.quantite) > 0)
	if contenu.is_empty():
		EtatJoueur.message.emit("Baluchon repris", Color("E3CD8B"))
		queue_free()
	else:
		EtatJoueur.message.emit("Sac plein", Color("F0BE86"))


func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), 6, 1.5), Color("2A2620", 0.3))
