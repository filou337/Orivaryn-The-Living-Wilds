extends SceneTree
## L'arc : deux mains, pas de flèche, tir bandé à fond sur un cerf calme (surprise : mort), tir trop tôt sur
## un mouton, flèche plantée devant un arbre et ramassée, ours, Mitis hors signal, visée la nuit, sauvegarde.
var f := 0
var h; var e; var z; var T; var R; var m; var harde; var troupeau; var ours
var etape := 0
var t0 := 0
var pos_tir
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
func est(n, fichier):
	return n.get_script() != null and n.get_script().resource_path.ends_with(fichier)
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func ligne_libre(a, b):
	var n = int(a.distance_to(b) / 4.0)
	for i in range(1, n):
		if not z.est_praticable(a.lerp(b, float(i) / n)): return false
	return true
## Une place à `cases` cases de la bête, ligne de tir libre, d'où on la regarde (côté gauche/droite d'abord).
func placer_face(bete, cases):
	for c in range(cases, 1, -1):
		if placer_a(bete, c): return true
	return false
func placer_a(bete, cases):
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var p = bete.global_position - d * cases * 16.0
		if z.est_praticable(p) and ligne_libre(p, bete.global_position):
			h.position = p; h.velocity = Vector2.ZERO
			h._animer(d, false, false)
			return true
	return false
