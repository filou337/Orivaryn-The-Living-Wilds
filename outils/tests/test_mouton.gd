extends SceneTree
var f := 0
var h; var e; var z; var T; var R; var tr; var mt
var etape := 0
var t0 := 0
var cible
var vu_chasse := false
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
	for a in ["gauche", "droite", "haut", "bas", "courir", "action"]: Input.action_release(a)
func phase(nom):
	var j = R.val("temps", "jour_s"); var c = R.val("temps", "crepuscule_s"); var n = R.val("temps", "nuit_s")
	T.secondes = {"jour": 100.0, "nuit": j + c + 20.0, "aube": j + c + n + 5.0}[nom]
func est(n, s): return n.get_script() != null and n.get_script().resource_path.ends_with(s)
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		tr = get_first_node_in_group("troupeaux"); mt = get_first_node_in_group("meutes")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		phase("jour")
		# La marche en 6 images, pour chaque mouton (fiche cycle_marche.md).
		for m in tr.membres:
			var images: int = m._sprite.sprite_frames.get_frame_count("marche")
			print("marche du ", m.modele, " : ", images, " images")
			if images != 6: push_error("SCRIPT ERROR (test) : la marche du mouton doit avoir 6 images")
		suivante(); return false
	if tr == null: return false
	for o in get_nodes_in_group("ours"): o._ignore = 1000.0
	if etape != 6 and etape != 7 and mt: mt.etat = 9
	e.faim = 100.0; e.soif = 100.0
	# 1. Le troupeau, l'enclos ; le muret bloque.
	if etape == 1:
		if dt == 2:
			var murets = 0
			for n in z._monde.get_children(): if est(n, "muret.gd"): murets += 1
			print("troupeau : ", tr.membres.map(func(x): return x.modele), "  murets ", murets, "  muret praticable ? ", z.est_praticable(tr.enclos() + Vector2(-2 * 16, -2 * 16)))
			h.position = tr.enclos() + Vector2(0, 7 * 16); h.velocity = Vector2.ZERO
		if dt == 600:
			var loin = 0.0
			for x in tr.membres: loin = max(loin, x.global_position.distance_to(tr.enclos()) / 16.0)
			print("   jour, 10 s plus tard : le plus loin de l'enclos à ", snapped(loin, 0.1), " cases ; animations ", tr.membres.map(func(x): return x._sprite.animation))
			capture("moutons_jour")
			suivante(); return false
	# 2. Méfiants : le héros marche vers un mouton : il trottine plus loin.
	if etape == 2:
		if dt == 2:
			# le troupeau dans l'herbe, au sud de l'enclos
			tr._centre = tr.enclos() + Vector2(0, 5 * 16); tr._prochain_centre = 100.0
			for i in tr.membres.size(): tr.membres[i].global_position = tr._centre + tr.PLACES[i] * 1.4
			cible = tr.membres[1]
			h.position = cible.global_position + Vector2(-5 * 16, 0); h.velocity = Vector2.ZERO
		if dt == 5: Input.action_press("droite")
		if dt == 50:
			Input.action_release("droite")
			print("2. méfiance : il trottine ", cible.fuit_reste > -1.0, "  distance au héros ", snapped(cible.global_position.distance_to(h.global_position) / 16.0, 0.1), " cases")
			suivante(); return false
	# 3. Immobile avec des baies : le plus proche vient ; 3 baies → apprivoisé.
	if etape == 3:
		if dt == 2:
			e.ajouter_objet("baie", 6)
			h.velocity = Vector2.ZERO
			h.position = tr._plus_proche(h.global_position).global_position + Vector2(-4 * 16, 0)
		if dt == 600:
			cible = tr._plus_proche(h.global_position)
			print("3. le curieux est à ", snapped(cible.global_position.distance_to(h.global_position), 1), " px  disponible ", cible.disponible)
			Input.action_press("action")
		if dt == 603: Input.action_release("action")
		if dt == 640:
			print("   Action : baies ", e.quantite("baie"), "  confiance ", tr.confiance)
			cible.interagir(); cible.interagir()
			print("   2 baies de plus : confiance ", tr.confiance, "  suit ", tr._suivre_reste > 0.0)
			h.position += Vector2(0, 5 * 16)
		if dt == 900:
			print("   le troupeau suit : le plus loin à ", snapped(tr.membres.map(func(x): return x.global_position.distance_to(h.global_position)).max() / 16.0, 0.1), " cases du héros")
			suivante(); return false
	# 4. Tondre au couteau ; la recette laine → corde.
	if etape == 4:
		if dt == 2:
			e.mains["gauche"] = {}; e.mains["droite"] = {"id": "couteau", "quantite": 1}
			cible = tr.membres[0]
			var avant = e.quantite("laine")
			cible.interagir()
			print("4. tonte : laine ", avant, " → ", e.quantite("laine"), "  image ", cible._image, "  encore ? ", cible.a_de_la_laine())
			var agneau = null
			for x in tr.membres: if x.modele == "agneau": agneau = x
			print("   l'agneau se tond ? ", tr._peut_tondre(agneau) if agneau else "-")
			e.ajouter_objet("laine", 1)
			var rec = null
			for r in R.recettes_a_la_main(): if r.id == "corde_laine": rec = r
			print("   recette corde_laine : ", rec != null, "  faisable ", e.peut_fabriquer(rec) if rec else false)
			e.mains["droite"] = {}
		if dt == 10: suivante(); return false
	# 5. Frapper : la confiance baisse.
	if etape == 5:
		if dt == 2:
			tr.mouton_frappe(tr.membres[2])
			print("5. frappé : confiance ", tr.confiance)
		if dt == 5: suivante(); return false
	# 6. Nuit, sans feu : la meute vient ; 10 s de bêlements ; un mouton (l'agneau) est tué ; laine à terre.
	if etape == 6:
		if dt == 2:
			phase("nuit"); h.position = tr.enclos() + Vector2(-20 * 16, -6 * 16); h.velocity = Vector2.ZERO
			mt.etat = 2; mt._recharge = 0.0
			for i in mt.loups.size(): mt.loups[i].visible = true; mt.loups[i].global_position = tr.enclos() + Vector2(10 * 16 + i * 10, -4 * 16)
		if mt.etat == 10 and not vu_chasse:
			vu_chasse = true; print("6. la meute chasse (après ", dt, " images)  en danger ", tr.en_danger)
		if dt == 400: capture("moutons_loups")
		if dt == 900:
			var tas = 0
			for n in tr.get_parent().get_children(): if est(n, "baluchon.gd") and n.contenu[0].id == "laine": tas += 1
			print("   après : ", tr.membres.map(func(x): return x.modele), "  tas de laine ", tas, "  meute ", mt.NOMS[mt.etat], "  vulnérable encore ? ", tr.vulnerable())
			suivante(); return false
	# 7. Un feu allumé près de l'enclos : protégé. Alerte quand un loup est proche.
	if etape == 7:
		if dt == 2:
			tr._derniere_attaque = -100000.0
			var feu = z.poser("feu_de_camp", z.case_de(tr.enclos() + Vector2(0, 3 * 16)))
			feu.allume = true; feu.combustible = 100.0
			print("7. feu près de l'enclos : vulnérable ", tr.vulnerable())
			mt.etat = 9
			for i in mt.loups.size(): mt.loups[i].visible = true; mt.loups[i].global_position = tr.enclos() + Vector2(5 * 16, 0)
		if dt == 30:
			print("   loup à 5 cases : alerte ", tr._alerte > 0.0, "  bêle ", tr.membres.any(func(x): return x._bele_reste > 0.0))
			for l in mt.loups: l.visible = false
			suivante(); return false
	# 8. Naissance à l'aube ; sauvegarde.
	if etape == 8:
		if dt == 2:
			phase("aube")
			tr._naissance = T.total - 6 * T.duree_jour()
		if dt == 20:
			print("8. naissance : ", tr.membres.map(func(x): return x.modele))
			var donnees = tr.etat()
			tr.restaurer(JSON.parse_string(JSON.stringify(donnees)))
		if dt == 25:
			print("   sauvegarde → restauré : ", tr.membres.map(func(x): return x.modele), "  confiance ", tr.confiance, "  tondu ", not tr.membres[0].a_de_la_laine())
			quit()
	return false
