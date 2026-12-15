extends SceneTree
## Beta-test : aux endroits où le joueur au hasard est resté coincé, le héros peut-il bouger ?
var f := 0
const POINTS := {"lisiere": [Vector2(303.9, 207.7), Vector2(490.7, 239.7), Vector2(458.9, 57.9), Vector2(442.9, 73.9),
	Vector2(474.9, 97.6), Vector2(445.9, 142.2), Vector2(124.9, 203.3), Vector2(245.8, 229.1), Vector2(283.5, 229.1),
	Vector2(242.1, 255.7), Vector2(221.9, 257.0), Vector2(166.5, 335.9), Vector2(400.0, 305.0), Vector2(389.3, 312.9), Vector2(475.2, 149.1)],
	"gueule": [Vector2(253.0, 240.0), Vector2(89.7, 293.0), Vector2(341.1, 287.4), Vector2(437.1, 444.4), Vector2(277.3, 255.7)]}
func _initialize(): change_scene_to_file("res://scenes/main.tscn")
func sonder(nom):
	var h = get_first_node_in_group("heros"); var z = current_scene._zone
	for p in POINTS[nom]:
		var t := Transform2D(0, p); var libres := []
		var dirs := {"droite": Vector2(4, 0), "gauche": Vector2(-4, 0), "bas": Vector2(0, 4), "haut": Vector2(0, -4)}
		for nom_d in dirs:
			if not h.test_move(t, dirs[nom_d]): libres.append(nom_d)
		var c: Vector2i = z.case_de(p)
		print(nom, " ", p, " case ", c, " '", z.lettre(p), "' voisins ", z.carte[c.y - 1].substr(c.x - 1, 3), "/", z.carte[c.y].substr(c.x - 1, 3), "/", z.carte[c.y + 1].substr(c.x - 1, 3), "  directions libres : ", libres)
func _process(_d) -> bool:
	f += 1
	if f == 20: sonder("lisiere"); current_scene._changer_zone("gueule", null)
	if f == 60: sonder("gueule"); quit(); return true
	return false
