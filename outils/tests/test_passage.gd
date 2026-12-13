extends SceneTree
## Teste le passage surface ↔ grotte (fiche docs/fiches/passage_grotte.md) : entrer dans la Gueule en marchant dans
## l'ouverture (fondu, le sac et la torche suivent), ressortir (un feu laissé allumé a brûlé pendant ce temps),
## la sauvegarde garde les deux zones, relancer dans la grotte, mourir dans la grotte et réapparaître au feu de la
## surface (baluchon laissé dans la grotte), la reprise dans la grotte, et une ancienne sauvegarde (version 1).
var f := 0
var t0 := 0
var etape := 0
var S; var e; var T
var echecs := 0
var feu_id := ""
var place := Vector2.ZERO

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
## Le nom de classe d'un nœud (le test ne peut pas citer les classes du jeu : elles ne sont pas encore connues
## quand il est compilé).
func classe(n) -> String:
	return n.get_script().get_global_name() if n.get_script() else ""
func heros(): return get_first_node_in_group("heros")

## Le héros s'éloigne de l'entrée (2 cases, du côté de la zone), puis marche dans l'ouverture.
func entrer(dt: int, debut: int) -> void:
	var z = zone()
	var vers := Vector2(0, -1 if z.sous_terre() else 1)
	if dt == debut:
		heros().position = z.pied_de(z._case_entree) + vers * 32
	if dt == debut + 2:
		heros().position = z.pied_de(z._case_entree)

## Marcher pour de vrai, avec les touches : s'éloigner de 2 cases de l'entrée, puis aller dans l'ouverture.
var marche := ""
func marcher(dt: int, debut: int) -> void:
	var z = zone(); var h = heros()
	var loin := "haut" if z.sous_terre() else "bas"
	var vers := "bas" if z.sous_terre() else "haut"
	if dt == debut:
		marche = "eloigne"; Input.action_press(loin)
	elif marche == "eloigne" and h.position.distance_to(z.pied_de(z._case_entree)) > 32.0:
		Input.action_release(loin); Input.action_press(vers); marche = "entre"
	elif marche == "entre" and current_scene._en_passage:
		Input.action_release(vers); marche = "fait"

