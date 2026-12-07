extends SceneTree
## Teste les indices de Mitis : oiseaux, buisson qui tremble, empreintes, clignement des yeux.
var f := 0
var h; var e; var m; var tr
var etape := 0
var t0 := 0
var groupe
var buisson
var secousse_max := 0.0
var feuilles_max := 0
var clin_vu := false
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE", "RECULE"]

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis")
		tr = get_first_node_in_group("traces")
		e.faim = 100.0; e.soif = 100.0; e.instinct = 0.0
		root.get_node("Temps").secondes = 100.0   # le jour
		h.position = Vector2(4 * 16, 19 * 16)     # le héros dans un coin, immobile
		suivante()
		return false
	# 1. Attendre un groupe d'oiseaux posé, puis poser Mitis (tapie) à 4 cases de lui.
	if etape == 1:
		for g in get_nodes_in_group("oiseaux_poses"):
			groupe = g
		if groupe:
			m.global_position = groupe.position + Vector2(4 * 16, 0)
			m.visible = true; m.modulate.a = 1.0; m.etat = 0
			print("1. oiseaux posés trouvés après ", dt, " images")
			suivante()
		elif dt > 3000:
			print("1. aucun groupe posé"); suivante()
		return false
	if etape == 2 and dt == 10:
		print("   Mitis à 4 cases : état du groupe = ", ["ABSENTS", "POSES", "ENVOL"][groupe.etat] if groupe else "-", " (ENVOL attendu)")
		# 2. La nuit, Mitis rôde contre un buisson.
		root.get_node("Temps").secondes = 950.0
		for b in get_nodes_in_group("frissonnants"):
			if b.get_script().resource_path.ends_with("buisson.gd"): buisson = b; break
		suivante()
	if etape == 3:
		if dt == 5:
			m.global_position = buisson.global_position + Vector2(10, 4)
			m.etat = 3; m._minuteur = 8.0
		if buisson:
			secousse_max = maxf(secousse_max, buisson._secousse)
			feuilles_max = max(feuilles_max, buisson._feuilles._feuilles.size())
		if dt == 40:
			print("2. la nuit, Mitis à côté d'un buisson : secousse ", snapped(secousse_max, 0.01), "  feuilles ", feuilles_max, " (> 0 attendu)")
			# 3. Elle marche le long du chemin (ligne 11), de la colonne 6 à la colonne 26.
			m.global_position = Vector2(6 * 16 + 8, 11 * 16 + 8)
			m._renonce_reste = 0.0; m._poursuite_reste = 0.0
			m._poursuivre(Vector2(26 * 16 + 8, 11 * 16 + 8))
			suivante()
	if etape == 4 and dt == 60 * 12:
		print("3. empreintes sur le chemin : ", tr._traces.size(), "  (≈ 10 attendues ; Mitis ", noms[m.etat], ")")
		root.get_node("Temps").total += root.get_node("Temps").duree_jour() * 0.5
		suivante()
	if etape == 5 and dt == 90:
		root.get_node("Temps").secondes = 100.0
		root.get_node("Temps").total = root.get_node("Temps").total
		root.get_texture().get_image().save_png("user://captures/traces_jeu.png")
		print("   une demi-journée plus tard : ", tr._traces.size(), " encore là")
		root.get_node("Temps").total += root.get_node("Temps").duree_jour() * 0.6
		suivante()
	if etape == 6 and dt == 150:
		print("   plus d'un jour : ", tr._traces.size(), " (0 attendu)  total ", root.get_node("Temps").total, " jour ", root.get_node("Temps").duree_jour(), " née ", tr._traces[0].nee if tr._traces.size() else -1, " redessin ", tr._redessin, " groupe ", get_nodes_in_group("traces").size())
		# 4. Tapie à 5 cases du héros : ses yeux clignent.
		root.get_node("Temps").secondes = 950.0
		m.global_position = h.global_position + Vector2(5 * 16, 0)
		m.etat = 3; m._minuteur = 99.0; m._renonce_reste = 99.0
		suivante()
	if etape == 7:
		if not m._yeux.visible: clin_vu = true
		if dt == 60 * 7:
			print("4. tapie à 5 cases, 7 s : clignement vu = ", clin_vu)
			quit()
	return false
