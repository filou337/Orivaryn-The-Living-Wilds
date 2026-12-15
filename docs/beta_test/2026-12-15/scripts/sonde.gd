extends SceneTree
## Beta-test : collisions du héros comparées à la carte (2 zones) ; animaux suivis de jour puis de nuit.
var f := 0
var suivi := {}   # animal -> {nom, pos, dist, interdit, immobile, immobile_max, sorti, etats}
var phase := ""
var seconde := 0
var vie_min := 100.0
var morts := 0
var f_gueule := -1
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func T(): return root.get_node("Temps")
func R(): return root.get_node("Reglages")
func E(): return root.get_node("EtatJoueur")

func sonder(z) -> void:
	var h = get_first_node_in_group("heros")
	var bloques := []; var traverses := []
	var dirs := [Vector2(16,0), Vector2(-16,0), Vector2(0,16), Vector2(0,-16)]
	for y in range(1, z.carte.size() - 1):
		for x in range(1, z.largeur() - 1):
			var p := Vector2(x * 16 + 8, y * 16 + 8)
			if not z.est_praticable(p): continue
			var t := Transform2D(0, p)
			if h.test_move(t, Vector2(0, 0.1)) and h.test_move(t, Vector2(0, -0.1)) and h.test_move(t, Vector2(0.1, 0)):
				bloques.append("%d,%d coincé sur place '%s'" % [x, y, z.carte[y][x]]); continue
			for d in dirs:
				var q: Vector2 = p + d
				var libre: bool = z.est_praticable(q)
				var heurte: bool = h.test_move(t, d)
				if libre and heurte:
					bloques.append("%d,%d -> %d,%d ('%s'->'%s')" % [x, y, int(q.x)/16, int(q.y)/16, z.carte[y][x], z.lettre(q)])
				elif not libre and not heurte:
					traverses.append("%d,%d -> %d,%d ('%s'->'%s')" % [x, y, int(q.x)/16, int(q.y)/16, z.carte[y][x], z.lettre(q)])
	print("== ", z.nom, " : héros bloqué alors que la carte dit libre (", bloques.size(), ")")
	for b in bloques: print("   ", b)
	print("== ", z.nom, " : héros passe alors que la carte dit interdit (", traverses.size(), ")")
	var lettres := {}
	for b in traverses:
		var k: String = b.split("->'")[1]
		lettres[k] = lettres.get(k, 0) + 1
	print("   par lettre visée : ", lettres)

func animaux() -> Array:
	var l := []
	for a in get_nodes_in_group("frappables"):
		if a.get_script() and "/faune/" in a.get_script().resource_path and a is Node2D: l.append(a)
	return l

func debut_suivi(nom):
	phase = nom; seconde = 0; suivi.clear()
	for a in animaux():
		suivi[a] = {"nom": a.get_script().resource_path.get_file().get_basename(), "pos": a.global_position, "dist": 0.0,
			"interdit": 0, "immobile": 0, "immobile_max": 0, "sorti": 0, "etats": {}}

func echantillon():
	var z = current_scene._zone
	var taille: Vector2 = z.taille()
	for a in suivi.keys():
		if not is_instance_valid(a): continue
		var s = suivi[a]
		var d: float = a.global_position.distance_to(s.pos)
		s.dist += d; s.pos = a.global_position
		if a.visible and not z.est_praticable(a.global_position): s.interdit += 1
		if d < 0.5: s.immobile += 1; s.immobile_max = maxi(s.immobile_max, s.immobile)
		else: s.immobile = 0
		var p: Vector2 = a.global_position
		if p.x < 0 or p.y < 0 or p.x > taille.x or p.y > taille.y: s.sorti += 1
		var e = a.get("etat")
		var nom_e := str(e)
		var grp = a.get("meute") if a.get("meute") else (a.get("harde") if a.get("harde") else a.get("troupeau"))
		if grp and grp.get("NOMS") != null and grp.get("etat") != null: nom_e = "groupe:" + str(grp.NOMS[grp.etat])
		elif a.get("NOMS") != null and e != null: nom_e = str(a.NOMS[e])
		s.etats[nom_e] = s.etats.get(nom_e, 0) + 1

func bilan():
	print("== animaux, ", phase, " (", seconde, " s) : nom, distance parcourue (cases), s sur case interdite, plus longue immobilité (s), s hors carte, états")
	var vus := suivi.keys()
	vus.sort_custom(func(a, b): return suivi[a].nom < suivi[b].nom)
	for a in vus:
		var s = suivi[a]
		print("   %-8s %6.1f  interdit %3d  immobile %3d  sorti %d  %s" % [s.nom, s.dist / 16.0, s.interdit, s.immobile_max, s.sorti, s.etats])
	print("   héros : vie min ", vie_min, "  morts ", morts, "  faim ", snapped(E().faim, 0.1), "  soif ", snapped(E().soif, 0.1), "  instinct max ? voir ci-dessus")

func _process(_d) -> bool:
	f += 1
	if f == 20:
		E().mort.connect(func(): morts += 1)
		sonder(current_scene._zone)
		debut_suivi("lisière de jour")
	if f > 20 and phase != "":
		vie_min = minf(vie_min, E().vie)
		if f % 60 == 0:
			seconde += 1; echantillon()
			if seconde % 30 == 0: print("   t=", seconde, " ", phase, " phase=", T().phase, " vie=", snapped(E().vie, 0.1), " instinct=", snapped(E().instinct, 1))
		if phase == "lisière de jour" and seconde == 150:
			bilan()
			var j: float = R().val("temps", "jour_s"); var c: float = R().val("temps", "crepuscule_s")
			T().secondes = j + c + 1.0
			debut_suivi("lisière de nuit")
		elif phase == "lisière de nuit" and seconde == 150:
			bilan()
			current_scene._changer_zone("gueule", null)
			phase = ""; f_gueule = f + 40
	if f == f_gueule:
		sonder(current_scene._zone)
		debut_suivi("gueule")
	if phase == "gueule" and seconde == 60:
		bilan(); quit(); return true
	return false
