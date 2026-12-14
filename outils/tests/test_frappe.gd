extends SceneTree
## Teste la frappe : un lapin, un buisson, manger la viande.
var f := 0
var h; var e
var etape := 0
var t0 := 0
var appui := -1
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
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur")
		e.faim = 100.0; e.soif = 100.0
		e.difficulte = "facile"
	var chemin := Vector2(10 * 16 + 8, 11 * 16 + 14)
	# (Mitis et son oiseau, retirés le 2026-12-14 : on passe directement au lapin, étape 4.)
	if f == 10:
		h.position = chemin; h.regard = "cote"; e.vie = e.vie_max
		etape = 4; t0 = f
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
