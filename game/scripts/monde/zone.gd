class_name Zone
extends Node2D
## Construit une zone à partir d'une carte texte (game/data/zone_test.txt) :
## sol et eau dessinés, arbres, rochers, animaux et héros placés.
##
## Tout ce qui doit passer devant / derrière (héros, arbres, animaux) est rangé dans `_monde`,
## dont les enfants sont triés par leur position Y (y_sort_enabled).

const CASE := 16
const CHEMIN := "res://data/zone_test.txt"

const HERBE := Color("5D7052")   # sauge
const EAU := Color("2E3A55")     # bleu nuit
const BERGE := Color("6E4A38")   # brun kraft
const TOUFFE := Color("4A5A41")  # sauge assombrie (forme provisoire)
const FLEUR := Color("E3CD8B")   # sable
const REFLET := Color("F9F6EF")  # papier

## Les lignes de la carte, une lettre par case.
var carte: Array[String] = []
## Endroits où des oiseaux peuvent se poser (en pixels).
var points_oiseaux: Array[Vector2] = []

var _monde: Node2D


func _ready() -> void:
	_lire_carte()
	_monde = Node2D.new()
	_monde.y_sort_enabled = true
	add_child(_monde)
	var murs := StaticBody2D.new()
	add_child(murs)

	var depart := Vector2(taille() / 2)
	for y in carte.size():
		for x in carte[y].length():
			var pied := Vector2(x * CASE + 8, y * CASE + 14)  # là où « posent les pieds » d'un objet
			if y == 0:
				pied.y += CASE  # arbres du bord haut : un peu plus bas, sinon leur feuillage sort de la carte
			var bord := x == 0 or y == 0 or x == largeur() - 1 or y == carte.size() - 1
			if bord or carte[y][x] == "~":
				_ajouter_mur(murs, Rect2(x * CASE, y * CASE, CASE, CASE))
			match carte[y][x]:
				"T":
					_placer(Arbre.new("chene", "grand"), pied)
				"t":
					_placer(Arbre.new("chene", "petit"), pied)
				"B":
					_placer(Arbre.new("bouleau", "grand"), pied)
				"b":
					_placer(Arbre.new("bouleau", "petit"), pied)
				"P":
					_placer(Arbre.new("pin", "grand"), pied)
				"p":
					_placer(Arbre.new("pin", "petit"), pied)
				"S":
					_placer(Arbre.new("saule", "grand"), pied)
				"s":
					_placer(Arbre.new("saule", "petit"), pied)
				"R":
					_placer(Rocher.new("moyen"), pied)
				"G":
					_placer(Rocher.new("gros"), pied + Vector2(8, 0))  # 2 × 2 cases : la lettre est la case en bas à gauche
				"X":
					_placer(Rocher.new("silex"), pied)
				"c":
					_placer(Rocher.new("caillou"), pied)
				"L":
					var lapin := Lapin.new()
					lapin.zone = self
					_placer(lapin, pied)
				"O":
					points_oiseaux.append(pied)
				"@":
					depart = pied
	for i in 2:  # deux groupes d'oiseaux au plus en même temps
		var groupe := GroupeOiseaux.new()
		groupe.zone = self
		_monde.add_child(groupe)

	var heros := Heros.new()
	heros.position = depart
	_monde.add_child(heros)
	heros.limiter_camera(taille())


func largeur() -> int:
	return carte[0].length() if carte.size() > 0 else 0


func taille() -> Vector2:
	return Vector2(largeur() * CASE, carte.size() * CASE)


## La lettre de la carte à cet endroit (en pixels). "#" hors de la carte.
func lettre(position_px: Vector2) -> String:
	var x := floori(position_px.x / CASE)
	var y := floori(position_px.y / CASE)
	if y < 1 or y >= carte.size() - 1 or x < 1 or x >= largeur() - 1:
		return "#"
	return carte[y][x]


## Un animal peut-il aller là ? (ni eau, ni arbre, ni rocher, ni bord)
func est_praticable(position_px: Vector2) -> bool:
	return not lettre(position_px) in ["#", "~", "T", "t", "B", "b", "P", "p", "S", "s", "R", "G", "X"]


func _lire_carte() -> void:
	var texte := FileAccess.get_file_as_string(CHEMIN)
	for ligne in texte.split("\n"):
		if ligne.strip_edges() != "" and not ligne.begins_with("#"):
			carte.append(ligne.strip_edges())


func _placer(objet: Node2D, pied: Vector2) -> void:
	objet.position = pied
	_monde.add_child(objet)


func _ajouter_mur(murs: StaticBody2D, rect: Rect2) -> void:
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	forme.shape = rectangle
	forme.position = rect.get_center()
	murs.add_child(forme)


## Dessine le sol : herbe, touffes, fleurs, eau et berges (formes provisoires).
func _draw() -> void:
	for y in carte.size():
		for x in carte[y].length():
			var coin := Vector2(x * CASE, y * CASE)
			var hasard := absi(x * 92821 + y * 68917) % 97  # « hasard » fixe pour chaque case
			if carte[y][x] == "~":
				draw_rect(Rect2(coin, Vector2(CASE, CASE)), EAU)
				if hasard % 5 == 0:
					draw_rect(Rect2(coin + Vector2(3 + hasard % 8, 4 + hasard % 9), Vector2(4, 1)), Color(REFLET, 0.35))
				if x > 0 and carte[y][x - 1] != "~":
					draw_rect(Rect2(coin, Vector2(1, CASE)), BERGE)
				if x < largeur() - 1 and carte[y][x + 1] != "~":
					draw_rect(Rect2(coin + Vector2(CASE - 1, 0), Vector2(1, CASE)), BERGE)
			else:
				draw_rect(Rect2(coin, Vector2(CASE, CASE)), HERBE)
				if hasard % 3 == 0:
					draw_rect(Rect2(coin + Vector2(hasard % 13, hasard % 11), Vector2(1, 2)), TOUFFE)
					draw_rect(Rect2(coin + Vector2(hasard % 13 + 2, hasard % 11 + 1), Vector2(1, 1)), TOUFFE)
				if hasard % 23 == 0:
					draw_rect(Rect2(coin + Vector2(hasard % 12 + 2, hasard % 10 + 3), Vector2(1, 1)), FLEUR)
