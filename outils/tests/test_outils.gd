extends SceneTree
## Pioche (rochers), pic (silex), pelle (souche, creuser), sauvegarde.
var f := 0
var h; var e; var z; var T
var etape := 0
var t0 := 0
var moyen; var gros; var silex; var arbre_s
var case_sec; var case_eau
var son_avant := 0
func est(n, fichier):
	return n.get_script() != null and n.get_script().resource_path.ends_with(fichier)
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
func au_pied(a, dy := 10):
	h.position = a.position + Vector2(0, dy); h.velocity = Vector2.ZERO; h.regard = "haut"
func coups(n, dt):
	for i in n:
		if dt == 5 + i * 50: Input.action_press("frapper")
		if dt == 7 + i * 50: Input.action_release("frapper")
func outil(id):
	e.mains = {"gauche": {}, "droite": {"id": id, "quantite": 1}}
func dit(texte):
	return h._messages.any(func(m): return m.texte == texte)
func attendre(ok, quoi):
	if not ok: print("ÉCHEC : ", quoi)
func vider():
	for i in e.sac.size(): e.sac[i] = {}
func compte():
	return "pierres %d silex %d bois %d argile %d vers %d" % [e.quantite("pierre"), e.quantite("silex"), e.quantite("bois"), e.quantite("argile"), e.quantite("ver")]
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps")
		e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; T.secondes = 100.0
		vider()
		for r in get_nodes_in_group("frappables"):
			if est(r, "rocher.gd"):
				if r.sorte == "moyen" and moyen == null: moyen = r
				if r.sorte == "gros" and gros == null: gros = r
				if r.sorte == "silex" and silex == null: silex = r
			if est(r, "arbre.gd") and r.coupable and arbre_s == null: arbre_s = r
		# Deux cases à creuser : loin de l'eau, et près de l'eau.
		for y in range(2, z.carte.size() - 3):
			for x in range(2, z.largeur() - 2):
				var k := Vector2i(x, y)
				var loin := func(m): return get_nodes_in_group("frappables").all(func(c): return est(c, "loup.gd") or est(c, "cerf.gd") or c.global_position.distance_to(z.pied_de(k)) > m)
				if z.case_libre(k) and z.case_libre(k + Vector2i(0, 1)):
					if case_sec == null and not z.eau_proche(k + Vector2i(0, 1), 3) and loin.call(48.0): case_sec = k
					if case_eau == null and z.eau_proche(k + Vector2i(0, 1), 2) and loin.call(30.0): case_eau = k
		print("trouvés : moyen ", moyen != null, " gros ", gros != null, " silex ", silex != null, " arbre ", arbre_s != null, " cases ", case_sec, " ", case_eau)
		suivante(); return false
	# 1. Pioche sur un rocher moyen : 4 coups.
	if etape == 1:
		if dt == 1: outil("pioche"); au_pied(moyen)
		coups(4, dt)
		if dt == 40: attendre(not dit("Il faut une pioche"), "pioche en main, aucun refus attendu")
		if dt == 50: print("1. après 1 coup : cassé ", moyen.casse, "  coups ", moyen._coups)
		if dt == 200:
			print("   après 4 : cassé ", moyen.casse, "  ", compte(), "  case praticable ", z.est_praticable(moyen.position + Vector2(0, -4)), "  libre pour poser ", z.case_libre(z.case_de(moyen.position + Vector2(0, -4))))
			var k = z.case_de(moyen.position + Vector2(0, -4))
			var c = Vector2(k.x * 16 + 8, k.y * 16 + 8)
			print("   debug : lettre ", z.lettre(c), "  près : ", get_nodes_in_group("recoltables").filter(func(o): return o.global_position.distance_to(z.pied_de(k)) < 10.0).map(func(o): return o.get_parent().name), get_nodes_in_group("interactifs").filter(func(o): return o.global_position.distance_to(z.pied_de(k)) < 10.0).map(func(o): return o.name))
			suivante(); return false
	# 2. Gros rocher : 8 coups → 8 pierres + 1 silex.
	if etape == 2:
		if dt == 1: vider(); au_pied(gros, 12)
		coups(8, dt)
		if dt == 380:
			print("2. gros : cassé ", gros.casse, "  ", compte())
			# ses 2 cases du bas (la lettre G et sa voisine de droite) redeviennent praticables
			for dx in [-8, 8]:
				if gros.casse and not z.est_praticable(gros.position + Vector2(dx, -4)):
					push_error("SCRIPT ERROR: gros rocher cassé, case pas libérée (décalage %d)" % dx)
			suivante(); return false
	# 3. Silex : pioche → rien ; pic → 1 par coup, 3 au plus ; se reforme en 2 jours.
	if etape == 3:
		if dt == 1: vider(); outil("pioche"); au_pied(silex)
		coups(1, dt - 18)   # la pioche recharge encore après le gros rocher
		if dt == 1: son_avant = root.get_node("Sons").compteur.get("pierre", 0)
		if dt == 43:
			attendre(dit("Il faut un pic"), "pioche sur le silex : « Il faut un pic » attendu")
			attendre(root.get_node("Sons").compteur.get("pierre", 0) == son_avant + 1, "choc sourd attendu")
			# Le même coup quand une bête menace : silence.
			h._messages.clear(); e.instinct = 80.0; h._toucher(); e.instinct = 0.0
			attendre(not dit("Il faut un pic"), "une bête menace : pas de message")
		if dt == 45: print("3. pioche sur silex : ", compte()); outil("pic")
		if dt >= 46:
			var d := dt - 46
			for i in 4:
				if d == 5 + i * 50: Input.action_press("frapper")
				if d == 7 + i * 50: Input.action_release("frapper")
		if dt == 46 + 200:
			print("   pic, 4 coups : ", compte(), "  reste ", silex._silex_reste, "  sauvegarde ", silex.etat())
			T.total += 2.1 * T.duree_jour()
		if dt == 46 + 203: print("   +2 jours : reste ", silex._silex_reste, " (-1 = reformé)")
		if dt == 46 + 210:
			suivante(); return false
	# 4. Pelle sur une souche : 3 coups → arrachée, +1 bois, case libre.
	if etape == 4:
		if dt == 1:
			vider(); outil("pelle")
			arbre_s._devenir_souche(T.total, arbre_s.taille)
			au_pied(arbre_s)
			print("4. souche : praticable avant ", z.est_praticable(arbre_s.position + Vector2(0, -4)))
		coups(3, dt)
		if dt == 50: capture("pelle_souche")
		if dt == 150:
			print("   arrachée : ", arbre_s.etat, "  ", compte(), "  praticable ", z.est_praticable(arbre_s.position + Vector2(0, -4)), "  tas de terre ", z._sol.get_child_count())
			suivante(); return false
	# 5. Creuser loin de l'eau (3 coups → trou ; ver 1 fois sur 3) puis près de l'eau (argile).
	if etape == 5:
		if dt == 1: vider(); h.position = z.pied_de(case_sec) + Vector2(0, -4); h.velocity = Vector2.ZERO; h.regard = "bas"
		coups(4, dt)
		if dt == 100: capture("pelle_trou")
		if dt == 200:
			print("5. sol sec, 4 coups : trou ", z._trous.has(case_sec + Vector2i(0, 1)), "  ", compte(), "  creuser sur le trou ? ", z.creuser(case_sec + Vector2i(0, 1)))
			h.position = z.pied_de(case_eau) + Vector2(0, -4); h.velocity = Vector2.ZERO; h.regard = "bas"
		if dt >= 201:
			var d := dt - 201
			for i in 3:
				if d == 5 + i * 50: Input.action_press("frapper")
				if d == 7 + i * 50: Input.action_release("frapper")
		if dt == 201 + 150:
			print("   près de l'eau : ", compte(), "  case visée ", h.case_de_pose(), " attendue ", case_eau + Vector2i(0, 1), "  trou ", z._trous.has(h.case_de_pose()))
			var proches = get_nodes_in_group("frappables").filter(func(c): return c.global_position.distance_to(h.global_position) < 40.0)
			print("   frappables proches : ", proches.map(func(c): return c.get_script().resource_path.get_file()))
			T.total += 1.1 * T.duree_jour()
		if dt == 201 + 154:
			print("   +1 jour : trous restants ", z._trous.values().filter(func(t): return is_instance_valid(t)).size(), "  marques ", z._sol.get_child_count())
			suivante(); return false
	# 6. Sauvegarde : rochers cassés, silex, souche arrachée ; restauration.
	if etape == 6:
		if dt == 1:
			z.sauvegarder()
			var d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("6. sauvegarde rochers : ", d.get("rochers"))
			print("   arbre arraché : ", d.get("arbres").get(arbre_s.identifiant()))
			var autre = null
			for r in get_nodes_in_group("frappables"):
				if est(r, "rocher.gd") and r.sorte == "moyen" and not r.casse: autre = r
			autre.restaurer({"casse": true})
			print("   restauré cassé : ", autre.casse, "  praticable ", z.est_praticable(autre.position + Vector2(0, -4)))
			h.position = gros.position + Vector2(0, 20); h.regard = "bas"
		if dt == 5:
			capture("pioche_eclats")
			quit()
	return false