## Toutes les cases de sol de la carte se rejoignent à pied depuis l'ouverture (la roche, l'eau, les stalagmites, les
## rochers et le silex bloquent ; on voit les rochers sans passer à travers).
func cases_isolees(z) -> int:
	var depart: Vector2i = z._case_entree
	var vu := {depart: true}
	var pile := [depart]
	while not pile.is_empty():
		var c: Vector2i = pile.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.y < 0 or n.y >= z.carte.size() or n.x < 0 or n.x >= z.largeur() or vu.has(n):
				continue
			var l: String = z.carte[n.y][n.x]
			if l in ["#", "~", "i", "I"]:   # roche, eau, stalagmites
				continue
			vu[n] = true
			if not l in ["R", "X"]:
				pile.append(n)
	var isolees := 0
	for y in z.carte.size():
		for x in z.largeur():
			if z.carte[y][x] in [".", "c", "*", "%"] and not vu.has(Vector2i(x, y)):
				isolees += 1
	return isolees

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 2:   # une partie neuve
		S = load("res://scripts/monde/sauvegarde.gd")
		S.effacer(); S.effacer_reprise()
		root.get_node("EtatJoueur").reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		return false
	if f == 6:
		e = root.get_node("EtatJoueur"); T = root.get_node("Temps")
		e.difficulte = "moyen"; e.faim = 100.0; e.soif = 100.0
		verifier("départ dans la Lisière", zone().nom == "lisiere" and not T.sous_terre)
		verifier("la Lisière a une entrée", zone()._case_entree.x >= 0)
		e.ajouter_objet("bois", 4)
		e.donner_torche_allumee()
		# un feu allumé à la surface, dernier feu
		var feu = null
		for x in get_nodes_in_group("feux"):
			if feu == null or x.position.distance_to(heros().position) < feu.position.distance_to(heros().position): feu = x
		feu.allume = true; feu.combustible = 300.0; feu._mettre_a_jour_aspect()
		feu_id = feu.identifiant
		e.dernier_feu = feu_id; e.zone_feu = "lisiere"
		zone().sauvegarder()
		suivante()
		return false
	# 1. Entrer dans la Gueule.
	if etape == 1:
		entrer(dt, 2)
		if dt == 20:
			verifier("pendant le fondu : la zone est figée", zone().process_mode == Node.PROCESS_MODE_DISABLED)
		if dt == 90:
			var z = zone()
			verifier("dans la Gueule", z.nom == "gueule" and T.sous_terre)
			verifier("une seule zone dans la scène", current_scene.get_children().filter(func(n): return classe(n) == "Zone").size() == 1)
			verifier("arrivé devant l'ouverture", heros().position == z.point_d_arrivee())
			verifier("le sac a suivi (4 bois)", e.quantite("bois") == 4)
			verifier("la torche allumée a suivi", e.main_torche_allumee() != "")
			verifier("pas de feu de la surface sous terre", get_nodes_in_group("feux").is_empty())
			verifier("pas d'oiseaux sous terre", z._monde.get_children().filter(func(n): return classe(n) == "GroupeOiseaux").is_empty())
			verifier("le monde n'est plus figé", z.process_mode == Node.PROCESS_MODE_INHERIT)
			capture("passage_gueule")
			suivante()
	# 2. Rester sur l'arrivée ne refait pas le passage ; puis 100 s passent ; on ressort.
	elif etape == 2:
		if dt == 10:
			heros().position = zone().pied_de(zone()._case_entree)   # pas encore éloigné : rien
		if dt == 40:
			verifier("sans s'éloigner d'abord, pas de passage", zone().nom == "gueule" and not current_scene._en_passage)
			verifier("toute la Gueule se rejoint à pied depuis l'ouverture", cases_isolees(zone()) == 0)
			# un coup de pioche sur un rocher de la grotte (rien ne doit casser après un changement de zone)
			var rocher = null
			for r in get_nodes_in_group("frappables"):
				if classe(r) == "Rocher" and r.sorte == "moyen" and (rocher == null or r.position.distance_to(heros().position) < rocher.position.distance_to(heros().position)):
					rocher = r
			verifier("des rochers dans la Gueule", rocher != null)
			e.mains = {"gauche": {}, "droite": {"id": "pioche", "quantite": 1}}
			heros().position = rocher.position + Vector2(0, 10); heros().velocity = Vector2.ZERO; heros().regard = "haut"
			set_meta("rocher", rocher)
		if dt == 45: Input.action_press("frapper")
		if dt == 47: Input.action_release("frapper")
		if dt == 90:
			verifier("un coup de pioche dans la Gueule", get_meta("rocher")._coups == 1)
			e.mains = {"gauche": {}, "droite": {}}
			e.donner_torche_allumee()
			heros().position = zone().point_d_arrivee(); heros().velocity = Vector2.ZERO
			T.total += 100.0
			suivante()
	elif etape == 3:
		marcher(dt, 2)   # pour de vrai : les touches haut, puis bas
		if dt == 240:
			verifier("ressorti à pied (touches) dans la Lisière", zone().nom == "lisiere" and not T.sous_terre)
			verifier("arrivé sous l'entrée", heros().position == zone().point_d_arrivee())
			var feu = null
			for x in get_nodes_in_group("feux"):
				if x.identifiant == feu_id: feu = x
			verifier("le feu a brûlé pendant l'absence (≈ 300 − 100 − quelques s)", feu != null and feu.allume and feu.combustible < 200.0 and feu.combustible > 180.0)
			verifier("l'état de la Gueule est gardé en mémoire", S.zones.has("gueule"))
			capture("passage_lisiere")
			zone().sauvegarder()
			var d: Dictionary = S.lire()
			verifier("la sauvegarde est en version 2, avec les deux zones", d.get("version") == 2 and d.zones.has("lisiere") and d.zones.has("gueule"))
			verifier("lire_zone lit la Lisière", S.lire_zone().get("feux", {}).has(feu_id))
			suivante()
	# 3. Retour dans la Gueule : on y pose un feu, dernier feu ; on relance : on repart de ce feu, dans la Gueule.
	elif etape == 4:
		marcher(dt, 2)   # pour de vrai : les touches bas, puis haut
		if dt == 240:
			var z = zone()
			verifier("entré à pied (touches) dans la Gueule", z.nom == "gueule")
			var case = z.case_de(z.point_d_arrivee()) + Vector2i(2, -1)
			verifier("on peut poser un feu dans la Gueule (case libre)", z.case_libre(case))
			var feu = z.poser("feu_de_camp", case)
			feu.allume = true; feu.combustible = 300.0; feu._mettre_a_jour_aspect()
			e.dernier_feu = feu.identifiant; e.zone_feu = "gueule"
			z.sauvegarder()
			verifier("sauvegarde : le héros est dans la Gueule", S.lire().get("zone_actuelle") == "gueule")
			e.reinitialiser()
			change_scene_to_file("res://scenes/main.tscn")
			suivante()
	elif etape == 5 and dt == 15:
		var z = zone()
		verifier("relance : dans la Gueule", z.nom == "gueule" and T.sous_terre)
		verifier("relance : au feu de la Gueule", heros().position == z.point_de_reapparition() and get_nodes_in_group("feux").size() == 1)
		verifier("relance : le sac est revenu (4 bois)", e.quantite("bois") == 4)
		# 4. Mourir dans la Gueule avec le dernier feu à la surface.
		e.dernier_feu = feu_id; e.zone_feu = "lisiere"
		e.vie = 0.0; e.faim = 0.0; e.soif = 0.0   # faim et soif vides : la vie ne remonte pas avant la mort
		suivante()
	elif etape == 6 and dt == 200:
		verifier("après la mort : dans la Lisière", zone().nom == "lisiere")
		var feu = null
		for x in get_nodes_in_group("feux"):
			if x.identifiant == feu_id: feu = x
		verifier("après la mort : au feu de la surface", feu != null and heros().position == feu.position + Vector2(0, 14))
		verifier("le baluchon est resté dans la Gueule", S.zones.get("gueule", {}).get("baluchon") != null)
		verifier("pas de baluchon à la surface", get_nodes_in_group("interactifs").filter(func(n): return classe(n) == "Baluchon").is_empty())
		suivante()
	# 5. La reprise dans la Gueule : on reprend sur place, dans la grotte.
	elif etape == 7:
		entrer(dt, 2)
		if dt == 90:
			heros().position += Vector2(0, -24)
			place = heros().position
			current_scene.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			verifier("reprise : écrite dans la Gueule", S.lire(S.CHEMIN_REPRISE).get("zone_actuelle") == "gueule")
			e.reinitialiser()
			change_scene_to_file("res://scenes/main.tscn")
			suivante()
	elif etape == 8 and dt == 15:
		verifier("reprise : relancé dans la Gueule, sur place", zone().nom == "gueule" and heros().position == place)
		verifier("reprise : le baluchon est là", get_nodes_in_group("interactifs").filter(func(n): return classe(n) == "Baluchon").size() == 1)
		# 6. Une ancienne sauvegarde (version 1, une seule zone) : elle se relit comme la Lisière.
		S.effacer_reprise()
		S.ecrire({"version": 1, "joueur": {"vie": 80.0, "dernier_feu": feu_id}, "temps": {"secondes": 10.0, "total": 500.0},
			"feux": {feu_id: {"allume": true, "combustible": 400.0}}})
		e.reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		suivante()
	elif etape == 9 and dt == 15:
		var feu = null
		for x in get_nodes_in_group("feux"):
			if x.identifiant == feu_id: feu = x
		verifier("version 1 : relue comme la Lisière", zone().nom == "lisiere" and not T.sous_terre)
		verifier("version 1 : le feu et la vie", feu != null and feu.allume and absf(e.vie - 80.0) < 1.0)
		verifier("version 1 : au feu", feu != null and heros().position == feu.position + Vector2(0, 14))
		S.nouvelle_partie(self)
		verifier("nouvelle partie : plus de zones en mémoire", S.zones.is_empty())
		suivante()
	elif etape == 10 and dt == 5:
		print("Terminé : %d échec(s)" % echecs)
		quit(1 if echecs > 0 else 0)
	return false
