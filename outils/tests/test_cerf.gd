extends SceneTree
var f := 0
var h; var e; var z; var T; var R; var hd
var etape := 0
var t0 := 0
var vus := []
var noms := ["CALME", "ALERTE", "PIED", "FUITE", "PARTIE"]
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f; vus = []
func crepuscule():
	T.secondes = R.val("temps", "jour_s") + 5.0
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		hd = get_first_node_in_group("hardes")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "facile"
		crepuscule()
		print("harde : ", hd != null, "  membres ", hd.membres.map(func(x): return x.modele))
		# La marche en 6 images, pour le cerf et la biche (fiche cycle_marche.md).
		for m in hd.membres:
			var images: int = m._sprite.sprite_frames.get_frame_count("marche")
			print("marche du ", m.modele, " : ", images, " images")
			if images != 6: push_error("SCRIPT ERROR (test) : la marche du cerf doit avoir 6 images")
		suivante(); return false
	if hd == null: return false
	e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max
	if not hd.etat in vus: vus.append(hd.etat)
	# 1. Le héros arrive en marchant depuis 10 cases ; il s'arrête dès l'alerte : la harde se calme.
	if etape == 1:
		if dt == 2:
			crepuscule()
			h.position = hd.membres[0].position + Vector2(-8 * 16, 0); h.velocity = Vector2.ZERO
			Input.action_press("droite")
		if dt > 2 and hd.etat == 1 and Input.is_action_pressed("droite"):
			Input.action_release("droite")
			print("1. alerte à ", snapped(hd._distance(h.global_position) / 16.0, 0.1), " cases (≈ 6, en marchant)")
			capture("cerf_alerte")
		if dt == 300:
			print("   arrêté 4 s : états ", vus.map(func(x): return noms[x]), "  maintenant ", noms[hd.etat])
			suivante(); return false
	# 2. Il repart vers eux : alerte, coup de pied, fuite, ils disparaissent.
	if etape == 2:
		if dt == 2: Input.action_press("droite")
		if hd.etat == 2 and dt < 400 and Input.is_action_pressed("droite"):
			print("2. coup de pied à ", snapped(hd._distance(h.global_position) / 16.0, 0.1), " cases")
		if hd.etat == 3 and Input.is_action_pressed("droite"):
			Input.action_release("droite")
		if dt == 230: capture("cerf_fuite")
		if dt == 400:
			Input.action_release("droite")
			print("   états ", vus.map(func(x): return noms[x]), "  visibles ", hd.membres.map(func(x): return x.visible))
			suivante(); return false
	# 3. Retour : le héros loin, le minuteur fini → ils reviennent à leur place.
	if etape == 3:
		if dt == 2:
			h.position = hd._maison + Vector2(-15 * 16, -8 * 16)
			hd._minuteur = 0.0
		if dt == 10:
			print("3. retour : ", noms[hd.etat], "  visibles ", hd.membres.map(func(x): return x.visible), "  à la maison ", hd.membres[0].position.distance_to(hd._maison) < 1.0)
			suivante(); return false
	# 4. Au calme, au crépuscule, un cerf qui fait quelques pas joue « marche » (il ne glisse plus en « repos »).
	if etape == 4:
		if dt == 2:
			crepuscule()
			hd._pas_restants[hd.membres[0]] = [Vector2.RIGHT, 1.0]
		if dt == 20:
			var anim: String = hd.membres[0]._sprite.animation
			print("4. quelques pas au calme : ", noms[hd.etat], "  animation ", anim)
			if anim != "marche": push_error("SCRIPT ERROR (test) : le cerf qui avance doit jouer « marche »")
			suivante(); return false
	# 5. Plein jour : couchés. Empreintes de sabots sur le chemin.
	if etape == 5:
		if dt == 2:
			T.secondes = 30.0
			print("5. revenue : ", noms[hd.etat])
		if dt == 30:
			print("   plein jour : animations ", hd.membres.map(func(x): return x._sprite.animation))
			h.position = hd.membres[0].position + Vector2(0, 40)
			var traces = get_first_node_in_group("traces")
			var avant: int = traces._traces.size()
			var c = hd.membres[0]
			c.position = Vector2(6 * 16 + 8, 14 * 16 + 8)   # sur le chemin (colonne 6)
			for i in 20: c.avancer(Vector2.DOWN, 4.0)
			print("   sabots sur le chemin : ", traces._traces.size() - avant, " empreintes  sorte ", traces._traces.back().get("sorte") if traces._traces.size() > avant else "-")
			c.position = hd._place(0)
		if dt == 34:
			capture("cerf_couche")
			quit()
	return false
