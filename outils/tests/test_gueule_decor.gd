extends SceneTree
## Teste le décor et l'obscurité de la Gueule (fiche docs/fiches/gueule.md, étape 2) : le halo du héros sous terre
## (et pas dehors), les lucioles (10 nuées ; elles restent allumées quand on marche, s'éteignent quand on frappe ou
## qu'on court à moins de 3 cases, se rallument 5 s après), les bassins qui luisent, les stalagmites qui bloquent,
## la lumière de l'ouverture (jour et nuit). Captures : gueule_entree_jour, gueule_entree_nuit, gueule_bassins,
## gueule_torche.
var f := 0
var t0 := 0
var etape := 0
var e; var T
var echecs := 0
var nuee = null

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func suivante():
	etape += 1; t0 = f

func zone(): return current_scene._zone
func heros(): return get_first_node_in_group("heros")
func classe(n) -> String:
	return n.get_script().get_global_name() if n.get_script() else ""
func compter(nom_classe: String) -> int:
	return zone()._monde.get_children().filter(func(n): return classe(n) == nom_classe).size() \
		+ zone().couche_sol().get_children().filter(func(n): return classe(n) == nom_classe).size()
func poser(p: Vector2) -> void:
	heros().position = p; heros().velocity = Vector2.ZERO

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 2:   # une partie neuve
		var S = load("res://scripts/monde/sauvegarde.gd")
		S.effacer(); S.effacer_reprise()
		root.get_node("EtatJoueur").reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		return false
	if f == 6:
		e = root.get_node("EtatJoueur"); T = root.get_node("Temps")
		e.faim = 100.0; e.soif = 100.0
		T.secondes = 30.0   # plein jour
		suivante()
		return false
	# 1. Dehors : pas de halo ; puis on descend dans la Gueule.
	if etape == 1:
		if dt == 3:
			verifier("dehors : pas de halo autour du héros", not heros()._halo_grotte.enabled)
			verifier("dehors : ni lucioles ni stalagmites", compter("Lucioles") == 0 and compter("Stalagmite") == 0)
			current_scene._changer_zone("gueule", "entree")
		if dt == 8:
			var z = zone()
			verifier("dans la Gueule", z.nom == "gueule" and T.sous_terre)
			verifier("sous terre : le halo autour du héros", heros()._halo_grotte.enabled)
			verifier("presque noir sous terre", current_scene._lumiere.color.v < 0.1)
			verifier("10 nuées de lucioles", compter("Lucioles") == 10)
			verifier("2 bassins qui luisent", compter("BassinLuisant") == 2)
			verifier("13 stalagmites", compter("Stalagmite") == 13)
			var luisants = z.couche_sol().get_children().filter(func(n): return classe(n) == "BassinLuisant")
			verifier("le grand bassin luit en entier (19 cases d'eau)", luisants.any(func(b): return b.cases.size() == 19))
			verifier("le sol est coupé en morceaux (24)", z.get_children().filter(func(n): return classe(n) == "SolGrotte")[0].get_child_count() == 24)
			# une stalagmite bloque sa case
			var st = z._monde.get_children().filter(func(n): return classe(n) == "Stalagmite")[0]
			verifier("une stalagmite bloque sa case", not z.est_praticable(st.position))
		if dt == 20:
			capture("gueule_entree_jour")
			var lumiere = zone()._monde.get_children().filter(func(n): return classe(n) == "EntreeGrotte")[0]._lumiere
			set_meta("energie_jour", lumiere.energy)
			var R = root.get_node("Reglages")
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + R.val("temps", "nuit_s") / 2.0   # pleine nuit
		if dt == 30:
			var lumiere = zone()._monde.get_children().filter(func(n): return classe(n) == "EntreeGrotte")[0]._lumiere
			verifier("la nuit, le jour de l'ouverture est plus faible", T.facteur_nuit > 0.9 and lumiere.energy < get_meta("energie_jour"))
			capture("gueule_entree_nuit")
			T.secondes = 30.0
			suivante()
	# 2. Les lucioles : marcher à côté ne les effraie pas ; frapper les éteint ; 5 s de calme les rallument.
	elif etape == 2:
		if dt == 1:
			for n in get_nodes_in_group("lucioles"):
				if n.position.distance_to(Vector2(33 * 16 + 8, 17 * 16 + 14)) < 4.0:
					nuee = n
			verifier("la nuée au bord du grand bassin", nuee != null)
			poser(nuee.position + Vector2(-24, 0))
			Input.action_press("bas")
		if dt == 20:
			Input.action_release("bas")
		if dt == 30:
			verifier("marcher près d'elles : elles restent allumées", nuee.eclat == 1.0)
			capture("gueule_bassins")
			poser(nuee.position + Vector2(-20, 0)); heros().regard = "bas"
			Input.action_press("frapper")
		if dt == 32:
			Input.action_release("frapper")
		if dt == 80:
			verifier("un coup à moins de 3 cases : elles s'éteignent", nuee.eclat == 0.0 and not nuee._lumiere.enabled)
		if dt == 300:
			verifier("au bout de 4 s de calme : toujours éteintes", nuee.eclat == 0.0)
		if dt == 400:
			verifier("5 s de calme : elles se sont rallumées", nuee.eclat == 1.0)
			# frapper loin (5 cases) ne les dérange pas
			poser(nuee.position + Vector2(-80, 0))
			Input.action_press("frapper")
		if dt == 402:
			Input.action_release("frapper")
		if dt == 440:
			verifier("un coup à 5 cases : elles restent allumées", nuee.eclat == 1.0)
			# courir près d'elles
			poser(nuee.position + Vector2(-40, 6))
			Input.action_press("courir"); Input.action_press("droite")
		if dt == 470:
			Input.action_release("courir"); Input.action_release("droite")
			verifier("courir près d'elles : elles s'éteignent", nuee.eclat < 1.0)
			suivante()
	# 3. La torche dans le noir (capture), puis fin.
	elif etape == 3:
		if dt == 1:
			e.donner_torche_allumee()
			poser(zone().pied_de(Vector2i(8, 20)))
		if dt == 30:
			capture("gueule_torche")
			print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
			quit(1 if echecs else 0)
	return false
