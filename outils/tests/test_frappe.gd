extends SceneTree
## Teste la frappe : Mitis pendant son signal, l'oiseau en piqué, un lapin, un buisson, manger la viande.
var f := 0
var h; var e; var m; var o
var etape := 0
var t0 := 0
var appui := -1
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE"]
var noms_o := ["PERCHE", "CRIE", "PIQUE", "RETOUR"]
var vus := []
var vus_o := []
var vie_avant := 0.0
var lapin
var buisson
var secousse_max := 0.0

func est(n, fichier):
	return n.get_script() != null and n.get_script().resource_path.ends_with(fichier)
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func frapper():
	Input.action_press("frapper"); appui = f

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	if appui >= 0 and f - appui == 2:
		Input.action_release("frapper"); appui = -1
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis"); o = m._oiseau
		e.faim = 100.0; e.soif = 100.0
		e.difficulte = "facile"
	var chemin := Vector2(10 * 16 + 8, 11 * 16 + 14)
	# 1. Mitis : il court vers elle ; au signal, il fait un pas et frappe.
	if f == 10:
		h.position = chemin; h.regard = "cote"; e.vie = e.vie_max; vie_avant = e.vie
		m.global_position = h.global_position + Vector2(5 * 16, 0)
		m.visible = true; m.modulate.a = 1.0; m.test_reste = 999.0; m.etat = 3; m._minuteur = 8.0
		o.etat = 0
		suivante()
	if etape == 1:
		if not m.etat in vus: vus.append(m.etat)
		if f - t0 == 2: Input.action_press("courir"); Input.action_press("droite")
		if m.etat == 4 and appui < 0 and h._frappe_reste <= 0.0 and h._frappe_recharge <= 0.0:
			Input.action_release("courir"); Input.action_release("droite")
			h.position = m.global_position - Vector2(30, 0)
			frapper()
		if h._frappe_faite and h._frappe_reste > 0.09:
			capture("frappe_mitis")
		if m.etat == 7 or f - t0 > 400:
			Input.action_release("courir"); Input.action_release("droite")
			print("1. Mitis : états ", vus.map(func(x): return noms[x]), "  vie ", snapped(vie_avant, 0.1), " → ", snapped(e.vie, 0.1), "  (TOUCHEE puis FUITE et vie intacte = réussi)")
			suivante()
	# 2. L'oiseau (moyen) : quand il pique et arrive sur lui, il frappe.
	if etape == 2 and f - t0 == 60:
		e.difficulte = "moyen"; e.vie = e.vie_max; vie_avant = e.vie
		h.position = chemin
		m.global_position = h.global_position + Vector2(6 * 16, 0)
		m.visible = true; m.modulate.a = 1.0; m.test_reste = 999.0; m.etat = 3; m._minuteur = 8.0
		o.etat = 0; o._recharge = 0.0
		vus = []; vus_o = []
		suivante()
	if etape == 3:
		if not m.etat in vus: vus.append(m.etat)
		if not o.etat in vus_o: vus_o.append(o.etat)
		if f - t0 == 2: Input.action_press("droite")
		if f - t0 == 80 or o.etat == 2 or m.etat == 2: Input.action_release("droite")
		if o.etat == 2 and appui < 0 and h._frappe_recharge <= 0.0 and o.global_position.distance_to(h.global_position) < 26:
			frapper()
		if o.etat == 3 and not 99 in vus_o:
			vus_o.append(99)
			print("2. oiseau : états ", vus_o.filter(func(x): return x < 4).map(func(x): return noms_o[x]), "  vie ", snapped(vie_avant, 0.1), " → ", snapped(e.vie, 0.1), "  recharge ", snapped(o._recharge, 0.1), " s (vie intacte = réussi)")
			m.etat = 8; m.visible = false   # on la renvoie, pour la suite
			suivante()
		elif f - t0 > 400:
			print("2. oiseau : pas de piqué vu ; états ", vus_o, vus)
			m.etat = 8; m.visible = false
			suivante()
	# 3. Lapin : il apparaît juste devant lui, il frappe.
	if etape == 4 and f - t0 == 59: e.instinct = 0.0
	if etape == 4 and f - t0 == 60:
		for l in get_nodes_in_group("frappables"):
			if est(l, "lapin.gd") and l.visible: lapin = l
		if lapin == null:
			print("3. pas de lapin visible"); suivante(); suivante()
		else:
			h.position = lapin.global_position - Vector2(18, 0)
			h._sprite_jour.flip_h = false; h._sprite_nuit.flip_h = false; h.regard = "cote"
			frapper()
			suivante()
	if etape == 5 and f - t0 < 8:
		print("   f+", f - t0, " reste ", snapped(h._frappe_reste, 0.01), " recharge ", snapped(h._frappe_recharge, 0.01), " anim ", h._sprite_jour.animation, " pressé ", Input.is_action_pressed("frapper"), " pos ", h.global_position, " lapin ", lapin.global_position, " état ", lapin.etat, " dash ", h._dash_reste, " roul ", h._roulade_reste, h._releve_reste)
	if etape == 5 and f - t0 == 30:
		print("3. lapin : visible = ", lapin.visible, "  viande crue dans le sac = ", e.sac.filter(func(p): return p.get("id") == "viande_crue"))
		suivante()
	# 4. Buisson : il frappe juste devant.
	if etape == 6 and f - t0 == 59: e.instinct = 0.0
	if etape == 6 and f - t0 == 60:
		for b in get_nodes_in_group("frappables"):
			if est(b, "buisson.gd"): buisson = b; break
		h.position = buisson.global_position + Vector2(0, 14)
		h.regard = "haut"
		frapper()
		suivante()
	if etape == 7:
		secousse_max = maxf(secousse_max, buisson._secousse)
		if f - t0 == 30:
			print("4. buisson : secousse max = ", snapped(secousse_max, 0.01), " (> 0 = réussi)")
			# 5. Manger la viande crue
			e.faim = 50.0
			var ok = e.manger("viande_crue")
			print("5. manger la viande crue : ", ok, "  faim 50 → ", e.faim)
			quit()
	return false
