extends SceneTree
## Le poids des coups : frapper un mouton (recul, arrêt sur image, flash, poils) ; le héros touché (sonné,
## chute de l'ours, invulnérable, bord rouge) ; la roulade ne coupe pas l'invulnérabilité ; paramètres.
var f := 0
var h; var e; var I; var P
var etape := 0
var t0 := 0
var mouton
var pos0
var vus_arret := false
var flash_max := 0.0
var images := []
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); I = root.get_node("Impact"); P = root.get_node("Parametres")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		root.get_node("Temps").secondes = 100.0
		for m in get_nodes_in_group("moutons"): if mouton == null: mouton = m
		suivante(); return false
	# 1. Frapper un mouton.
	if etape == 1:
		if dt == 1:
			mouton.troupeau.set_process(false)
			h.position = mouton.global_position + Vector2(-14, 0); h.velocity = Vector2.ZERO; h.regard = "cote"
			h._sprite_jour.flip_h = false
		if dt == 3:
			pos0 = mouton.global_position
			Input.action_press("frapper")
		if dt == 5: Input.action_release("frapper")
		if Engine.time_scale == 0.0: vus_arret = true
		var spr = mouton.get_children().filter(func(c): return c is AnimatedSprite2D)
		if spr.size() and spr[0].material: flash_max = maxf(flash_max, spr[0].material.get_shader_parameter("flash"))
		if dt > 3 and dt < 40 and get_nodes_in_group("x").size() == 0 and vus_arret and not images.has("frappe"):
			images.append("frappe"); capture("impact_mouton")
		if dt == 60:
			print("1. mouton : arrêt sur image ", vus_arret, "  temps ", Engine.time_scale, "  recul ", snapped(mouton.global_position.distance_to(pos0), 0.1), " px  flash max ", flash_max, "  morceaux ", h.get_parent().get_children().filter(func(c): return c is Morceaux).size())
			mouton.troupeau.set_process(true)
			suivante(); return false
	# 2. Touché par l'ours (tombe) : allongé, invulnérable, puis il se relève.
	if etape == 2:
		if dt == 1:
			h.position = Vector2(10 * 16 + 8, 11 * 16 + 14); h.velocity = Vector2.ZERO; h.regard = "bas"
			e.vie = e.vie_max
			print("2. coup de l'ours : compte ", h.recevoir_coup(20, Vector2.RIGHT, 32, true), "  vie ", e.vie, "  second coup aussitôt : ", h.recevoir_coup(20, Vector2.RIGHT, 32, true))
		if dt == 8: capture("impact_bord_rouge")
		if dt == 30:
			print("   à 0,5 s : animation ", h._sprite_jour.animation, " image ", h._sprite_jour.frame, "  sonné ", snapped(h._sonne_reste, 0.01), "  temps ", Engine.time_scale)
			capture("impact_au_sol")
			Input.action_press("droite")
		if dt == 50: print("   essaie de marcher, à terre : vitesse ", h.velocity.length())
		if dt == 75:
			print("   à 1,25 s : animation ", h._sprite_jour.animation, "  sonné ", snapped(h._sonne_reste, 0.01), "  invulnérable ", e.invulnerable)
		if dt == 90: print("   à 1,5 s : il marche ", h.velocity.length() > 1.0)
		if dt == 140:
			Input.action_release("droite")
			print("   à 2,3 s : invulnérable ", e.invulnerable, "  nouveau coup compte ", h.recevoir_coup(5, Vector2.LEFT, 12, false), "  sonné ", snapped(h._sonne_reste, 0.01), "  au sol ", h._au_sol)
		if dt == 200: suivante(); return false
	# 3. Touché puis roulade aussitôt : la fin de la roulade ne coupe pas l'invulnérabilité.
	if etape == 3:
		if dt == 1:
			h.recevoir_coup(5, Vector2.LEFT, 12, false)
			h._invuln_reste = 1.5
		if dt == 2:
			h._sonne_reste = 0.0; h._projection_reste = 0.0
			h._roulade_recharge = 0.0
			Input.action_press("dash")
		if dt == 4: Input.action_release("dash")
		if dt == 45: print("3. après la roulade (0,75 s) : roulade finie ", h._roulade_reste <= 0.0, "  invulnérable ", e.invulnerable)
		if dt == 110:
			print("   à 1,8 s : invulnérable ", e.invulnerable)
			suivante(); return false
	# 4. Paramètres : tremblement coupé → pas de décalage ; volume coupé.
	if etape == 4:
		if dt == 1:
			I.trembler(3, 0.5)
			print("4. tremblement oui : décalage max ", range(20).map(func(_i): return I.decalage().length()).max())
			P.valeurs["tremblement"] = false
			print("   tremblement non : décalage max ", range(20).map(func(_i): return I.decalage().length()).max())
			P.valeurs["tremblement"] = true
			print("   textes volume : ", root.get_node("Sons") != null, "  temps ", Engine.time_scale)
		if dt == 5:
			quit()
	return false
