extends SceneTree
var f := 0
var h; var e; var m; var o
var etape := 0
var t0 := 0
var vus := []
var etats_oiseau := []
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE"]
var noms_o := ["PERCHE", "CRIE", "PIQUE", "RETOUR"]
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func venir(pos_heros, distance):
	h.position = pos_heros
	h.velocity = Vector2.ZERO
	m.global_position = h.global_position + Vector2(distance * 16, 0)
	m.visible = true; m.modulate.a = 1.0; m.test_reste = 999.0
	m.etat = 3; m._minuteur = 8.0
	o.etat = 0; o._minuteur = 0.0; o._recharge = 0.0
	vus = []; etats_oiseau = []
	t0 = f
func noter():
	if not m.etat in vus: vus.append(m.etat)
	if not o.etat in etats_oiseau: etats_oiseau.append(o.etat)
func _process(_d) -> bool:
	f += 1
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis"); o = m._oiseau
		e.faim = 100.0; e.soif = 100.0
	var chemin := Vector2(10 * 16 + 8, 11 * 16 + 14)
	if f == 10:
		e.difficulte = "facile"; e.vie = e.vie_max
		venir(chemin, 4)
		etape = 1
	if etape == 1:
		noter()
		if f - t0 == 240:
			print("Facile, immobile à 4 cases : oiseau ", etats_oiseau.map(func(x): return noms_o[x]), "  Mitis ", vus.map(func(x): return noms[x]), "  vie = ", snapped(e.vie, 0.1), "/", snapped(e.vie_max, 0.1))
			# herbes hautes « hhh » ligne 16, colonnes 20-22
			e.vie = e.vie_max
			venir(Vector2(21 * 16 + 8, 16 * 16 + 10), 4)
			etape = 2
	if etape == 2:
		noter()
		if f - t0 == 240:
			var cache := false
			for hh in get_nodes_in_group("herbes_hautes"):
				if hh.has_method("contient") and hh.contient(h.global_position): cache = true
			print("Facile, caché dans les herbes (", cache, ") : oiseau ", etats_oiseau.map(func(x): return noms_o[x]), "  Mitis ", vus.map(func(x): return noms[x]), "  vie = ", snapped(e.vie, 0.1))
			e.difficulte = "moyen"; e.vie = e.vie_max
			venir(chemin, 6)
			etape = 3
	if etape == 3:
		noter()
		if f - t0 == 2: Input.action_press("droite")   # il marche vers elle : elle l'entend (3 cases)
		if f - t0 == 80 or o.etat == 2 or m.etat == 2: Input.action_release("droite")
		if o.etat == 2 and f % 4 == 0:
			var img = root.get_texture().get_image()
			img.save_png("user://captures/oiseau_pique.png")
		if f - t0 == 300:
			print("Moyen, Mitis approche : oiseau ", etats_oiseau.map(func(x): return noms_o[x]), "  Mitis ", vus.map(func(x): return noms[x]), "  vie max ", snapped(e.vie_max, 0.1), " → ", snapped(e.vie, 0.1))
			quit()
	return false