func corps(sorte):
	return get_nodes_in_group("corps").filter(func(c): return c.sorte == sorte)
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		m = get_first_node_in_group("mitis"); harde = get_first_node_in_group("hardes"); troupeau = get_first_node_in_group("troupeaux"); ours = get_first_node_in_group("ours")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		T.secondes = 300.0
		vider()
		print("recettes : ", R.recettes.filter(func(x): return x.id.begins_with("arc") or x.id == "fleches").map(func(x): return [x.id, x.ingredients, x.quantite]))
		# Deux mains : la torche dans une main, l'arc dans l'autre : la torche retourne au sac.
		e.mains = {"gauche": {"id": "torche", "quantite": 1, "reste": 100.0, "allumee": false}, "droite": {}}
		e.sac[0] = {"id": "arc", "quantite": 1}
		e.placer_en_main(0, "droite")
		print("0. arc en main droite : mains ", [e.mains.gauche.get("id", "-"), e.mains.droite.get("id", "-")], "  sac ", e.sac.filter(func(p): return not p.is_empty()).map(func(p): return p.id))
		var i = e.sac.find(e.sac.filter(func(p): return not p.is_empty() and p.id == "torche")[0])
		e.placer_en_main(i, "gauche")
		print("   torche en main gauche : mains ", [e.mains.gauche.get("id", "-"), e.mains.droite.get("id", "-")])
		vider()
		e.mains = {"gauche": {}, "droite": {"id": "arc", "quantite": 1}}
		print("   arc tenu : ", e.arc_tenu())
		suivante(); return false
	if f < 5: return false
	if m:
		m.global_position = Vector2(600, 40); m.visible = false
	e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max
	# 1. Sans flèche : message.
	if etape == 1:
		if dt == 2: Input.action_press("frapper")
		if dt == 4: Input.action_release("frapper")
		if dt == 8:
			print("1. sans flèche : ", h._messages.map(func(x): return x.texte), "  bande ", h._bande_temps)
			e.ajouter_objet("fleche", 10)
			suivante(); return false
	# 2. Le cerf calme à 5 cases, bandé à fond (50 images) : 3 × 2 = 6 : mort d'une flèche.
	if etape == 2:
		if dt == 1:
			harde.etat = 0
			harde.set_process(false)   # la harde reste calme (une biche pourrait être plus près du héros)
			var cerf = harde.membres[0]
			print("2. place de tir : ", placer_face(cerf, 5), "  état harde ", harde.etat, "  vie ", cerf.vie)
		if dt == 40: Input.action_press("frapper")
		if dt == 67:
			capture("arc_bande")
			print("   bande depuis ", snapped(h._bande_temps, 0.01), " s  vitesse ", h.velocity, "  bruit ", h.bruit)
		if dt == 82: Input.action_release("frapper")
		if dt == 84:
			print("   flèches dans le sac ", e.quantite("fleche"), "  en vol ", get_nodes_in_group("fleches").size() == 0)
			capture("arc_vol")
		if dt == 120:
			harde.set_process(true)
			print("   corps de cerf ", corps("cerf").size() + corps("biche").size(), "  harde ", harde.etat, " (3 = FUITE)  flèches plantées ", get_nodes_in_group("fleches").size())
			suivante(); return false
	# 3. Un mouton, tir trop tôt (10 images) : 1 × 2 = 2 de dégâts.
	if etape == 3:
		if dt == 1:
			var mo = troupeau.membres[0]
			mo.vie = 4.0
			print("3. place : ", placer_face(mo, 4), "  vie du mouton ", mo.vie)
			troupeau.set_process(false); mo.set_process(false); mo.set_physics_process(false)
		if dt == 3: Input.action_press("frapper")
		if dt == 13: Input.action_release("frapper")
		if dt == 14:
			var fl = get_nodes_in_group("frappables").filter(func(x): return est(x, "fleche.gd"))
			print("   héros ", h.position, " regard ", h.regard, "  mouton ", troupeau.membres[0].global_position, "  flèches ", e.quantite("fleche"))
		if dt == 50:
			print("   plantées ", get_nodes_in_group("fleches").map(func(x): return x.global_position))
			print("   trop tôt : vies des moutons ", troupeau.membres.map(func(x): return x.vie), " (un à 2 attendu : 1 × 2)  corps ", get_nodes_in_group("corps").map(func(c): return c.sorte))
			troupeau.set_process(true)
			suivante(); return false
	# 4. Vers un arbre : la flèche se plante devant ; Action la ramasse.
	if etape == 4:
		if dt == 1:
			for fl in get_nodes_in_group("fleches"): fl.queue_free()
			var arbre = get_nodes_in_group("frappables").filter(func(a): return est(a, "arbre.gd") and a.etat == "arbre")
			var ok = false
			for a in arbre:
				for d in [Vector2.LEFT, Vector2.RIGHT]:
					var p = a.global_position - d * 4 * 16.0
					if z.est_praticable(p) and ligne_libre(p, a.global_position - d * 16.0) and harde.membres.all(func(c): return c.global_position.distance_to(p) > 200):
						h.position = p; h.velocity = Vector2.ZERO; h._animer(d, false, false); ok = true; pos_tir = p; break
				if ok: break
			print("4. devant un arbre : ", ok)
		if dt == 3: Input.action_press("frapper")
		if dt == 40:
			capture("arc_bande2"); print("ECRAN ", h.get_global_transform_with_canvas().origin)
		if dt == 45: Input.action_release("frapper")
		if dt == 49: capture("arc_vol2")
		if dt == 90:
			var fl = get_nodes_in_group("fleches")
			print("   plantée : ", fl.size(), "  à ", (fl[0].global_position.distance_to(pos_tir) / 16.0) if fl.size() else -1, " cases  praticable ", z.est_praticable(fl[0].global_position) if fl.size() else null)
			if fl.size():
				h.position = fl[0].global_position + Vector2(-8 * sign(fl[0].global_position.x - pos_tir.x), 0)
		if dt == 95: Input.action_press("action")
		if dt == 100: Input.action_release("action")
		if dt == 110:
			print("   ramassée : flèches ", e.quantite("fleche"), "  plantées ", get_nodes_in_group("fleches").size(), "  messages ", h._messages.map(func(x): return x.texte))
			suivante(); return false
	# 5. Ours qui mange, Mitis hors signal, visée de nuit, arc de chasseur silencieux.
	if etape == 5:
		if dt == 1:
			ours.etat = 0; ours.vie = 30.0; ours._montrer(true)
			var fl = load("res://scripts/heros/fleche.gd").new(); fl.zone = z; fl.degats = 3.0; fl.depuis = ours.global_position + Vector2(-80, 0)
			root.add_child(fl); fl.global_position = ours.global_position
			fl._toucher(ours)
			print("5. ours touché par surprise : vie ", ours.vie, " (24)  état ", ours.NOMS[ours.etat])
			m.visible = true
			print("   Mitis cachée touchable ? ", load("res://scripts/heros/fleche.gd").peut_toucher(m), "   lapin ", get_nodes_in_group("frappables").filter(func(x): return est(x, "lapin.gd")).size())
			T.secondes = 900.0
		if dt == 3:
			var loin = troupeau.membres[0]
			h.position = loin.global_position + Vector2(-6 * 16, 0)
			print("   nuit, bête à 6 cases : visée ", h.viser(Vector2.RIGHT, 160.0) != null, "  à 2 cases : ", false)
			h.position = loin.global_position + Vector2(-2 * 16, 0)
			print("   à 2 cases : visée ", h.viser(Vector2.RIGHT, 160.0) == loin, "  (touchable ", load("res://scripts/heros/fleche.gd").peut_toucher(loin), " visible ", loin.visible, " écart ", loin.global_position - h.global_position, " phase ", T.phase, ")")
			T.secondes = 300.0
			e.mains = {"gauche": {}, "droite": {"id": "arc_chasseur", "quantite": 1}}
			h.position = Vector2(10 * 16 + 8, 11 * 16 + 14); h._animer(Vector2.UP, false, false)
		if dt == 5: Input.action_press("frapper")
		if dt == 30:
			Input.action_release("frapper")
		if dt == 32:
			print("   arc de chasseur : bruit du tir ", h.bruit, " (0 = immobile)  arc simple : ", R.objet("arc").tir.bruit)
		if dt == 60:
			h.get_parent().add_child(load("res://scripts/monde/fleche_plantee.gd").nouvelle(h.position + Vector2(20, 0), T.total + 100.0))
		if dt == 62:
			z.sauvegarder()
			var d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("6. sauvegarde : flèches ", d.get("fleches", []).size(), " (", get_nodes_in_group("fleches").size(), " au sol)")
			capture("arc_hud")
			quit()
	return false
