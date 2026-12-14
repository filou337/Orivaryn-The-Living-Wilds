extends SceneTree
## Teste l'arbre-refuge : monter, perché (la vue s'élargit), redescendre.
var f := 0
var h; var e
var etape := 0
var t0 := 0
var arbre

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
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur")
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
	# 2. (Mitis au pied de l'arbre, retirée le 2026-12-14.)
	if etape == 2:
		suivante()
	# 3. Redescendre (une direction).
	if etape == 3:
		appui("bas", 5, 8, dt)
		if dt == 50:
			print("3. redescendu : au sol = ", not h.est_perche(), "  visible = ", h._sprite_jour.visible, "  sprite à ", h._sprite_jour.position.y)
			suivante()
	# (4 et 5, le signal de Mitis et son oiseau, retirés le 2026-12-14.)
	if etape == 4:
		quit()
	return false
