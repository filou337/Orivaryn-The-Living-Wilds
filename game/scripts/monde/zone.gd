class_name Zone
extends Node2D
## Construit une zone à partir d'une carte texte (game/data/zone_test.txt) :
## sol composé par Sol (herbe, sous-bois, chemins, eau), arbres, rochers, animaux et héros placés.
##
## Tout ce qui doit passer devant / derrière (héros, arbres, animaux) est rangé dans `_monde`,
## dont les enfants sont triés par leur position Y (y_sort_enabled).

const CASE := 16
const CHEMIN := "res://data/zone_test.txt"

## Les lignes de la carte, une lettre par case.
var carte: Array[String] = []
## Endroits où des oiseaux peuvent se poser (en pixels).
var points_oiseaux: Array[Vector2] = []

var _monde: Node2D
var _heros: Heros
var _depart := Vector2.ZERO


func _ready() -> void:
	_lire_carte()
	var sol := Sol.new()
	sol.construire(carte)
	add_child(sol)
	var riviere := Riviere.new()
	riviere.zone = self
	add_child(riviere)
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
			if bord or carte[y][x] in ["~", "n", "o"]:  # l'eau bloque ; le gué "g" se traverse
				_ajouter_mur(murs, Rect2(x * CASE, y * CASE, CASE, CASE))
			if not bord and carte[y][x] in ["T", "t", "B", "b", "P", "p", "S", "s"] and (x * 7 + y * 13) % 3 == 0:
				# Brindilles au pied d'un arbre sur trois environ (toujours les mêmes arbres).
				_placer(Brindilles.new(), pied + Vector2(9 if (x + y) % 2 == 0 else -9, 3))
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
				",":
					_placer(Brindilles.new(), pied)
				"u":
					_placer(Buisson.new(), pied)
				"h":
					_placer(HerbesHautes.new(), Vector2(x * CASE + 8, y * CASE + CASE))
				"=":
					_placer(Buche.new(false), pied + Vector2(8, 2))  # 2 cases : la lettre est la case de gauche
				"&":
					_placer(Buche.new(true), pied + Vector2(8, 2))
				"r":
					_placer(Roseaux.new(), Vector2(x * CASE + 8, y * CASE + CASE))
				"o":
					_placer(Rocher.new("eau"), pied + Vector2(0, 2))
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
	_heros = heros
	_depart = depart
	heros.position = depart
	heros.zone = self
	_monde.add_child(heros)
	heros.limiter_camera(taille())


## Remet le héros au point de départ (réapparition provisoire, en attendant le feu de camp).
func ramener_heros_au_depart() -> void:
	_heros.position = _depart
	_heros.velocity = Vector2.ZERO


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


## Un animal peut-il aller là ? (ni eau, ni gué, ni arbre, ni rocher, ni bûche, ni bord)
func est_praticable(position_px: Vector2) -> bool:
	if lettre(position_px - Vector2(CASE, 0)) in ["=", "&"]:
		return false  # moitié droite d'une bûche
	return not lettre(position_px) in ["#", "~", "T", "t", "B", "b", "P", "p", "S", "s", "R", "G", "X", "=", "&", "g", "n", "o", "u"]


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
