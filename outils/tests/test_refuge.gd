extends SceneTree
## Teste l'arbre-refuge : monter, perché (Mitis tourne au pied sans attaquer), grimper pendant le signal,
## l'oiseau qui pique en haut (moyen), redescendre.
var f := 0
var h; var e; var m; var o
var etape := 0
var t0 := 0
var arbre
var vus := []
var vie_avant := 0.0
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE", "RECULE"]

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func appui(action, a, b, dt):
	if dt == a: Input.action_press(action)
	if dt == b: Input.action_release(action)

func suivante():
	etape += 1; t0 = f

func au_pied():
	h.position = arbre.position + Vector2(0, 12); h.velocity = Vector2.ZERO; h.regard = "haut"

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis"); o = m._oiseau
		e.faim = 100.0; e.soif = 100.0; e.difficulte = "facile"; e.instinct = 0.0
		for a in get_nodes_in_group("refuges"):
			if arbre == null or a.position.distance_to(h.position) < arbre.position.distance_to(h.position): arbre = a
		print("arbres-refuges : ", get_nodes_in_group("refuges").size())
		suivante()
		return false
	# 1. Monter.
	if etape == 1:
		if dt == 2: au_pied()
		if dt == 6: print("   cible au pied = ", h._cible == arbre)
		appui("action", 8, 10, dt)
		if dt == 30: print("   à 0,35 s : étape ", h._refuge_etape, "  sprite à ", snapped(h._sprite_jour.position.y, 1), " px")
		if dt == 90:
			print("1. monté : étape ", h._refuge_etape, "  héros caché = ", not h._sprite_jour.visible, "  arbre le montre = ", arbre._assis_jour.visible, "  zoom ", snapped(h._camera.zoom.x, 0.01))
			capture("refuge_jour")
			root.get_node("Temps").secondes = 950.0
		if dt == 130:
			capture("refuge_nuit")
			suivante()
	# 2. Perché, la nuit : Mitis arrive (6 cases), tourne au pied, n'attaque pas.
	if etape == 2:
		if dt == 1:
			vie_avant = e.vie
			m.global_position = h.global_position + Vector2(6 * 16, 0)
			m.visible = true; m.modulate.a = 1.0; m.etat = 1; m._renonce_reste = 0.0; m._poursuite_reste = 0.0
			m._poursuivre(h.global_position)
			vus = []
		if not m.etat in vus: vus.append(m.etat)
		if dt == 300: capture("refuge_mitis")
		if dt == 360:
			print("2. perchée 6 s : Mitis ", vus.map(func(x): return noms[x]), "  à ", snapped(m.global_position.distance_to(h.global_position) / 16, 0.1), " case(s)  vie ", snapped(vie_avant, 0.1), " → ", snapped(e.vie, 0.1))
			m._poursuite_reste = 0.1
		if dt == 380:
			print("   poursuite finie : Mitis ", noms[m.etat], "  renonce ", snapped(m._renonce_reste, 0.1), " s")
			suivante()
	# 3. Redescendre (une direction).
	if etape == 3:
		appui("bas", 5, 8, dt)
		if dt == 50:
			print("3. redescendu : au sol = ", not h.est_perche(), "  visible = ", h._sprite_jour.visible, "  sprite à ", h._sprite_jour.position.y)
			suivante()
	# 4. Pendant le signal : il grimpe, le bond ne le touche pas.
	if etape == 4:
		if dt == 2:
			au_pied(); e.vie = e.vie_max; vie_avant = e.vie
			m.global_position = h.global_position + Vector2(2.5 * 16, 0)
			m.visible = true; m.modulate.a = 1.0; m._renonce_reste = 0.0
			m._commencer_signal(h)
			vus = []
		if not m.etat in vus: vus.append(m.etat)
		appui("action", 6, 8, dt)
		if dt == 90:
			print("4. grimpé pendant le signal : Mitis ", vus.map(func(x): return noms[x]), "  vie ", snapped(vie_avant, 0.1), " → ", snapped(e.vie, 0.1), " (intacte = réussi)")
			suivante()
	# 5. Moyen : l'oiseau pique sur lui en haut de l'arbre.
	if etape == 5:
		if dt == 2:
			e.difficulte = "moyen"
			if not h.est_perche(): au_pied()
			m.global_position = h.global_position + Vector2(6 * 16, 0)
			m.visible = true; m.modulate.a = 1.0; m.etat = 1; m._renonce_reste = 0.0; m._poursuite_reste = 0.0
			o.etat = 0; o._recharge = 0.0
			vie_avant = e.vie; vus = []
		if dt == 4 and not h.est_perche():
			Input.action_press("action")
		if dt == 6: Input.action_release("action")
		if dt == 60: m._poursuivre(h.global_position)
		if not o.etat in vus: vus.append(o.etat)
		if o.etat == 2 and o.global_position.distance_to(h.point_vise()) < 10: capture("refuge_oiseau")
		if dt == 600:
			print("5. moyen, perché : oiseau ", vus, " (2 = piqué)  vie ", snapped(vie_avant, 0.1), " → ", snapped(e.vie, 0.1), " (− 10 attendu)")
			quit()
	return false
