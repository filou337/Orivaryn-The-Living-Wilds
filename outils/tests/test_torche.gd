extends SceneTree
## Teste la torche et les mains : nourrir (appui court) / allumer (appui long) au feu, ranger, replacer, rallumer,
## la nuit avec la torche, la torche qui s'use et s'éteint, la sauvegarde.
var f := 0
var h; var e; var inv; var feu
var etape := 0
var t0 := 0

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func appui(action, a, b, dt):
	if dt == a: Input.action_press(action)
	if dt == b: Input.action_release(action)

func suivante():
	etape += 1; t0 = f

func mains():
	var r = {}
	for k in e.mains:
		var p = e.mains[k]
		r[k] = "-" if p.is_empty() else ("allumée " if p.allumee else "éteinte ") + str(snapped(p.reste, 1)) + " s"
	return r

func au_feu():
	h.position = feu.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h.regard = "haut"

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur")
		inv = get_first_node_in_group("inventaire")
		e.faim = 100.0; e.soif = 100.0; e.difficulte = "facile"; e.instinct = 0.0
		for i in e.sac.size(): e.sac[i] = {}
		e.mains = {"gauche": {}, "droite": {}}
		e.ajouter_objet("branche", 2); e.ajouter_objet("bois", 2)
		for x in get_nodes_in_group("feux"):
			if feu == null or x.position.distance_to(h.position) < feu.position.distance_to(h.position): feu = x
		feu.allume = true; feu.combustible = feu._duree() * 0.5; feu._mettre_a_jour_aspect()
		suivante()
		return false
	# 1. Appui court : on nourrit le feu.
	if etape == 1:
		if dt == 2: au_feu()
		appui("action", 6, 9, dt)
		if dt == 40:
			print("1. appui court : bois ", e.quantite("bois"), " (1 attendu)  branches ", e.quantite("branche"), "  mains ", mains())
			suivante()
	# 2. Appui long : une torche allumée en main gauche ; encore : en main droite.
	if etape == 2:
		appui("action", 2, 45, dt)
		if dt == 20: print("   à 0,3 s : cercle = ", h._maintien != null)
		appui("action", 70, 110, dt)
		if dt == 140:
			print("2. deux appuis longs : branches ", e.quantite("branche"), " (0 attendu)  bois ", e.quantite("bois"), "  mains ", mains())
			suivante()
	# 3. G : la torche gauche retourne dans le sac (éteinte). Puis sac ouvert, place choisie, G : en main, éteinte.
	if etape == 3:
		appui("main_gauche", 2, 4, dt)
		if dt == 10:
			var p = -1
			for i in e.sac.size():
				if not e.sac[i].is_empty() and e.sac[i].id == "torche": p = i
			print("3. rangée : mains ", mains(), "  dans le sac : ", e.sac[p] if p != -1 else "rien", "  icône ", e.icone(e.sac[p]) if p != -1 else "")
			inv.ouvert = true; inv.visible = true; inv._choisie = p
		if dt == 12: capture("torche_sac")
		appui("main_gauche", 14, 16, dt)
		if dt == 25:
			print("   replacée (G, sac ouvert) : mains ", mains())
			inv.ouvert = false; inv.visible = false; inv._choisie = -1
		appui("action", 30, 70, dt)
		if dt == 90:
			print("   rallumée au feu : mains ", mains())
			suivante()
	# 4. La nuit, loin du feu, la torche allumée en main gauche.
	if etape == 4:
		if dt == 1:
			root.get_node("Temps").secondes = 950.0
			e.ranger_main("droite")
			h.position = feu.position + Vector2(10 * 16, 0)
			if not get_nodes_in_group("feux").all(func(x): return not x.protege(h.position)): print("   (le héros est dans la lumière d'un feu !)")
		if dt == 400: capture("torche_nuit")
		if dt == 480:
			print("4. nuit, torche : mains ", mains())
			e.mains.gauche.reste = 0.3
			suivante()
	# 5. La torche s'éteint (usée).
	if etape == 5:
		if dt == 300:
			print("5. torche usée : mains ", mains())
			suivante()
	# 6. Sauvegarde : la torche garde ce qui lui reste.
	if etape == 6:
		if dt == 2:
			e.mains.gauche = {"id": "torche", "quantite": 1, "reste": 120.0, "allumee": true}
		if dt == 420:
			var d = JSON.parse_string(JSON.stringify(e.vers_dict()))
			e.mains = {"gauche": {}, "droite": {}}
			e.depuis_dict(d)
			print("   sauvegarde relue : mains ", mains(), "  quantité entière ", typeof(e.mains.gauche.quantite) == TYPE_INT)
			var j = get_first_node_in_group("jauges")
			var toucher := InputEventScreenTouch.new()
			toucher.pressed = true; toucher.position = root.get_final_transform() * (j.position + Vector2(9, 38) * j.scale)
			Input.parse_input_event(toucher)
		if dt == 425:
			var c = null
			for n in root.get_node("Main").get_children() if root.has_node("Main") else []: pass
			print("7. toucher la main gauche : mains ", mains(), "  torches dans le sac ", e.sac.filter(func(p): return not p.is_empty() and p.id == "torche").size())
			quit()
	return false
