extends SceneTree
## La chasse : lance, loup tué par surprise, dépeçage (sans puis avec couteau), corps qui disparaît, meute qui
## se reforme ; ours (surprise, fuite blessé, retour guéri, mort) ; cerf (herbes hautes, surprise) ; mouton ; sauvegarde.
var f := 0
var h; var e; var z; var T; var meute; var ours; var harde; var troupeau
var etape := 0
var t0 := 0
var loup_vise
var corps_loup
func est(n, fichier):
	return n.get_script() != null and n.get_script().resource_path.ends_with(fichier)
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
func tenir(id):
	e.mains = {"gauche": {}, "droite": {"id": id, "quantite": 1}}
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func corps():
	return get_nodes_in_group("corps")
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps")
		meute = get_first_node_in_group("meutes"); ours = get_first_node_in_group("ours"); harde = get_first_node_in_group("hardes"); troupeau = get_first_node_in_group("troupeaux")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		vider()
		var r = root.get_node("Reglages")
		var lance = r.objet("lance")
		print("lance : dégâts ", lance.get("degats"), " portée ", lance.get("portee_frappe_cases"), " recharge ", lance.get("recharge_frappe_s"), "  recette ", r.recettes.filter(func(x): return x.id == "lance").map(func(x): return x.ingredients))
		tenir("lance")
		print("   en main : dégâts ", e.degats_frappe(), "  recharge ", e.recharge_frappe(), "  portée ", e.portee_frappe_cases())
		suivante(); return false
	# 1. Un loup qui rôde (pas repéré le héros) : un coup de lance le tue (4 × 2 = 8).
	if etape == 1:
		if dt == 1:
			T.secondes = 900.0   # la nuit
			meute.etat = 2; meute._montrer(true)   # RODE
			loup_vise = meute.loups[0]
			print("1. loups ", meute.loups.size(), "  vie du loup ", loup_vise.vie)
		if dt == 3:
			meute.set_process(false)
			h.position = loup_vise.global_position + Vector2(-28, 0); h.velocity = Vector2.ZERO; h.regard = "cote"
			h._sprite_jour.flip_h = false
		if dt == 5: Input.action_press("frapper")
		if dt == 7: Input.action_release("frapper")
		if dt == 25:
			meute.set_process(true)
			print("   après le coup : corps ", corps().size(), "  loups ", meute.loups.size(), "  état meute ", meute.etat, " (8 = FUIT, 9 = PARTIE)")
			corps_loup = corps()[0] if corps().size() else null
			capture("chasse_loup_mort")
			suivante(); return false
	# 2. Dépecer : sans couteau, refus ; avec, 3 s en tenant Action.
	if etape == 2:
		if dt == 1:
			h.position = corps_loup.global_position + Vector2(-12, 0); h.velocity = Vector2.ZERO
			Input.action_press("action")
		if dt == 4: Input.action_release("action")
		if dt == 10:
			print("2. sans couteau : messages ", h._messages.map(func(m): return m.texte), "  en train ", h._recolte != null)
			tenir("couteau")
			Input.action_press("action")
		if dt == 100: capture("chasse_depece")
		if dt == 10 + 200:
			Input.action_release("action")
			print("   avec le couteau (3,3 s) : peau ", e.quantite("peau_loup"), "  viande ", e.quantite("viande_crue"), "  os ", corps_loup.depece)
			T.total += 1.1 * T.duree_jour()
		if dt == 10 + 205:
			print("   +1 jour : corps restants ", corps().size())
			suivante(); return false
	# 3. La meute se reforme 5 jours après.
	if etape == 3:
		if dt == 1:
			meute._cacher_a_la_taniere()
			T.total += 5.1 * T.duree_jour()
		if dt == 5:
			print("3. +5 jours : loups ", meute.loups.size(), " / ", meute._nombre, "  vie ", meute.loups.map(func(l): return l.vie))
			suivante(); return false
	# 4. L'ours : surprise (il mange) 8 ; puis il charge ; très blessé il fuit 2 jours ; mort.
	if etape == 4:
		if dt == 1:
			T.secondes = 300.0
			tenir("lance")
			ours.etat = 0; ours._minuteur = 0.0
			print("4. ours : vie ", ours.vie, "  coup par surprise : ", ours.recevoir_frappe(), "  vie ", ours.vie, "  état ", ours.NOMS[ours.etat])
			ours.vie = 12.0
			ours.recevoir_frappe()
			print("   à 12, un coup : vie ", ours.vie, "  état ", ours.NOMS[ours.etat], "  retour dans ", snapped((ours._retour_a - T.total) / T.duree_jour(), 0.01), " jours")
		if dt == 300:
			print("   parti : visible ", ours.visible)
			T.total += 2.1 * T.duree_jour()
		if dt == 310:
			print("   +2 jours : état ", ours.NOMS[ours.etat], "  visible ", ours.visible, "  vie ", ours.vie)
			ours.vie = 3.0; ours.etat = 0
			ours.recevoir_frappe()
			print("   tué : corps d'ours ", corps().filter(func(c): return c.sorte == "ours").size(), "  visible ", ours.visible, "  retour dans ", snapped((ours._retour_a - T.total) / T.duree_jour(), 0.01), " jours")
			suivante(); return false
	# 5. Le cerf : caché dans les herbes hautes, repéré à 3 cases, détale à 2 ; surprise : un coup de lance le tue.
	if etape == 5:
		if dt == 1:
			var herbes = get_nodes_in_group("herbes_hautes").filter(func(x): return x.visible)[0]
			h.position = herbes.position + Vector2(0, -6); h.velocity = Vector2.ZERO
		if dt == 3:
			print("5. dans les herbes ", h.dans_herbes_hautes(), "  repéré à ", harde._portee_alerte(h) / 16.0, " cases, détale à ", harde._portee_fuite(h) / 16.0)
			h.position = Vector2(10 * 16 + 8, 11 * 16 + 14)
		if dt == 5:
			print("   hors des herbes : repéré à ", harde._portee_alerte(h) / 16.0, " cases (marche ", h.bruit == 1, ")  détale à ", harde._portee_fuite(h) / 16.0)
			harde.etat = 0
			var cerf = harde.membres[0]
			var n = harde.membres.size()
			print("   cerf frappé (calme) : ", cerf.recevoir_frappe(), "  membres ", n, " → ", harde.membres.size(), "  corps ", corps().filter(func(c): return c.sorte in ["cerf", "biche"]).map(func(c): return [c.sorte, c.butin]), "  état ", harde.etat, " (3 = FUITE)")
			suivante(); return false
	# 6. Le mouton : un coup de lance, la confiance à 0, sa laine dans le butin.
	if etape == 6:
		if dt == 1:
			troupeau.confiance = 3
			var m = troupeau.membres.filter(func(x): return x.modele != "agneau")[0]
			var laine = m.a_de_la_laine()
			m.recevoir_frappe()
			print("6. mouton tué : membres ", troupeau.membres.size(), "  confiance ", troupeau.confiance, "  butin ", corps().filter(func(c): return c.sorte == "mouton").map(func(c): return c.butin), " (laine attendue : ", laine, ")")
		if dt == 20:
			capture("chasse_corps")
			suivante(); return false
	# 7. Sauvegarde puis reprise.
	if etape == 7:
		if dt == 1:
			z.sauvegarder()
			var d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("7. sauvegarde : faune ", d.get("faune"), "\n   corps ", d.get("corps", []).map(func(c): return [c.sorte, c.depece]))
			ours.restaurer({"vie": 30.0, "retour_a": T.total + 100.0})
			print("   ours restauré parti : état ", ours.NOMS[ours.etat])
			meute.restaurer({"vivants": 1, "nombre": 3, "mort_a": T.total})
			harde.restaurer({"modeles": ["cerf", "biche"], "vivants": ["biche"], "mort_a": T.total})
		if dt == 5:
			print("   meute restaurée : loups ", meute.loups.size(), "  harde : ", harde.membres.map(func(m): return m.modele))
			quit()
	return false
