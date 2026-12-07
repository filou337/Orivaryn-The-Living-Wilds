extends SceneTree
## Cuisine et soins (fiche docs/fiches/cuisine_soins.md) : manger un plat cuit ; au feu, la rangée de choix,
## cuire deux morceaux d'affilée en tenant Action, lâcher ne nourrit pas le feu ; l'appui court garde son rôle ;
## la gourde à la rivière (boire d'abord, remplir, tenir pour remplir), boire depuis le sac, bouillir au feu ;
## le bandage (soin progressif, arrêté en courant) ; cuire à la cheminée de la cabane ; sauvegarde de la gourde.
var f := 0
var h; var e; var z; var T; var R; var m; var feu; var inv; var panneau; var cab
var etape := 0
var t0 := 0
var eau_pied
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func suivante():
	etape += 1; t0 = f
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func gourde():
	var i = e.place_gourde()
	return e.sac[i] if i != -1 else {}
func _process(_d) -> bool:
	f += 1
	if f < 5: return false
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps"); R = root.get_node("Reglages")
		m = get_first_node_in_group("mitis"); inv = get_first_node_in_group("inventaire"); panneau = get_first_node_in_group("panneau_cabane")
		e.faim = 50.0; e.soif = 50.0; e.vie = e.vie_max; e.difficulte = "moyen"
		T.secondes = 300.0
		vider(); e.mains = {"gauche": {}, "droite": {}}
		feu = get_nodes_in_group("feux")[0]
		suivante(); return false
	if m:
		m.global_position = Vector2(600, 40); m.visible = false
	# 1. Manger des baies cuites : faim, soif et vie.
	if etape == 1:
		if dt == 1:
			e.vie = 50.0; e.ajouter_objet("baies_cuites", 1)
			var avant = [e.faim, e.soif, e.vie]
			e.manger("baies_cuites")
			print("1. baies cuites : faim +", snapped(e.faim - avant[0], 0.1), " soif +", snapped(e.soif - avant[1], 0.1), " vie +", snapped(e.vie - avant[2], 0.1), " (20, 10, 5)")
			e.vie = e.vie_max
			suivante(); return false
	# 2. Au feu : deux choses possibles, la rangée de choix ; gauche / droite ; deux viandes cuites d'affilée.
	if etape == 2:
		if dt == 1:
			feu.allume = true; feu.combustible = 9999.0; feu._mettre_a_jour_aspect()
			h.position = feu.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
			e.ajouter_objet("viande_crue", 2); e.ajouter_objet("champignon", 2); e.ajouter_objet("bois", 1)
		if dt == 20: Input.action_press("action")
		if dt == 25:
			print("2. choix au feu : ", h._choix_feu.map(func(c): return c.icone), "  choisi ", h._choix_i)
			Input.action_press("droite")
		if dt == 26: Input.action_release("droite")
		if dt == 30:
			print("   droite : choisi ", h._choix_feu[h._choix_i].icone, "  toujours en train ", h._maintien != null)
			Input.action_press("gauche")
		if dt == 31: Input.action_release("gauche")
		if dt == 35: print("   gauche : choisi ", h._choix_feu[h._choix_i].icone)
		if dt == 35 + 2 * 240 + 30:
			print("   après 2 × 4 s : grillées ", e.quantite("viande_grillee"), " (2)  crues ", e.quantite("viande_crue"), "  la cuisson s'est arrêtée ", h._maintien == null)
			Input.action_release("action")
		if dt == 35 + 2 * 240 + 40:
			print("   lâcher : bois au sac ", e.quantite("bois"), " (1 : le feu n'a pas été nourri)")
			suivante(); return false
	# 3. Lâcher pendant la cuisson ; l'appui court nourrit toujours le feu.
	if etape == 3:
		if dt == 1:
			feu.combustible = 10.0
			e.ajouter_objet("viande_crue", 3)
		if dt == 3: Input.action_press("action")
		if dt == 3 + 240 + 60:
			Input.action_release("action")
		if dt == 3 + 240 + 70:
			print("3. une viande cuite puis lâché en cours : grillées ", e.quantite("viande_grillee"), " (3)  crues ", e.quantite("viande_crue"), " (2)  bois ", e.quantite("bois"), " (1)")
		if dt == 3 + 240 + 100: Input.action_press("action")
		if dt == 3 + 240 + 105: Input.action_release("action")
		if dt == 3 + 240 + 120:
			print("   appui court : bois ", e.quantite("bois"), " (0 : nourri)")
			suivante(); return false
	# 4. La gourde à la rivière.
	if etape == 4:
		if dt == 1:
			vider(); e.ajouter_objet("gourde", 1)
			for y in range(1, z.carte.size() - 1):
				for x in range(1, z.largeur() - 1):
					if eau_pied == null and z.carte[y][x] == "~" and z.est_praticable(Vector2(x * 16 + 8, (y + 1) * 16 + 8)) and z.case_libre(Vector2i(x, y + 1)):
						eau_pied = Vector2(x * 16 + 8, (y + 1) * 16 + 6)
			h.position = eau_pied; h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
			e.soif = 100.0
		if dt == 20: Input.action_press("action")
		if dt == 23: Input.action_release("action")
		if dt == 40:
			print("4. plus soif, appui court : gourde ", gourde(), "  icône ", e.icone(gourde()))
			e.soif = 50.0
			e.boire_gourde()
			print("   une gorgée depuis le sac : soif ", snapped(e.soif, 0.1), " (80)  eau ", gourde().get("eau"))
		if dt == 45: Input.action_press("action")
		if dt == 50: Input.action_release("action")
		if dt == 65:
			print("   soif, appui court : on boit : soif ", snapped(e.soif, 0.1), " (110 → 100)  eau ", gourde().get("eau"), " (2)")
			e.soif = 50.0
		if dt == 70: Input.action_press("action")
		if dt == 70 + 60 + 10:
			Input.action_release("action")
			print("   tenir 1 s : eau ", gourde().get("eau"), " (3)  soif ", snapped(e.soif, 0.1), " (50 : pas bu)")
			suivante(); return false
	# 5. Faire bouillir la gourde au feu ; boire sans risque ; le bouton du sac.
	if etape == 5:
		if dt == 1:
			feu.combustible = 9999.0
			h.position = feu.position + Vector2(0, 14); h.velocity = Vector2.ZERO; h._animer(Vector2.UP, false, false)
		if dt == 20: Input.action_press("action")
		if dt == 25: print("5. choix : ", h._choix_feu.map(func(c): return c.icone), " (une seule chose : pas de rangée)")
		if dt == 20 + 360 + 15:
			Input.action_release("action")
			print("   bouillie ", gourde().get("bouillie"), "  icône ", e.icone(gourde()))
			R.difficultes["moyen"]["risque_eau"] = 1.0
			e.malade = 0.0; e.soif = 50.0
			inv.ouvert = true; inv._choisie = e.place_gourde()
			print("   bouton du sac : ", inv._texte_bouton())
			inv._agir(); inv.ouvert = false
			print("   bue (risque 100 %, mais bouillie) : malade ", e.malade > 0.0, "  eau ", gourde().get("eau"))
			R.difficultes["moyen"]["risque_eau"] = 0.05
			var d = e.vers_dict(); e.depuis_dict(JSON.parse_string(JSON.stringify(d)))
			print("   sauvegarde relue : ", gourde(), "  (eau entière ", typeof(gourde().eau) == TYPE_INT or int(gourde().eau) == gourde().eau, ")")
			suivante(); return false
	# 6. Le bandage.
	if etape == 6:
		if dt == 1:
			print("6. recettes : ", R.recettes.filter(func(r): return r.donne == "bandage").map(func(r): return r.ingredients))
			e.ajouter_objet("bandage", 2)
			e.vie = e.vie_max
			inv._choisie = e.sac.find(e.sac.filter(func(p): return p.get("id", "") == "bandage")[0])
			print("   bouton : ", inv._texte_bouton(), "  vie pleine : ", e.soigner(), " (false)")
			e.vie = 50.0
			print("   soigner : ", e.soigner(), "  bandages ", e.quantite("bandage"))
		if dt == 301:
			print("   après 5 s : vie ", snapped(e.vie, 0.1), " (≈ 62,5)  reste ", snapped(e.soin_reste, 0.1))
			Input.action_press("courir"); Input.action_press("droite")
		if dt == 330:
			Input.action_release("courir"); Input.action_release("droite")
			print("   en courant : soin arrêté ", e.soin_reste == 0.0, "  vie ", snapped(e.vie, 0.1))
			suivante(); return false
	# 7. À la cheminée : « Cuire », choisir, deux morceaux, « Arrêter ».
	if etape == 7:
		if dt == 1:
			var c0 = z.case_de(h.position); var c = null
			for r in range(2, 16):
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if c == null and z.peut_poser_cabane(c0 + Vector2i(dx, dy)): c = c0 + Vector2i(dx, dy)
			cab = z.poser_cabane(c); cab.etape = 5; cab._montrer(); cab.feu_allume = true; cab.combustible = 9999.0
			vider(); e.ajouter_objet("viande_crue", 3)
			h.position = cab.porte(); cab.interagir()
			print("7. boutons : ", panneau._boutons())
			panneau._appuyer("Cuire")
			print("   choix : ", panneau._boutons())
			panneau._appuyer("Viande grillée")
			print("   en cours : ", panneau._boutons())
		if dt == 2 + 2 * 240 + 30:
			print("   après 2 × 4 s : grillées ", e.quantite("viande_grillee"), " (2)")
			panneau._appuyer("Arrêter")
		if dt == 2 + 3 * 240 + 30:
			print("   arrêté : grillées ", e.quantite("viande_grillee"), " (2)  boutons ", panneau._boutons())
			panneau._appuyer("Sortir")
			suivante(); return false
	if etape == 8:
		quit()
	return false
