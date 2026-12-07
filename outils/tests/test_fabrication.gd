extends SceneTree
## Teste l'écorce du bouleau et la fabrication à la main (onglet Fabriquer, barre, annulation, résultats).
var f := 0
var h; var e; var inv
var etape := 0
var t0 := 0
var bouleau
var rec

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func appui(action, a, b, dt):
	if dt == a: Input.action_press(action)
	if dt == b: Input.action_release(action)

func suivante():
	etape += 1; t0 = f

func compte():
	return "écorce %d  fibres %d  branches %d  pierres %d  cordes %d  bâtons %d" % [e.quantite("ecorce"), e.quantite("fibres"), e.quantite("branche"), e.quantite("pierre"), e.quantite("corde"), e.quantite("baton_taille")]

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); inv = get_first_node_in_group("inventaire")
		e.faim = 100.0; e.soif = 100.0
		for i in e.sac.size(): e.sac[i] = {}
		e.mains = {"gauche": {}, "droite": {}}
		root.get_node("Temps").secondes = 100.0
		for r in get_nodes_in_group("recoltables"):
			if r.source == "ecorce" and (rec == null or r.global_position.distance_to(h.position) < rec.global_position.distance_to(h.position)): rec = r
		bouleau = rec.get_parent()
		print("bouleaux avec écorce : ", get_nodes_in_group("recoltables").filter(func(r): return r.source == "ecorce").size())
		suivante()
		return false
		return false
	# 1. Peler un bouleau.
	if etape == 1:
		if dt == 2: h.position = bouleau.position + Vector2(0, 9); h.velocity = Vector2.ZERO; h.regard = "haut"
		if dt == 6: print("   cible = écorce : ", h._cible == rec)
		appui("action", 8, 70, dt)
		if dt == 75:
			print("1. pelé : ", compte(), "  tache visible ", bouleau._pelure.visible, "  disponible ", rec.disponible)
			e.ajouter_objet("fibres", 4); e.ajouter_objet("branche", 2); e.ajouter_objet("pierre", 1)
			h.position += Vector2(0, 30)
			suivante()
			return false
	# 2. Ouvrir le sac, onglet Fabriquer (R), torche (1), Action : il fabrique 3 s, la torche sort allumée.
	if etape == 2:
		if dt == 21: capture("bouleau_pele")
		appui("inventaire", 2, 4, dt)
		appui("onglet", 8, 10, dt)
		if dt == 14:
			Input.action_press("ui_accept"); Input.action_release("ui_accept")
			var k := InputEventKey.new(); k.physical_keycode = KEY_1; k.pressed = true
			Input.parse_input_event(k)
		if dt == 20: capture("onglet_fabriquer"); print("2. onglet ", inv.onglet, "  choisie ", inv._choisie, "  peut ", inv.veut_action())
		appui("action", 22, 24, dt)
		if dt == 30: print("   sac fermé ", not inv.ouvert, "  fabrique ", not h._fabrication.is_empty(), "  bruit de récolte ", h.ramasse_en_cours())
		if dt == 110: capture("fabrique_torche")
		if dt == 220:
			print("   après 3,6 s : ", compte(), "  main gauche ", e.mains.gauche)
			suivante()
			return false
	# 3. Corde : bouger après 1 s annule, rien n'est perdu.
	if etape == 3:
		if dt == 2: h.commencer_fabrication(root.get_node("Reglages").recettes_a_la_main()[1])
		appui("droite", 60, 64, dt)
		if dt == 80:
			print("3. corde annulée (bougé) : en cours ", not h._fabrication.is_empty(), "  ", compte())
			h.commencer_fabrication(root.get_node("Reglages").recettes_a_la_main()[1])
		if dt == 220:
			print("   corde finie : ", compte())
			suivante()
			return false
	# 4. Bâton taillé, tenu en main droite : la frappe porte à 2 cases.
	if etape == 4:
		if dt == 2: h.commencer_fabrication(root.get_node("Reglages").recettes_a_la_main()[2])
		if dt == 150:
			print("4. bâton : ", compte(), "  portée sans ", e.portee_frappe_cases())
			for i in e.sac.size():
				if not e.sac[i].is_empty() and e.sac[i].id == "baton_taille": e.placer_en_main(i, "droite")
			print("   tenu en main droite : ", e.mains.droite.get("id", "-"), "  portée ", e.portee_frappe_cases(), " cases")
			print("   corde possible sans fibres : ", e.peut_fabriquer(root.get_node("Reglages").recettes_a_la_main()[1]))
		if dt == 170:
			h.regard = "bas"; capture("tient_baton")
			quit()
	return false
