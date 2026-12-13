extends SceneTree
## Les pièges : pose, lapin pris la nuit, vol par un loup, ramasser ; assommoir déclenché par un mouton ; fosse
## creusée à la pelle, loup pris (meute qui fuit, libéré), pieux remis ; mâchoires : l'ours les casse, un cerf y
## meurt ; appât qui attire un loup ; le héros qui court dans la fosse ; reprendre un piège ; sauvegarde.
var f := 0
var h; var e; var z; var T; var R; var m; var meute; var ours; var harde; var troupeau
var etape := 0
var t0 := 0
var p; var p2; var loup; var cerf; var vie_avant
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func suivante():
	etape += 1; t0 = f
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func piege_vers(point):
	var c = z.case_de(point)
	var pi = z.poser_piege(p_id, c)
	return pi
var p_id := "collet"
func poser(id, point):
	p_id = id
	return piege_vers(point)
## Une case libre pour un piège près de ce point.
func case_libre_pres(point):
	var c0 = z.case_de(point)
	for r in range(0, 8):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c = c0 + Vector2i(dx, dy)
				if load("res://scripts/monde/piege.gd").peut_poser(z, c): return c
	return null
func pieges():
	return get_nodes_in_group("pieges")
func _process(_d) -> bool:
	f += 1
	if f < 5: return false
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		m = get_first_node_in_group("mitis"); meute = get_first_node_in_group("meutes"); ours = get_first_node_in_group("ours"); harde = get_first_node_in_group("hardes"); troupeau = get_first_node_in_group("troupeaux")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		T.secondes = 300.0
		vider(); e.mains = {"gauche": {}, "droite": {}}
		print("recettes : ", R.recettes.filter(func(x): return x.id in ["collet", "assommoir", "machoires"]).map(func(x): return [x.id, x.ingredients]))
		suivante(); return false
	if m:
		m.global_position = Vector2(600, 40); m.visible = false
	e.faim = 100.0; e.soif = 100.0
	# 1. Poser un collet depuis le sac, près d'un coin à lapins.
	if etape == 1:
		if dt == 1:
			var lapin = get_nodes_in_group("frappables").filter(func(x): return x.has_method("maison"))[0]
			var c = case_libre_pres(lapin.maison())
			h.position = z.pied_de(c) + Vector2(0, 16); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
			e.ajouter_objet("collet", 2)
			h.commencer_pose("collet")
			print("1. case visée ", h.case_de_pose(), " (attendue ", c, ")  chemin interdit : ", z.lettre(z.pied_de(c)))
		if dt == 3: Input.action_press("action")
		if dt == 5: Input.action_release("action")
		if dt == 10:
			p = pieges()[0] if pieges().size() else null
			print("   posé : ", pieges().size(), "  collets au sac ", e.quantite("collet"), "  passage libre ", z.est_praticable(p.global_position))
			suivante(); return false
	# 2. La nuit : un lapin pris (chance forcée à 1) ; un loup tout près le mange ; un autre ; ramassé.
	if etape == 2:
		if dt == 1:
			R.donnees["pieges"]["lapin_chance"] = 1.0
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + 2.0
		if dt == 3:
			print("2. nuit ", T.phase, "  prise prévue dans ", snapped(p._prise_a - T.total, 1), " s")
			T.total = p._prise_a + 0.5
		if dt == 5:
			print("   prise : ", p.prise)
			meute.set_process(false)
			var l = meute.loups[0]; l.visible = true; l.global_position = p.global_position + Vector2(30, 0)
		if dt == 7:
			print("   un loup à 2 cases la nuit : prise ", "« " + p.prise + " »", " (vide attendu)")
			meute.loups[0].visible = false; meute.set_process(true)
			p.prise = "lapin"; p._montrer()
			T.secondes = 300.0
			p.interagir()
			print("   ramassé : viande ", e.quantite("viande_crue"), "  prise ", "« " + p.prise + " »")
			R.donnees["pieges"]["lapin_chance"] = 0.5
			suivante(); return false
	# 3. Un mouton passe sur l'assommoir : il tombe.
	if etape == 3:
		if dt == 1:
			var mo = troupeau.membres[0]
			p2 = poser("assommoir", mo.global_position)
			p2.global_position = mo.global_position
		if dt == 4:
			print("3. assommoir sous un mouton : déclenché ", p2.declenche, "  mouton ", troupeau.membres.size(), " (tous là)")
			p2.interagir()
			print("   réarmé : ", not p2.declenche)
			p2.queue_free()
			suivante(); return false
	# 4. La fosse : lâché trop tôt, rien ; 4 s avec la pelle et 4 bâtons : creusée.
	if etape == 4:
		if dt == 1:
			e.mains = {"gauche": {}, "droite": {"id": "pelle", "quantite": 1}}
			e.ajouter_objet("baton_taille", 1)
			var c = case_libre_pres(p.global_position + Vector2(48, 0))
			h.position = z.pied_de(c) + Vector2(-16, 0); h.velocity = Vector2.ZERO; h._animer(Vector2.RIGHT, false, false)
		if dt == 3: Input.action_press("action")
		if dt == 5:
			Input.action_release("action")
			print("4. 1 bâton : ", h._messages.map(func(x): return x.texte).back())
			vider(); e.ajouter_objet("baton_taille", 4)
		if dt == 10: Input.action_press("action")
		if dt == 40: Input.action_release("action")
		if dt == 45:
			print("   lâché à 0,5 s : fosses ", pieges().filter(func(x): return x.id == "fosse").size(), "  bâtons ", e.quantite("baton_taille"))
		if dt == 75: Input.action_press("action")
		if dt == 75 + 260:
			Input.action_release("action")
			var fo = pieges().filter(func(x): return x.id == "fosse")
			print("   tenu 4,3 s : fosses ", fo.size(), "  chantier ", fo[0].chantier if fo.size() else null, "  bâtons ", e.quantite("baton_taille"))
			p2 = fo[0] if fo.size() else null
			e.mains = {"gauche": {}, "droite": {}}
			h.position += Vector2(-48, 0)
			suivante(); return false
	# 5. Un loup sur la fosse : 6 de dégâts, retenu 5 s, la meute fuit ; libéré ; pieux cassés, remis.
	if etape == 5:
		if dt == 1:
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + 2.0
			meute.etat = 2; meute._montrer(true)
			loup = meute.loups[0]
			loup.global_position = p2.global_position + Vector2(2, 0)
		if dt == 3:
			print("5. loup pris : retenu ", loup.retenu, "  vie ", loup.vie, " (2)  meute ", meute.etat, " (8 = FUIT)  pris ", meute._pris.size())
		if dt == 120:
			print("   après 2 s : sur la fosse ", loup.global_position.distance_to(p2.global_position) < 3)
		if dt == 330:
			print("   après 5,5 s : retenu ", loup.retenu, "  visible ", loup.visible, "  dans la meute ", loup in meute.loups, "  pieux cassés ", p2.declenche)
			vider()
			p2.interagir()
			print("   sans bâton : ", h._messages.map(func(x): return x.texte).back() if h._messages.size() else "")
			e.ajouter_objet("baton_taille", 4); p2.interagir()
			print("   avec 4 : réarmée ", not p2.declenche, "  bâtons ", e.quantite("baton_taille"))
			suivante(); return false
	# 6. Mâchoires sous l'ours : il les casse au bout de 3 s et charge.
	if etape == 6:
		if dt == 1:
			T.secondes = 300.0
			ours.etat = 0; ours.vie = 30.0; ours._montrer(true)
			p = poser("machoires", ours.global_position); p.global_position = ours.global_position
		if dt == 3: print("6. ours pris : ", ours.retenu, "  vie ", ours.vie)
		if dt == 200:
			print("   après 3,3 s : mâchoires ", is_instance_valid(p), " (cassées)  vie ", ours.vie, "  retenu ", ours.retenu, "  état ", ours.NOMS[ours.etat])
			ours.etat = 6; ours._ignore = 999.0
			suivante(); return false
	# 7. Mâchoires sous un cerf : il y meurt (6 de vie, 3 par seconde).
	if etape == 7:
		if dt == 1:
			harde.etat = 0
			for c in harde.membres: c.montrer(true)
			cerf = harde.membres[0]
			p = poser("machoires", cerf.global_position); p.global_position = cerf.global_position
		if dt == 3: print("7. cerf pris : ", cerf.retenu, "  harde ", harde.etat, " (3 = FUITE)")
		if dt == 160:
			print("   après 2,6 s : corps ", get_nodes_in_group("corps").map(func(c): return c.sorte), "  mâchoires fermées ", p.declenche, "  usure ", p.usure)
			p.interagir()
			print("   réarmées : ", not p.declenche)
			suivante(); return false
	# 8. Appât sur les mâchoires, la nuit : un loup vient et se fait prendre.
	if etape == 8:
		if dt == 1:
			vider(); e.ajouter_objet("viande_crue", 1)
			p.interagir()
			print("8. appât : ", p.appat, "  viande ", e.quantite("viande_crue"))
			meute._pris.clear()
			for l in meute.loups: l.retenu = false
			meute.etat = 2
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + 2.0
			meute._montrer(true)
			var l0 = meute.loups[0]
			for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var q = p.global_position + d * 5 * 16
				if z.est_praticable(q): l0.global_position = q; break
			h.position = p.global_position + Vector2(0, 14 * 16)
		if dt == 600 or (dt > 2 and p._bete != null and dt % 30 == 0):
			print("   loup venu à l'appât : pris ", p._bete != null, "  appât mangé ", not p.appat, "  après ", dt, " images")
			suivante(); return false
	# 9. Le héros court dans la fosse : il tombe (2 de dégâts) ; en marchant, il est arrêté au bord.
	if etape == 9:
		if dt == 1:
			T.secondes = 300.0
			meute.etat = 9; meute._montrer(false)
			e.vie = e.vie_max
			h.position = p2.global_position + Vector2(-40, -4); h.velocity = Vector2.ZERO
			Input.action_press("droite"); Input.action_press("courir")
		if dt == 40:
			Input.action_release("droite"); Input.action_release("courir")
			print("9. en courant : vie ", e.vie_max - e.vie, " perdue (2)  à terre ", h._au_sol or h._sonne_reste > 0)
		if dt == 100:
			e.vie = e.vie_max
			h.position = p2.global_position + Vector2(-40, -4); h.velocity = Vector2.ZERO
			Input.action_press("droite")
		if dt == 160:
			Input.action_release("droite")
			print("   en marchant : vie perdue ", e.vie_max - e.vie, "  distance au trou ", snapped(h.global_position.distance_to(p2.global_position + Vector2(0, -4)), 0.1), " (≥ 7)")
			suivante(); return false
	# 10. Reprendre le collet (tenir Action 1 s) ; sauvegarde.
	if etape == 10:
		if dt == 1:
			var col = pieges().filter(func(x): return x.id == "collet")[0]
			h.position = col.global_position + Vector2(0, 12); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
			vider()
		if dt == 3: Input.action_press("action")
		if dt == 75:
			Input.action_release("action")
		if dt == 80:
			print("10. repris : collets au sac ", e.quantite("collet"), "  pièges ", pieges().map(func(x): return x.id))
			z.sauvegarder()
			var d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("    sauvegarde : ", d.get("pieges", []).map(func(x): return [x.id, x.declenche, x.appat]))
			quit()
	return false
