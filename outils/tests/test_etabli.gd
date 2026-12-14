extends SceneTree
## Teste l'établi : fabriquer, poser (fantôme), l'onglet Établi, recettes avec outil, feu posé, sauvegarde,
## démontage, torche longue, outil en main.
var f := 0
var h; var e; var inv; var z; var R
var etape := 0
var t0 := 0
var etabli
var case0

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func appui(action, a, b, dt):
	if dt == a: Input.action_press(action)
	if dt == b: Input.action_release(action)

func suivante():
	etape += 1; t0 = f

func recette(id):
	for r in R.recettes:
		if r.id == id: return r

func place_de(id):
	for i in e.sac.size():
		if not e.sac[i].is_empty() and e.sac[i].id == id: return i
	return -1

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); inv = get_first_node_in_group("inventaire")
		R = root.get_node("Reglages"); z = h.zone
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max
		root.get_node("Temps").secondes = 100.0
		for i in e.sac.size(): e.sac[i] = {}
		e.mains = {"gauche": {}, "droite": {}}
		for id in ["bois", "pierre"]: e.ajouter_objet(id, 20)
		e.ajouter_objet("corde", 6); e.ajouter_objet("fibres", 10); e.ajouter_objet("ecorce", 10)
		# 4 cases libres en colonne (+ celle du dessus) : le héros, l'établi, le héros encore, puis le feu posé devant lui.
		var c = z.case_de(h.position)
		for dy in range(-6, 7):
			for dx in range(-8, 9):
				var k = c + Vector2i(dx, dy)
				if case0 == null and z.case_libre(k) and z.case_libre(k + Vector2i(0, 1)) and z.case_libre(k + Vector2i(0, 2)) and z.case_libre(k + Vector2i(0, 3)) and z.case_libre(k + Vector2i(0, -1)):
					case0 = k
		h.position = z.pied_de(case0) + Vector2(0, -2); h.velocity = Vector2.ZERO; h.regard = "bas"
		print("départ case ", case0)
		suivante()
		return false
	# 1. Fabriquer l'établi à la main (4 s).
	if etape == 1:
		if dt == 2: h.commencer_fabrication(recette("etabli"))
		if dt == 260:
			print("1. établi fabriqué : dans le sac ", e.quantite("etabli"), "  bois ", e.quantite("bois"), " (16)  cordes ", e.quantite("corde"), " (4)")
			suivante()
			return false
	# 2. Sac : choisir l'établi, Action → fantôme ; Action → posé.
	if etape == 2:
		if dt == 2: inv.ouvert = true; inv.visible = true; inv._choisie = place_de("etabli")
		if dt == 4: print("2. bouton : ", inv._texte_bouton(), "  veut_action ", inv.veut_action())
		appui("action", 6, 8, dt)
		if dt == 12: print("   sac fermé ", not inv.ouvert, "  pose en cours : ", h._pose_id, "  case ", h.case_de_pose(), " libre ", z.case_libre(h.case_de_pose()))
		if dt == 14: capture("etabli_fantome")
		appui("action", 20, 22, dt)
		if dt == 30:
			etabli = get_first_node_in_group("etablis")
			print("   posé : ", etabli != null, "  dans le sac ", e.quantite("etabli"), "  case occupée ", not z.case_libre(h.case_de_pose()), "  praticable ", z.est_praticable(etabli.position))
			# Un arbre : interdit.
			var arbre_case = null
			for a in get_nodes_in_group("recoltables"):
				if a.source == "ecorce": arbre_case = z.case_de(a.get_parent().position)
			print("   case d'un arbre libre ? ", z.case_libre(arbre_case))
			suivante()
			return false
	# 3. Devant l'établi, appui court : le sac s'ouvre sur l'onglet Établi.
	if etape == 3:
		if dt == 2: h.position = etabli.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h.regard = "haut"
		if dt == 46: print("3. cible = établi : ", h._cible == etabli)
		appui("action", 48, 52, dt)
		if dt == 56:
			print("   sac ", inv.ouvert, "  onglet ", inv.onglet, "  onglets ", inv._onglets(), "  taille ", inv._taille())
			inv._choisie = 1   # hache
		if dt == 58: capture("onglet_etabli")
		# 4. Hache (bâton taillé manquant : impossible) ; puis couteau.
		if dt == 60:
			print("4. hache possible sans bâton : ", inv.veut_action())
			inv._choisie = 4   # couteau
		appui("action", 64, 66, dt)
		if dt == 70: print("   couteau : sac fermé ", not inv.ouvert, "  regard ", h.regard, "  anim ", h._sprite_jour.animation)
		if dt == 140: capture("travaille")
		if dt == 260:
			print("   couteau fabriqué : ", e.quantite("couteau"), "  pierres ", e.quantite("pierre"))
			suivante(); etape += 1
			return false
	# 5. Outils : colle demande le couteau (sac ou main), il n'est pas retiré. Planche demande la hache.
	if etape == 5:
		if dt == 2:
			print("5. colle avec couteau : ", e.peut_fabriquer(recette("colle")), "  planche sans hache : ", e.peut_fabriquer(recette("planche")))
			e.placer_en_main(place_de("couteau"), "droite")
			print("   couteau en main : colle ", e.peut_fabriquer(recette("colle")))
			h.commencer_fabrication(recette("colle"))
		if dt == 200:
			print("   colle : ", e.quantite("colle"), "  couteau toujours en main ", e.mains.droite.get("id", "-"), "  écorces ", e.quantite("ecorce"), " (7)")
			inv.ouvert = true; inv.visible = true; inv.onglet = "Établi"; inv._choisie = 9
		if dt == 202: capture("recette_outil")
		if dt == 204:
			inv.ouvert = false; inv.visible = false; inv.onglet = "Sac"
			suivante()
			return false
	# 6. Cordes x2, torche longue (allumée en main gauche, 6 min).
	if etape == 6:
		if dt == 2: h.commencer_fabrication(recette("cordes"))
		if dt == 200:
			print("6. cordes : ", e.quantite("corde"), " (5 = 4+2-1 colle? non : 4+2)")
			e.ajouter_objet("baton_taille", 1)
			h.commencer_fabrication(recette("torche_longue"))
		if dt == 460:
			print("   torche longue : main gauche ", e.mains.gauche.get("id", "-"), " allumée ", e.mains.gauche.get("allumee", false), " reste ", snapped(e.mains.gauche.get("reste", 0), 1))
			suivante()
			return false
	# 7. Feu de camp : fabriquer, poser à côté (case de droite), allumer, sauvegarder.
	if etape == 7:
		if dt == 2: h.commencer_fabrication(recette("feu_de_camp"))
		if dt == 260:
			print("7. feu fabriqué : ", e.quantite("feu_de_camp"))
			h.position = z.pied_de(case0 + Vector2i(0, 2)) + Vector2(0, -2); h.regard = "bas"
			h.commencer_pose("feu_de_camp")
		if dt == 264: capture("feu_fantome")
		appui("action", 266, 268, dt)
		if dt == 275:
			var feux = get_nodes_in_group("feux").filter(func(x): return x.pose)
			print("   feu posé : ", feux.size(), "  dans le sac ", e.quantite("feu_de_camp"))
			z.sauvegarder()
			var d = root.get_node("Sauvegarde").lire_zone() if root.has_node("Sauvegarde") else null
			if d == null: d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("   sauvegarde poses : ", d.get("poses"))
			suivante()
			return false
	# 8. Feu posé éteint : appui long = démonté (+3 pierres). Établi : appui long = démonté.
	if etape == 8:
		var feu = null
		for x in get_nodes_in_group("feux"):
			if x.pose: feu = x
		if dt == 2:
			print("8. avant : pierres ", e.quantite("pierre"), "  bois ", e.quantite("bois"))
			h.position = feu.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h.regard = "haut"
		appui("action", 46, 120, dt)
		if dt == 130:
			print("   feu démonté : ", get_nodes_in_group("feux").filter(func(x): return x.pose).size() == 0, "  pierres ", e.quantite("pierre"))
			h.position = etabli.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h.regard = "haut"
		appui("action", 134, 210, dt)
		if dt == 220:
			print("   établi démonté : ", get_nodes_in_group("etablis").size() == 0, "  bois ", e.quantite("bois"), "  case libre ", z.case_libre(case0 + Vector2i(0, 1)))
			suivante()
			return false
	# 9. Hache tenue en main.
	if etape == 9:
		if dt == 2:
			e.mains.droite = {"id": "hache", "quantite": 1}
			h.regard = "bas"; h.position += Vector2(0, 20)
			print("9. hache en main : portée ", e.portee_frappe_cases())
		if dt == 6:
			capture("tient_hache")
			quit()
	return false
