extends SceneTree
## Teste que la carte des animaux (Zone.est_praticable) et les collisions du décor disent la même chose :
## sur chaque case « libre » de la Lisière, les pieds du héros (10 × 5) posés au milieu, puis en bas de la case,
## ne touchent aucun décor solide.
## Et le muret choisit le bon morceau selon ses voisins ; la carte de la Gueule n'a ni pilier ni mur d'une case.
## (Le contraire n'est pas exigé : le héros peut se tenir sur la case d'un arbre, seul le tronc bloque.)
var f := 0

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func _process(_d) -> bool:
	f += 1
	if f < 10:
		return false
	var h = get_first_node_in_group("heros")
	var z = h.zone
	var forme := RectangleShape2D.new()
	forme.size = Vector2(10, 5)
	var requete := PhysicsShapeQueryParameters2D.new()
	requete.shape = forme
	var espace = z.get_world_2d().direct_space_state
	var fautes := []
	for y in z.carte.size():
		for x in z.largeur():
			var centre := Vector2(x * 16 + 8, y * 16 + 8)
			if not z.est_praticable(centre):
				continue
			var bloque := ""
			for pieds in [centre, centre + Vector2(0, 6)]:
				requete.transform = Transform2D(0.0, pieds - Vector2(0, 2.5))
				for trouve in espace.intersect_shape(requete):
					var c = trouve.collider
					var nom: String = "mur" if c.get_script() == null else c.get_script().get_global_name()
					if c is StaticBody2D and not nom in ["Cerf", "Ours"]:   # le décor ; pas les bêtes ni le héros
						bloque = nom
			if bloque != "":
				fautes.append("%d,%d (%s)" % [x, y, bloque])
	# Le muret choisit son morceau selon ses voisins (haut, bas, gauche, droite) : fiche docs/fiches/muret.md.
	var M = load("res://scripts/monde/muret.gd")
	for cas in [[false, true, false, true, "coin_g"], [false, true, true, false, "coin_d"], [true, true, false, false, "cote"],
			[true, false, false, true, "coin_bas_g"], [false, false, true, false, "bout_d"], [false, false, false, true, "bout_g"]]:
		var morceau = M.new(cas[0], cas[1], cas[2], cas[3])
		if morceau.piece != cas[4]:
			fautes.append("muret %s : %s au lieu de %s" % [cas.slice(0, 4), morceau.piece, cas[4]])
		morceau.free()
	# La carte de la Gueule (fiche docs/fiches/parois_grotte.md) : ni pilier d'une case, ni mur d'une case d'épaisseur
	# (sol dessus et dessous), ni trou d'une case dans la roche.
	var g: Array = load("res://scripts/monde/zone.gd").lire_carte("gueule")
	var roche := func(x: int, y: int) -> bool:
		return y < 0 or y >= g.size() or x < 0 or x >= g[y].length() or g[y][x] == "#"
	for y in g.size():
		for x in g[y].length():
			var autour: int = [roche.call(x - 1, y), roche.call(x + 1, y), roche.call(x, y - 1), roche.call(x, y + 1)].count(true)
			if roche.call(x, y) and (autour == 0 or not roche.call(x, y - 1) and not roche.call(x, y + 1)):
				fautes.append("Gueule %d,%d : pilier ou mur d'une case" % [x, y])
			elif g[y][x] == "." and autour >= 3:
				fautes.append("Gueule %d,%d : trou d'une case" % [x, y])
	if fautes.is_empty():
		print("OK collisions : carte et décor d'accord")
	else:
		push_error("SCRIPT ERROR: cases libres pour la carte mais bloquées : " + ", ".join(fautes))
	quit()
	return true
