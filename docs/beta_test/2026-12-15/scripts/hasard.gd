extends SceneTree
## Beta-test : un « joueur au hasard » pendant DUREE secondes de vrai temps. Il vise une chose au hasard (objet,
## animal, eau, entrée), y marche et agit ; ou appuie sur des touches et clique au hasard. On cherche : erreurs,
## blocages, jauges ou sac incohérents, objets du jeu qui s'accumulent, images par seconde.
var DUREE := 240
var recharge := false
var zone_depart := ""
var nuit := false
var avant := {}
var f_recharge := -1
var graine := 1
var garni := false   # sac rempli d'outils au départ
var f := 0
var rng := RandomNumberGenerator.new()
var tenues := {}       # action -> image où la relâcher
var cible = null; var cible_fin := 0
var dernier_pos := Vector2.ZERO; var immobile := 0; var immobile_max := 0; var bloque_dirige := 0
var noeuds := []; var fps := []
var anomalies := {}
var compte := {}   # action -> nombre d'appuis
var morts := 0; var zones := {}; var passages := 0
var derniere_zone := ""
var vie_avant := 100.0
var sac_avant := 0
var journal := []
func _initialize():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("graine="): graine = int(a.split("=")[1])
		if a == "garni": garni = true
		if a.begins_with("duree="): DUREE = int(a.split("=")[1])
		if a == "recharge": recharge = true
		if a.begins_with("zone="): zone_depart = a.split("=")[1]
		if a == "nuit": nuit = true
	rng.seed = graine
	change_scene_to_file("res://scenes/main.tscn")
func E(): return root.get_node("EtatJoueur")
func R(): return root.get_node("Reglages")
func h(): return get_first_node_in_group("heros")
func anomalie(t: String):
	if not anomalies.has(t): print("  [", f / 60, " s] ", t)
	anomalies[t] = anomalies.get(t, 0) + 1
func appuyer(action: String, images: int):
	if not InputMap.has_action(action): return
	Input.action_press(action); tenues[action] = f + images
	compte[action] = compte.get(action, 0) + 1
func relacher():
	for a in tenues.keys():
		if f >= tenues[a]: Input.action_release(a); tenues.erase(a)
func choisir_cible():
	var choix := []
	for g in ["interactifs", "frappables", "feux", "refuges", "recoltables", "ramassables"]:
		choix += get_nodes_in_group(g)
	choix = choix.filter(func(n): return n is Node2D and is_instance_valid(n))
	if choix.is_empty(): cible = null; return
	cible = choix[rng.randi() % choix.size()]; cible_fin = f + 60 * rng.randi_range(5, 15)
func verifier():
	var e = E()
	for j in ["vie", "faim", "soif"]:
		var v: float = e.get(j)
		if is_nan(v) or v < -0.01 or v > 100.01: anomalie("jauge %s hors limites : %s" % [j, v])
	if is_nan(e.instinct) or e.instinct < -0.01 or e.instinct > 100.01: anomalie("instinct hors limites : %s" % e.instinct)
	for p in e.sac:
		if p.is_empty(): continue
		var pile := int(R().objet(p.id).get("pile_max", 20))
		if R().objet(p.id).is_empty(): anomalie("objet inconnu dans le sac : " + str(p.id))
		if int(p.quantite) <= 0 or int(p.quantite) > pile: anomalie("pile anormale : %s × %s (max %d)" % [p.id, p.quantite, pile])
	var he = h()
	if he == null: anomalie("héros absent"); return
	var z = current_scene._zone
	var t: Vector2 = z.taille()
	if he.global_position.x < 0 or he.global_position.y < 0 or he.global_position.x > t.x or he.global_position.y > t.y:
		anomalie("héros hors de la carte : %s" % he.global_position)
	if is_nan(he.global_position.x): anomalie("position NaN")
