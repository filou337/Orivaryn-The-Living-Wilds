class_name BassinLuisant
extends Node2D
## La lueur d'un bassin qui luit dans la Gueule (fiche docs/fiches/gueule.md, « Obscurité et lumières ») :
## une faible lumière bleutée (écume) qui rend le bassin visible de loin, dépasse d'environ 2 cases autour de lui
## et ondule doucement ; quelques reflets clairs passent sur l'eau.
## Sur la carte, la lettre « % » posée au bord d'un bassin le fait luire : la zone crée ce nœud avec les cases d'eau.
##
## L'origine est le coin haut-gauche de la carte (les cases sont en coordonnées de la carte).

const ECUME := Color("8FB0A4")
const EAU_PEU_PROFONDE := Color("3F6663")
const DEBORDE_CASES := 2.0   # la lueur se voit jusqu'à 2 cases autour du bassin

var cases: Array[Vector2i] = []
var _temps := 0.0
var _lumiere: PointLight2D
var _reflets: Array[Dictionary] = []   # { "case" : Vector2i, "point" : Vector2, "phase" : float }


func _init(cases_eau: Array[Vector2i] = []) -> void:
	cases = cases_eau


func _ready() -> void:
	# La lumière au milieu du bassin, assez grande pour le couvrir et déborder de 2 cases.
	var haut_gauche := Vector2(cases[0]) * Zone.CASE
	var bas_droite := haut_gauche
	for c in cases:
		haut_gauche = haut_gauche.min(Vector2(c) * Zone.CASE)
		bas_droite = bas_droite.max(Vector2(c + Vector2i.ONE) * Zone.CASE)
	var rayon := (bas_droite - haut_gauche).length() / 2.0 + DEBORDE_CASES * Zone.CASE
	_lumiere = PointLight2D.new()
	_lumiere.texture = FeuDeCamp._texture_halo()
	_lumiere.color = ECUME
	_lumiere.texture_scale = rayon * 2.0 / 64.0
	_lumiere.position = (haut_gauche + bas_droite) / 2.0
	add_child(_lumiere)
	# Quelques reflets, toujours aux mêmes endroits.
	for i in mini(cases.size(), 8):
		var c: Vector2i = cases[(i * 7) % cases.size()]
		_reflets.append({"case": c, "point": Vector2(3 + (i * 5) % 9, 4 + (i * 3) % 8), "phase": i * 1.7})


func _process(delta: float) -> void:
	_temps += delta
	_lumiere.energy = 0.55 + 0.12 * sin(_temps * 1.3)   # la lueur ondule doucement
	queue_redraw()


func _draw() -> void:
	for reflet in _reflets:
		var force := sin(_temps * 0.9 + reflet.phase)
		if force <= 0.2:
			continue
		var p: Vector2 = Vector2(reflet.case) * Zone.CASE + reflet.point + Vector2(roundf(sin(_temps * 0.5 + reflet.phase) * 1.5), 0)
		draw_rect(Rect2(p, Vector2(3, 1)), Color(ECUME, force * 0.8))
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(1, 1)), Color(EAU_PEU_PROFONDE, force))
