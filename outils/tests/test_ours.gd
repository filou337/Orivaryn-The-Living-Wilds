extends SceneTree
var f := 0
var h; var e; var z; var T; var R; var m; var o
var etape := 0
var t0 := 0
var vus := []
var noms := ["VIT", "DORT", "DRESSE", "GROGNE", "FIXE", "CHARGE", "RENTRE", "FEU", "SECOUE", "MITIS", "PARTI", "COIN", "REPRISE"]
var vie0 := 0.0
var d_dresse := -1.0
var d_grogne := -1.0
var buisson
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f; vus = []; d_dresse = -1.0; d_grogne = -1.0
	for a in ["gauche", "droite", "haut", "bas", "courir"]: Input.action_release(a)
func phase(nom):
	var j = R.val("temps", "jour_s"); var c = R.val("temps", "crepuscule_s")
	T.secondes = {"jour": 100.0, "nuit": j + c + 20.0}[nom]
func remettre():
	o.position = o._coin; o.etat = 0; o._ignore = 0.0; o._activite = "repos"; o._minuteur = 100.0; o.modulate.a = 1.0; o._montrer(true)
func dist(): return snapped(o.global_position.distance_to(h.global_position) / 16.0, 0.1)
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		m = get_first_node_in_group("mitis"); o = get_first_node_in_group("ours")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		phase("jour")
		suivante(); return false
	if o == null: return false
	if etape != 8:
		m.global_position = Vector2(40, 40); m.visible = false
	for meute in get_nodes_in_group("meutes"): meute.etat = 9   # les loups ne gênent pas
	e.faim = 100.0; e.soif = 100.0
	if not o.etat in vus: vus.append(o.etat)
	# 1. Au début : arbres griffés ; il mange un buisson (vidé).
	if etape == 1:
		if dt == 2:
			var griffes = 0
			for a in get_nodes_in_group("frappables"):
				if a.get_script() and a.get_script().resource_path.ends_with("arbre.gd") and a._tronc.has_node("griffures"): griffes += 1
			print("ours : ", o != null, "  arbres griffés ", griffes)
			h.position = o._coin + Vector2(-14 * 16, -6 * 16)
			o._buisson = o._buisson_plein(); buisson = o._buisson
			print("   buisson à moins de 5 cases : ", o._buisson != null)
			if o._buisson:
				o._but = o._buisson.global_position + Vector2(16, 4); o._activite = "aller"
		if dt == 600:
			print("   buisson vidé par l'ours : ", buisson != null and not buisson.disponible, "  activité ", o._activite)
			capture("ours_jour")
			suivante(); return false
	# 2. Hors de son coin (l'ours au bord) : il marche vers lui, puis s'éloigne en marchant pendant qu'il le fixe : il se calme.
	if etape == 2:
		if dt == 2:
			remettre(); e.vie = e.vie_max; vie0 = e.vie
			o.position = o._coin + Vector2(-3 * 16, -2 * 16)
			h.position = o._coin + Vector2(-15 * 16, -3 * 16); h.velocity = Vector2.ZERO
			Input.action_press("droite")
		if o.etat == 2 and d_dresse < 0: d_dresse = dist()
		if o.etat == 3 and d_grogne < 0:
			d_grogne = dist(); Input.action_release("droite")
		if o.etat == 4 and not Input.is_action_pressed("gauche"):
			capture("ours_fixe")
			Input.action_press("gauche")
		if dt == 500:
			print("2. (moyen, hors du coin) dressé à ", d_dresse, " cases, grogne à ", d_grogne, " cases ; il s'éloigne en marchant : ", vus.map(func(x): return noms[x]), "  vie ", vie0, " → ", snapped(e.vie, 0.1))
			suivante(); return false
	# 3. Dans son coin (moyen) : il grogne 0,5 s puis charge, recharge après le coup, 2 charges au plus.
	if etape == 3:
		if dt == 2:
			remettre(); e.vie = e.vie_max; vie0 = e.vie
			h.position = o._coin + Vector2(-1.5 * 16, 0); h.velocity = Vector2.ZERO
		if o.etat == 5 and o._a_frappe and dt < 900: capture("ours_patte")
		if dt == 700:
			print("3. (moyen) dans son coin : ", vus.map(func(x): return noms[x]), "  charges ", o._coups, "  vie ", vie0, " → ", snapped(e.vie, 0.1))
			suivante(); return false
	# 3b. Difficile : il charge sans grogner ; facile : une charge puis il rentre.
	if etape == 4:
		if dt == 2:
			remettre(); e.difficulte = "difficile"; e.vie = e.vie_max
			h.position = o._coin + Vector2(-3 * 16, 0); h.velocity = Vector2.ZERO
		if dt == 5:
			print("3b. difficile, 3 images après : ", vus.map(func(x): return noms[x]))
			remettre(); e.difficulte = "facile"; e.vie = e.vie_max; vie0 = e.vie; vus = []
			h.position = o._coin + Vector2(-1.5 * 16, 0); h.velocity = Vector2.ZERO
		if dt == 600:
			print("    facile : ", vus.map(func(x): return noms[x]), "  charges ", o._coups, "  vie ", vie0, " → ", snapped(e.vie, 0.1))
			e.difficulte = "moyen"
			suivante(); return false
	# 4. Torche : il s'arrête hors de la lumière et rentre après 10 s.
	if etape == 5:
		if dt == 2:
			remettre(); e.vie = e.vie_max; vie0 = e.vie
			e.mains["gauche"] = {}; e.mains["droite"] = {}; e.donner_torche_allumee()
			h.position = o._coin + Vector2(-2.5 * 16, 0); h.velocity = Vector2.ZERO
		if dt == 200:
			print("4. torche : ", noms[o.etat], "  à ", dist(), " cases")
			capture("ours_torche")
			o._minuteur = 0.0
		if dt == 210:
			print("   puis : ", vus.map(func(x): return noms[x]), "  vie ", vie0, " → ", snapped(e.vie, 0.1))
			e.mains["gauche"] = {}; e.mains["droite"] = {}
			suivante(); return false
	# 5. Le frapper : il charge.
	if etape == 6:
		if dt == 2:
			remettre(); e.vie = e.vie_max
			h.position = o._coin + Vector2(-20 * 16, 0)
		if dt == 4:
			print("5. frappé : ", o.recevoir_frappe(), " → ", noms[o.etat])
			suivante(); return false
	# 6. Nuit : il dort ; passer en marchant à 2 cases ne le réveille pas ; courir, si.
	if etape == 7:
		if dt == 2:
			remettre(); phase("nuit"); o.etat = 1
			h.position = o._coin + Vector2(-2 * 16, -2 * 16); h.velocity = Vector2.ZERO
		if dt == 10: Input.action_press("droite")
		if dt == 40:
			Input.action_release("droite")
			print("6. nuit, il passe en marchant : ", noms[o.etat])
			h.position = o._coin + Vector2(-2 * 16, -2 * 16); h.velocity = Vector2.ZERO
		if dt == 50: Input.action_press("courir"); Input.action_press("droite")
		if dt == 70:
			Input.action_release("courir"); Input.action_release("droite")
			print("   en courant : ", vus.map(func(x): return noms[x]))
			phase("jour")
			suivante(); return false
	# 7. Perché sur l'arbre-refuge : il le secoue (test direct de l'état).
	if etape == 8:
		if dt == 2:
			remettre()
			var refuge = get_first_node_in_group("refuges")
			h._refuge = refuge
			o.global_position = refuge.global_position + Vector2(-3 * 16, 4)
			o.etat = 2
		if dt == 150:
			print("7. perché : ", noms[o.etat], "  secousse de l'arbre ", h._refuge._secousse > 0.0)
			h._refuge = null
			suivante(); return false
	# 8. Mitis à 8 cases : il se dresse vers elle, puis part et disparaît.
	if etape == 9:
		if dt == 2:
			remettre(); h.position = o._coin + Vector2(-15 * 16, -6 * 16)
			m.global_position = o._coin + Vector2(8 * 16, -2 * 16); m.visible = false
		if dt == 60:
			print("8. Mitis : ", vus.map(func(x): return noms[x]), "  regarde à droite ", not o._vers_gauche)
		if dt == 400:
			print("   puis : ", vus.map(func(x): return noms[x]), "  visible ", o.visible)
			m.global_position = Vector2(40, 40)
			o._minuteur = 0.0
		if dt == 410:
			print("   revenu : ", noms[o.etat], "  visible ", o.visible)
			suivante(); return false
	# 9. Empreintes sur le chemin.
	if etape == 10:
		if dt == 2:
			var traces = get_first_node_in_group("traces")
			var avant: int = traces._traces.size()
			o.position = Vector2(6 * 16 + 8, 13 * 16 + 8)
			for i in 30: o._aller(o.position + Vector2(0, 40), 300.0, 0.02)
			print("9. empreintes : ", traces._traces.size() - avant, "  sorte ", traces._traces.back().get("sorte") if traces._traces.size() > avant else "-")
			remettre()
		if dt == 5: quit()
	return false
