class_name Etabli
extends StaticBody2D
## L'établi : un rondin fendu posé sur deux pierres (fiche docs/fiches/etabli.md). Posé par le joueur.
## Action (appui court) près de lui : le sac s'ouvre sur l'onglet « Établi ».
## Appui long (1 s) : démonté, on récupère 2 bois, 1 corde, 1 pierre (c'est le héros qui gère l'appui : voir Heros).
##
## L'origine est au pied de l'établi (le bas des pierres).

const RENDU := {"bois": 2, "corde": 1, "pierre": 1}

## Donnée par la zone (pour le retirer quand on le démonte).
var zone: Zone
## Pour la recherche du héros (icône « main ») : toujours disponible, icône à cette hauteur.
var disponible := true
var hauteur := 16.0


func _ready() -> void:
	add_to_group("interactifs")
	add_to_group("etablis")
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/etabli.png")
	sprite.centered = false
	sprite.offset = Vector2(-14, -18)
	add_child(sprite)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(22, 6)
	forme.shape = rectangle
	forme.position = Vector2(0, -3)
	add_child(forme)


func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), 13, 3), Color("2A2620", 0.3))   # ombre au sol


## Appui court : le sac s'ouvre sur l'onglet « Établi ».
func interagir() -> void:
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	if inventaire:
		inventaire.ouvrir_onglet("Établi")


## Appui long : démonté ; ce qui ne rentre pas dans le sac est perdu (message).
func demonter() -> void:
	var tout_range := true
	for id in RENDU:
		if not EtatJoueur.ajouter_objet(id, RENDU[id]):
			tout_range = false
	EtatJoueur.message.emit("Établi démonté" if tout_range else "Sac plein : une partie est perdue", Color("E3CD8B"))
	zone.retirer_pose(self)