func _process(_d) -> bool:
	f += 1
	if f_recharge > 0:
		if f == f_recharge: comparer(); quit(); return true
		return false
	if f < 30: return false
	if f == 30:
		E().mort.connect(func(): morts += 1)
		if garni:
			for o in [["hache", 1], ["torche", 1], ["arc", 1], ["fleche", 20], ["baie", 15], ["bois", 20], ["pierre", 20], ["fibres", 20], ["branche", 10], ["ecorce", 20], ["viande_crue", 5], ["feu_de_camp", 2], ["plan_cabane", 1], ["etabli", 1], ["gourde", 1], ["collet", 3]]:
				E().ajouter_objet(o[0], o[1])
		print("graine ", graine, " garni ", garni, " zone ", zone_depart, " nuit ", nuit)
		if zone_depart != "": current_scene._changer_zone(zone_depart, null)
		if nuit:
			var T = root.get_node("Temps")
			T.secondes = R().val("temps", "jour_s") + R().val("temps", "crepuscule_s") + 1.0
	relacher()
	var he = h()
	var zn: String = current_scene._zone.nom
	if zn != derniere_zone:
		if derniere_zone != "": passages += 1
		derniere_zone = zn
	zones[zn] = zones.get(zn, 0) + 1
	if he and not current_scene._en_passage and E().en_vie:
		var pas: float = he.global_position.distance_to(dernier_pos)
		var dirige := Input.get_vector("gauche", "droite", "haut", "bas") != Vector2.ZERO
		if pas < 0.05 and dirige: immobile += 1
		else:
			if immobile > 600: bloque_dirige += 1; print("  [", f / 60, " s] coincé ", immobile / 60, " s à ", he.global_position, " zone ", zn, " lettre '", current_scene._zone.lettre(he.global_position), "'")
			immobile = 0
		immobile_max = maxi(immobile_max, immobile)
		dernier_pos = he.global_position
	# Décider
	if cible != null and is_instance_valid(cible) and f < cible_fin and he:
		var v: Vector2 = cible.global_position - he.global_position
		for a in ["gauche", "droite", "haut", "bas"]: Input.action_release(a)
		if v.length() > 14:
			if v.x < -4: Input.action_press("gauche")
			if v.x > 4: Input.action_press("droite")
			if v.y < -4: Input.action_press("haut")
			if v.y > 4: Input.action_press("bas")
			if rng.randf() < 0.01: appuyer("courir", 60)
		else:
			appuyer("action" if rng.randf() < 0.6 else "frapper", rng.randi_range(2, 120))
			if rng.randf() < 0.05: cible = null
	elif f % 20 == 0:
		cible = null
		var r := rng.randf()
		if r < 0.35: choisir_cible()
		elif r < 0.7:
			appuyer(["gauche", "droite", "haut", "bas"][rng.randi() % 4], rng.randi_range(20, 180))
			if rng.randf() < 0.3: appuyer(["gauche", "droite", "haut", "bas"][rng.randi() % 4], rng.randi_range(20, 180))
		elif r < 0.95:
			var a: String = ["action", "frapper", "dash", "courir", "inventaire", "onglet", "main_gauche", "main_droite", "accelerer_temps", "action", "inventaire"][rng.randi() % 11]
			appuyer(a, rng.randi_range(2, 200 if a == "accelerer_temps" else 90))
		else:
			var clic := InputEventMouseButton.new()
			clic.button_index = MOUSE_BUTTON_LEFT; clic.position = Vector2(rng.randf_range(0, 320), rng.randf_range(0, 180))
			clic.global_position = clic.position; clic.pressed = true
			Input.parse_input_event(clic)
			var lache := clic.duplicate(); lache.pressed = false
			Input.parse_input_event(lache)
			compte["clic"] = compte.get("clic", 0) + 1
	if f % 30 == 0: verifier()
	var vie_n: float = E().vie
	if vie_n < vie_avant - 3.0 and he:
		var proche := ""; var dmin := 1e9
		for a in get_nodes_in_group("frappables"):
			if a is Node2D and a.get_script() and "/faune/" in a.get_script().resource_path:
				var dd: float = a.global_position.distance_to(he.global_position)
				if dd < dmin: dmin = dd; proche = a.get_script().resource_path.get_file().get_basename()
		var cn := "" if cible == null or not is_instance_valid(cible) else str(cible.name)
		journal.append("[%d s] vie %.0f → %.0f ; bête la plus proche : %s à %.1f cases ; cible du joueur : %s ; faim %.0f soif %.0f" % [f / 60, vie_avant, vie_n, proche, dmin / 16.0, cn, E().faim, E().soif])
	vie_avant = vie_n
	var nb := 0
	for p in E().sac:
		if not p.is_empty(): nb += int(p.quantite)
	if nb != sac_avant and f > 40:
		compte["sac " + ("+" if nb > sac_avant else "-")] = compte.get("sac " + ("+" if nb > sac_avant else "-"), 0) + 1
	sac_avant = nb
	if f % 600 == 0:
		noeuds.append(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		fps.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	if f >= 30 + DUREE * 60:
		print("== bilan graine ", graine, (" (sac garni)" if garni else ""))
		print("   appuis : ", compte)
		print("   anomalies : ", anomalies)
		print("   blessures :")
		for l in journal: print("      ", l)
		print("   morts ", morts, "  passages de zone ", passages, "  temps par zone (images) ", zones)
		print("   plus long blocage en avançant : ", immobile_max / 60.0, " s ; blocages > 10 s : ", bloque_dirige)
		print("   nœuds toutes les 10 s : ", noeuds)
		print("   temps de calcul d'une image (ms) toutes les 10 s : ", fps.map(func(x): return snapped(x, 0.1)))
		print("   jauges fin : vie ", snapped(E().vie, 0.1), " faim ", snapped(E().faim, 0.1), " soif ", snapped(E().soif, 0.1), " sac ", E().sac.filter(func(p): return not p.is_empty()).map(func(p): return "%s×%d" % [p.id, p.quantite]))
		if recharge and E().en_vie and not current_scene._en_passage:
			for a in tenues.keys(): Input.action_release(a)
			for a in ["gauche", "droite", "haut", "bas", "action", "frapper", "courir"]: Input.action_release(a)
			current_scene._zone.sauvegarder_reprise()
			avant = instantane()
			# Tout effacer en mémoire (valeurs bizarres exprès) : seul le fichier peut tout remettre.
			E().reinitialiser(); E().vie = 1.0; E().faim = 1.0; E().soif = 1.0
			root.get_node("Temps").secondes = 0.0; root.get_node("Temps").total = 0.0
			load("res://scripts/monde/sauvegarde.gd").zones = {}
			change_scene_to_file("res://scenes/main.tscn"); f_recharge = f + 30
			return false
		quit(); return true
	return false

func instantane() -> Dictionary:
	var z = current_scene._zone
	return {"temps_total": root.get_node("Temps").total, "zone": z.nom, "joueur": E().vers_dict(), "etat_zone": z.etat_zone(), "heros": h().global_position,
		"temps": root.get_node("Temps").secondes, "nb_animaux": get_nodes_in_group("frappables").size()}

func diff(a, b, chemin: String, sortie: Array):
	if a is Dictionary and b is Dictionary:
		for k in a.keys() + b.keys().filter(func(k): return not a.has(k)):
			if not a.has(k): sortie.append(chemin + "/" + str(k) + " : apparu " + str(b[k]).left(120))
			elif not b.has(k): sortie.append(chemin + "/" + str(k) + " : disparu " + str(a[k]).left(120))
			else: diff(a[k], b[k], chemin + "/" + str(k), sortie)
	elif a is Array and b is Array:
		if a.size() != b.size(): sortie.append(chemin + " : %d éléments → %d" % [a.size(), b.size()])
		for i in mini(a.size(), b.size()): diff(a[i], b[i], chemin + "[%d]" % i, sortie)
	elif (a is float or a is int) and (b is float or b is int):
		if absf(float(a) - float(b)) > 0.6: sortie.append(chemin + " : " + str(a) + " → " + str(b))
	elif typeof(a) == TYPE_VECTOR2 and typeof(b) == TYPE_VECTOR2:
		if a.distance_to(b) > 1.0: sortie.append(chemin + " : " + str(a) + " → " + str(b))
	elif str(a) != str(b): sortie.append(chemin + " : " + str(a).left(80) + " → " + str(b).left(80))

func comparer():
	var apres := instantane()
	var d := []
	diff(avant, apres, "", d)
	print("== sauvegarde puis rechargement : ", d.size(), " différences")
	for l in d: print("   ", l)
