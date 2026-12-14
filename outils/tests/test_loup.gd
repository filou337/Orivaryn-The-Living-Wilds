extends SceneTree
var f := 0
var h; var e; var z; var T; var R; var mt
var etape := 0
var t0 := 0
var vus := []
var noms := ["DORT", "HURLE", "RODE", "SUIT", "GRONDE", "CHARGE", "RECUL", "ATTEND", "FUIT", "PARTIE"]
var vie0 := 0.0
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f; vus = []
func phase(nom):
	var j = R.val("temps", "jour_s"); var c = R.val("temps", "crepuscule_s"); var n = R.val("temps", "nuit_s")
	T.secondes = {"jour": 30.0, "crepuscule": j + 5.0, "nuit": j + c + 20.0}[nom]
func reset_meute():
	for l in mt.loups: l.visible = true
	mt.etat = 0; mt._morsures = 0; mt._coups = 0; mt._recharge = 0.0
	for i in mt.loups.size():
		mt.loups[i].global_position = mt._taniere + mt._decalage(i); mt.loups[i].modulate.a = 1.0
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		mt = get_first_node_in_group("meutes")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		print("meute : ", mt != null, "  loups ", mt.loups.size())
		# La marche en 6 images (fiche cycle_marche.md) : une position des yeux par image.
		var loup = mt.loups[0]
		var images: int = loup._sprite.sprite_frames.get_frame_count("marche")
		print("marche : ", images, " images, ", loup.YEUX.marche.size(), " positions des yeux")
		if images != 6 or loup.YEUX.marche.size() != images:
			push_error("SCRIPT ERROR (test) : la marche du loup doit avoir 6 images et autant de positions des yeux")
		suivante(); return false
	if mt == null: return false
	e.faim = 100.0; e.soif = 100.0
	if not mt.etat in vus: vus.append(mt.etat)
	# 1. Jour : ils dorment, invisibles. Crépuscule : ils hurlent (onde si le héros est à moins de 20 cases).
	if etape == 1:
		if dt == 2:
			phase("jour"); h.position = mt._taniere + Vector2(-12 * 16, -6 * 16)
		if dt == 20:
			print("1. jour : ", noms[mt.etat], "  visibles ", mt.loups.map(func(x): return x.visible))
			phase("crepuscule"); e.instinct = 0.0
		if dt == 120:
			print("   crépuscule : ", vus.map(func(x): return noms[x]), "  anim ", mt.loups[0]._sprite.animation, "  onde vue ", mt._onde_age >= 0.0 or e.instinct > 0.0)
			suivante(); return false
	# 2. Nuit : ils rôdent ; le héros à 7 cases : ils le suivent ; il approche : grognement puis charge, morsure.
	if etape == 2:
		if dt == 2:
			phase("nuit"); e.vie = e.vie_max; vie0 = e.vie
		if dt == 60:
			print("2. nuit : ", noms[mt.etat], "  anim ", mt.loups[0]._sprite.animation)
			h.position = mt._centre_meute() + Vector2(-7 * 16, 0)
		if dt == 90:
			print("   héros à 7 cases : ", noms[mt.etat])
			h.position = mt._plus_proche(h.global_position).global_position + Vector2(-3 * 16, 0)
		if dt == 100: capture("loup_gronde")
		if dt == 400:
			print("   états ", vus.map(func(x): return noms[x]), "  vie ", vie0, " → ", e.vie, "  morsures ", mt._morsures)
			suivante(); return false
	# 3. Frapper : 2 coups → ils fuient.
	if etape == 3:
		if dt == 2:
			reset_meute(); e.vie = e.vie_max; mt._suivre(); mt._recharge = 100.0
		if dt == 10:
			print("3. frappe (2 loups touchés du même coup) : ", mt.loup_frappe(mt.loups[0]), mt.loup_frappe(mt.loups[1]), " ", noms[mt.etat])
		if dt == 12:
			# vraie frappe du héros, bâton de base, un loup juste devant lui
			h.position = mt.loups[0].global_position + Vector2(-8, 0); h.velocity = Vector2.ZERO
			Input.action_press("frapper")
		if dt == 14: Input.action_release("frapper")
		if dt == 60:
			print("   2e coup (vraie frappe du héros) : ", noms[mt.etat], "  coups ", mt._coups)
		if dt == 200:
			print("   puis : ", vus.map(func(x): return noms[x]), "  visibles ", mt.loups.map(func(x): return x.visible))
			suivante(); return false
	# 4. Torche : ils attendent à distance (ATTEND), puis repartent (PARTIE) au bout de attente_abri_s.
	if etape == 4:
		if dt == 2:
			reset_meute(); phase("nuit"); e.vie = e.vie_max; mt._suivre()
			e.mains["gauche"] = {}; e.mains["droite"] = {}
			e.donner_torche_allumee()
			h.position = mt._plus_proche(mt._taniere).global_position + Vector2(-4 * 16, 0)
		if dt == 120:
			var d = mt._distance(h.global_position) / 16.0
			print("4. torche : ", noms[mt.etat], "  plus proche à ", snapped(d, 0.1), " cases  vie ", e.vie)
			capture("loup_torche")
			mt._minuteur = 0.0
		if dt == 125:
			print("   au bout de l'attente : ", noms[mt.etat])
			e.mains["gauche"] = {}; e.mains["droite"] = {}
			suivante(); return false
	# 5. Difficile : pas de grognement.
	if etape == 5:
		if dt == 2:
			reset_meute(); e.difficulte = "difficile"; phase("nuit"); e.vie = e.vie_max; mt._suivre()
			h.position = mt._plus_proche(h.global_position).global_position + Vector2(-3 * 16, 0)
		if dt == 60:
			print("5. difficile : ", vus.map(func(x): return noms[x]))
			e.difficulte = "moyen"
			suivante(); return false
	# 6. (retirée le 2026-12-14 : c'était Mitis qui faisait partir la meute)
	if etape == 6:
		suivante(); return false
	# 7. Facile, vie basse : ils ne mordent plus.
	if etape == 7:
		if dt == 2:
			reset_meute(); e.difficulte = "facile"; phase("nuit"); e.vie = 15.0; mt._suivre()
			h.position = mt._plus_proche(h.global_position).global_position + Vector2(-3 * 16, 0)
		if dt % 20 == 0: print("   ", dt, " ", noms[mt.etat], " ", T.phase, " d ", mt._distance(h.global_position) / 16.0)
		if dt == 120:
			print("7. facile, vie 15 : ", vus.map(func(x): return noms[x]), "  vie ", e.vie)
			quit()
	return false
