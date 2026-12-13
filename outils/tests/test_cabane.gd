extends SceneTree
## La cabane (fiche docs/fiches/cabane.md) : poser le plan, déposer, construire à la hache ; un feu sur le plancher
## (plus long, et il empêche les murs) ; les murs bloquent ; entrer, à l'abri des bêtes ; le coffre ; dormir ;
## la cheminée (feu, fumée) ; Mitis qui gratte aux murs (pas avec le feu) ; sortir ; réapparaître à la porte, y
## compris après une mort dedans ; sauvegarde ; démonter à la pioche.
var f := 0
var h; var e; var z; var T; var R; var m; var meute; var panneau
var etape := 0
var t0 := 0
var c; var cab; var feu; var gratte_vu := false; var proche_min := INF
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func suivante():
	etape += 1; t0 = f
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func donner(objets: Dictionary):
	for id in objets: e.ajouter_objet(id, objets[id])
func tenir(id):
	e.mains = {"gauche": {}, "droite": {"id": id, "quantite": 1} if id != "" else {}}
func a_la_porte():
	h.position = cab.porte(); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
func _process(_d) -> bool:
	f += 1
	if f < 5: return false
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		m = get_first_node_in_group("mitis"); meute = get_first_node_in_group("meutes"); panneau = get_first_node_in_group("panneau_cabane")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.difficulte = "moyen"
		T.secondes = 300.0
		vider(); tenir("")
		suivante(); return false
	if etape != 8 and m:
		m.global_position = Vector2(600, 40); m.visible = false
	if etape != 10:
		e.faim = maxf(e.faim, 50.0); e.soif = maxf(e.soif, 50.0)
	# 1. Le plan : fabriqué ? posé devant le héros (3 × 3 cases libres).
	if etape == 1:
		if dt == 1:
			var r = R.recettes.filter(func(x): return x.id == "plan_cabane")
			print("1. recette du plan : ", r[0].ingredients if r.size() else "ABSENTE")
			var c0 = z.case_de(h.position)
			c = null
			for rayon in range(2, 14):
				for dy in range(-rayon, rayon + 1):
					for dx in range(-rayon, rayon + 1):
						if c == null and z.peut_poser_cabane(c0 + Vector2i(dx, dy)): c = c0 + Vector2i(dx, dy)
			print("   place trouvée ", c)
			h.position = z.pied_de(c) + Vector2(0, 16); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
			e.ajouter_objet("plan_cabane", 1)
			h.commencer_pose("plan_cabane")
			print("   case visée ", h.case_de_cabane(), " (attendue ", c, ")")
		if dt == 3: Input.action_press("action")
		if dt == 5: Input.action_release("action")
		if dt == 10:
			cab = z.cabane
			print("   posée : ", cab != null, "  plan au sac ", e.quantite("plan_cabane"), "  étape ", cab.etape if cab else -1)
			print("   on ne pose rien dessus : ", not z.case_libre(c + Vector2i(1, -1)), "  on marche dessus : ", z.est_praticable(z.pied_de(c + Vector2i(0, -1))))
			print("   un 2e plan : ", z.peut_poser_cabane(c + Vector2i(6, 0)), " (false attendu)")
			suivante(); return false
	# 2. Déposer (appui court) puis construire le sol (hache, tenir 6 s).
	if etape == 2:
		if dt == 1:
			donner({"planche": 3, "pierre": 4}); tenir("hache"); a_la_porte()
		if dt == 30: Input.action_press("action")
		if dt == 33: Input.action_release("action")
		if dt == 40:
			print("2. déposé : ", cab.depose, "  manque ", cab.manque(false))
			donner({"planche": 3})
		if dt == 60: Input.action_press("action")
		if dt == 60 + 6 * 60 + 20:
			Input.action_release("action")
			print("   tenu 6 s, la hache en main : étape ", cab.etape, " (1)  déposé ", cab.depose, "  planches au sac ", e.quantite("planche"))
			suivante(); return false
	# 3. Un feu sur le plancher : plus long ; il empêche les murs. Charpente, puis murs.
	if etape == 3:
		if dt == 1:
			var cf = c + Vector2i(1, -1)
			print("3. feu sur le plancher possible : ", z.plancher_libre(cf), "  sur la case de la porte : ", z.plancher_libre(c))
			feu = z.poser("feu_de_camp", cf)
			var normal = R.val("feu", "duree_jours") * T.duree_jour()
			print("   durée ", feu._duree() / normal, " × (2 attendu)")
			donner({"bois": 8, "corde": 4}); cab.construire()
			print("   charpente : étape ", cab.etape)
			donner({"planche": 12, "colle": 2}); cab.construire()
			print("   murs avec le feu dessus : étape ", cab.etape, " (2 : refusé)")
			z.retirer_pose(feu); feu = null
		if dt == 3:
			cab.construire()
			print("   murs sans le feu : étape ", cab.etape, " (3)  bloque ", cab.bloque(), "  praticable ", z.est_praticable(cab.centre()))
			var avant = cab.position + Vector2(0, 30); var derriere = cab.position + Vector2(0, -70)
			var chemin = z.chemin_mitis(avant, derriere)
			var traverse = false
			for pt in chemin:
				if cab.couvre(z.case_de(pt)): traverse = true
			print("   chemin de Mitis : ", chemin.size(), " points, traverse la cabane : ", traverse)
			# Le héros ne passe pas à travers : il marche vers le haut, depuis devant.
			h.position = cab.position + Vector2(-8, 12); h.velocity = Vector2.ZERO
			Input.action_press("haut")
		if dt == 60:
			Input.action_release("haut")
			print("   le héros bute contre le mur : y ", snapped(h.position.y - cab.position.y, 0.1), " (≥ 0 attendu)")
			print("   entrer avant le toit : ", cab.finie())
			donner({"ecorce": 10, "fibres": 6, "planche": 4}); cab.construire()
			print("   toit : étape ", cab.etape, "  finie ", cab.finie())
			suivante(); return false
	# 4. Entrer (appui court, sans outil) : caché, à l'abri des bêtes.
	if etape == 4:
		if dt == 1: tenir(""); a_la_porte()
		if dt == 3: Input.action_press("action")
		if dt == 5: Input.action_release("action")
		if dt == 10:
			print("4. dedans ", h.dans_cabane(), "  sprites visibles ", h._sprite_jour.visible, "  panneau ", panneau.ouvert, "  boutons ", panneau._boutons())
			print("   Mitis peut attaquer ", m._peut_attaquer(h), "  l'entend ", m._entend(h), "  la meute : à l'abri ", meute._a_l_abri(h))
			# Le bouton choisi n'a pas été pressé par l'appui qui a fait entrer.
			print("   toujours dedans (l'appui d'entrée ne compte pas) ", h.dans_cabane())
			suivante(); return false
	# 5. Le coffre : une pile du sac vers le coffre, et retour ; une torche garde ce qui lui reste.
	if etape == 5:
		if dt == 1:
			vider(); donner({"bois": 5, "pierre": 3})
			e.ajouter_place({"id": "torche", "quantite": 1, "allumee": false, "reste": 42.0})
			panneau._appuyer("Coffre")
			print("5. coffre ouvert ", panneau._coffre, "  places ", cab.coffre.size())
			var i_bois = -1; var i_torche = -1
			for i in 8:
				if not e.sac[i].is_empty() and e.sac[i].id == "bois": i_bois = i
				if not e.sac[i].is_empty() and e.sac[i].id == "torche": i_torche = i
			panneau._deplacer(i_bois); panneau._deplacer(i_torche)
			print("   bois au sac ", e.quantite("bois"), "  au coffre ", cab.coffre.filter(func(p): return not p.is_empty()).map(func(p): return [p.id, p.quantite, p.get("reste", "-")]))
			donner({"bois": 3}); var j = -1
			for i in 8:
				if not e.sac[i].is_empty() and e.sac[i].id == "bois": j = i
			panneau._deplacer(j)
			print("   3 bois de plus : même pile ", cab.coffre.filter(func(p): return not p.is_empty() and p.id == "bois").map(func(p): return p.quantite))
			panneau._deplacer(8)
			print("   reprise : bois au sac ", e.quantite("bois"))
			# Le clavier : Action sur une place la déplace ; bas, bas : « Retour ».
			panneau._place = 0
		if dt == 5:
			Input.action_press("bas")
		if dt == 6: Input.action_release("bas")
		if dt == 7: Input.action_press("bas")
		if dt == 8: Input.action_release("bas")
		if dt == 10:
			print("   clavier : place ", panneau._place, " (24 : Retour)")
			Input.action_press("action")
		if dt == 12:
			Input.action_release("action")
			print("   Retour : coffre ouvert ", panneau._coffre)
			suivante(); return false
	# 6. Dormir la nuit : réveil à l'aube, faim et soif −15, vie +30, sauvegarde.
	if etape == 6:
		if dt == 1:
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + 30.0
		if dt == 3:
			print("6. nuit ", T.phase, "  boutons ", panneau._boutons())
			e.faim = 80.0; e.soif = 70.0; e.vie = 40.0
			panneau._appuyer("Dormir")
		if dt == 240:
			print("   après : phase ", T.phase, "  faim ", snapped(e.faim, 0.1), " (65)  soif ", snapped(e.soif, 0.1), " (55)  vie ", snapped(e.vie, 0.1), " (70)")
			var s = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("   sauvegarde : cabane ", s.get("cabane", {}).get("etape"), "  coffre ", s.get("cabane", {}).get("coffre", []).filter(func(p): return not p.is_empty()).size(), " place(s)")
			suivante(); return false
	# 7. La cheminée : bâtie à la hache depuis le sac ; dedans, allumer le feu ; fumée ; allumer une torche.
	if etape == 7:
		if dt == 1:
			donner({"pierre": 10, "argile": 4}); cab.construire()
			donner({"bois": 4})
			print("7. cheminée : étape ", cab.etape, "  boutons ", panneau._boutons())
			panneau._appuyer("Allumer le feu")
			tenir("torche")
			e.mains.droite = {"id": "torche", "quantite": 1, "allumee": false, "reste": 100.0}
			print("   feu ", cab.feu_allume, "  boutons ", panneau._boutons())
		if dt == 150:
			print("   fumée : ", cab._fumee.size(), " bouffée(s)")
			panneau._appuyer("Allumer une torche")
		if dt == 160:
			print("   torche allumée ", e.mains.droite.get("allumee"))
			tenir("")
			suivante(); return false
	# 8. La nuit, Mitis vient gratter aux murs ; pas quand le feu brûle.
	if etape == 8:
		if dt == 1:
			T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + 30.0
			R.donnees["cabane"]["mitis_chance"] = 1.0
			m._nuit_cabane = false; m._visite_reste = 0.0
			m.visible = true; m.modulate.a = 1.0
			m.global_position = cab.position + Vector2(0, 7 * 16)
			m.etat = 1   # RODE
			print("8. avec le feu : Mitis ne vient pas")
		if dt < 300 and (m._visite_reste > 0.0 or m._gratte): gratte_vu = true
		if dt == 300:
			print("   visite ou grattement avec le feu : ", gratte_vu, " (false attendu)")
			cab.feu_allume = false
			m._nuit_cabane = false
			gratte_vu = false; proche_min = INF
		if dt > 300 and dt < 900:
			proche_min = minf(proche_min, m.global_position.distance_to(cab.centre()))
			if m._gratte: gratte_vu = true
		if dt == 900:
			print("   sans le feu : au plus près ", int(proche_min), " px (< 56)  elle gratte ", gratte_vu, "  coincée dans les murs ", cab.couvre(z.case_de(m.global_position)))
			print("   instinct ", snapped(e.instinct, 0.01), "  le héros dedans ", h.dans_cabane())
			suivante(); return false
	# 9. Sortir : devant la porte, visible.
	if etape == 9:
		if dt == 1:
			m.global_position = Vector2(600, 40)
			panneau._appuyer("Sortir")
		if dt == 5:
			print("9. dehors ", not h.dans_cabane(), "  visible ", h._sprite_jour.visible, "  à la porte ", h.position.distance_to(cab.porte()) < 1.0, "  panneau ", panneau.ouvert)
			print("   réapparition : ", z.point_de_reapparition() == cab.porte())
			suivante(); return false
	# 10. Mourir dedans (faim, soif) : il ressort, réapparaît à la porte.
	if etape == 10:
		if dt == 1:
			T.secondes = 300.0
			a_la_porte(); cab.interagir()
			print("10. dedans ", h.dans_cabane())
			e.faim = 0.0; e.soif = 0.0; e.vie = 0.01
		if dt == 300:
			print("   après la mort : dedans ", h.dans_cabane(), "  visible ", h._sprite_jour.visible, "  à la porte ", h.position.distance_to(cab.porte()) < 1.0, "  en vie ", e.en_vie)
			e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max
			if is_instance_valid(z._baluchon): z._baluchon.queue_free()   # (le baluchon de la mort, devant la porte)
			suivante(); return false
	# 11. Recharger la cabane depuis la sauvegarde ; démonter à la pioche (tenir 5 s).
	if etape == 11:
		if dt == 1:
			var copie = load("res://scripts/monde/cabane.gd").depuis(z, cab.etat())
			print("11. relue : étape ", copie.etape, "  coffre ", copie.coffre.filter(func(p): return not p.is_empty()).map(func(p): return [p.id, p.quantite, typeof(p.quantite)]), "  feu ", copie.feu_allume)
			copie.free()
			vider(); tenir("pioche"); a_la_porte()
			cab.coffre[0] = {"id": "pierre", "quantite": 2}
		if dt == 3: Input.action_press("action")
		if dt == 3 + 5 * 60 + 20:
			Input.action_release("action")
			print("   démontée : ", z.cabane == null, "  planches rendues ", e.quantite("planche"), " (11 = moitié de 6+12+4)  pierres ", e.quantite("pierre"), " (7)")
			var baluchons = get_nodes_in_group("interactifs").filter(func(n): return n.has_method("interagir") and "contenu" in n)
			print("   baluchon du coffre : ", baluchons.map(func(b): return b.contenu))
			tenir("")
		if dt == 3 + 5 * 60 + 22:
			for b in get_nodes_in_group("interactifs"):
				if "contenu" in b: b.queue_free()   # on a ramassé ce qui traînait devant la porte
		if dt == 3 + 5 * 60 + 25:
			print("   on peut reposer un plan au même endroit : ", z.peut_poser_cabane(c))
			suivante(); return false
	if etape == 12:
		quit()
	return false
