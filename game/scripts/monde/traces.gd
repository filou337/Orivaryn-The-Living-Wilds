class_name Traces
extends Node2D
## Les empreintes des animaux : sabots du cerf, pattes de l'ours (fiches docs/fiches/cerf.md et ours.md).
## Un seul nœud pour toute la zone, posé au-dessus du sol et sous tout le reste (voir zone.gd).
## Chaque empreinte pâlit et disparaît en 1 jour de jeu ; au plus traces_max à la fois. Pas sauvegardées.

const COULEUR := Color("2A2019")   # brun presque encre : plus sombre que les taches du chemin
## Le dessin d'une empreinte selon le sens de la marche : « x » = un pixel.
## Les sabots du cerf (fiche docs/fiches/cerf.md) : deux demi-lunes côte à côte, sans griffes.
const SABOTS := {
	"haut": ["x.x", "x.x", "x.x"],
	"bas": ["x.x", "x.x", "x.x"],
	"droite": ["xxx", "...", "xxx"],
	"gauche": ["xxx", "...", "xxx"],
}
## Les pattes de l'ours (fiche docs/fiches/ours.md) : une large pelote et 5 orteils.
const OURS := {
	"haut": [".x.x.x.", "x.....x", ".xxxxx.", ".xxxxx.", "..xxx.."],
	"bas": ["..xxx..", ".xxxxx.", ".xxxxx.", "x.....x", ".x.x.x."],
	"gauche": [".x...", "x.xx.", "..xxx", "x.xxx", "..xxx", "x.xx.", ".x..."],
	"droite": ["...x.", ".xx.x", "xxx..", "xxx.x", "xxx..", ".xx.x", "...x."],
}

var _traces: Array[Dictionary] = []   # { "pos": coin haut-gauche (pixels entiers), "sens", "nee": Temps.total }
var _redessin := 0.0


func _ready() -> void:
	add_to_group("traces")


## Une empreinte centrée sur `point`, tournée dans le sens de `direction` ; sorte : « sabot » ou « ours ».
func ajouter(point: Vector2, direction: Vector2, sorte := "sabot") -> void:
	var sens := ("droite" if direction.x > 0 else "gauche") if absf(direction.x) >= absf(direction.y) \
		else ("bas" if direction.y > 0 else "haut")
	var motif: Array = _motifs(sorte)[sens]
	var coin := (point - Vector2(motif[0].length(), motif.size()) / 2.0).round()
	_traces.append({"pos": coin, "sens": sens, "nee": Temps.total, "sorte": sorte})
	if _traces.size() > int(Reglages.val("indices", "traces_max")):
		_traces.pop_front()   # la plus vieille s'efface
	queue_redraw()


func _process(delta: float) -> void:
	_redessin -= delta
	if _redessin > 0.0:
		return
	_redessin = 1.0   # elles pâlissent lentement : pas besoin de redessiner à chaque image
	# On garde seulement les empreintes de moins d'un jour.
	var gardees: Array[Dictionary] = []
	for trace in _traces:
		if Temps.total - float(trace.nee) < Temps.duree_jour():
			gardees.append(trace)
	_traces = gardees
	queue_redraw()


func _draw() -> void:
	var duree := Temps.duree_jour()
	for trace in _traces:
		# Nettes pendant la première moitié du jour, puis elles pâlissent jusqu'à disparaître.
		var age: float = (Temps.total - trace.nee) / duree
		var opacite: float = 0.9 * clampf((1.0 - age) / 0.5, 0.0, 1.0)
		var motif: Array = _motifs(trace.get("sorte", "sabot"))[trace.sens]
		for y in motif.size():
			for x in motif[y].length():
				if motif[y][x] == "x":
					draw_rect(Rect2(trace.pos + Vector2(x, y), Vector2.ONE), Color(COULEUR, opacite))


func _motifs(sorte: String) -> Dictionary:
	return OURS if sorte == "ours" else SABOTS
