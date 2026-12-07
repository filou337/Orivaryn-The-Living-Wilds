extends SceneTree
## Teste Mitis la nuit : immobile (elle ne trouve rien), course (attaque + dégâts), roulade (esquive), feu (refuge).
var f := 0
var h
var e
var m
var etape := 0
var t_etape := 0
var vie_avant := 0.0
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE", "RECULE"]
var capture_faite := false
var vus := []

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func appui(action, debut, fin):
	if f == debut: Input.action_press(action)
	if f == fin: Input.action_release(action)

func capture(nom):
	var img = root.get_texture().get_image()
	img.save_png("user://captures/" + nom + ".png")

func venir(distance_cases):
	m.global_position = h.global_position + Vector2(distance_cases * 16, 0)
	m.visible = true; m.modulate.a = 1.0
	m.test_reste = 999.0
	m.etat = 3  # CHERCHE
	m._minuteur = 8.0

func etape_suivante():
	etape += 1; t_etape = f

func _process(_d) -> bool:
	f += 1
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis")
		var t = root.get_node("Temps")
		t.secondes = t.secondes + 200   # en pleine nuit
		h.position = Vector2(10 * 16 + 8, 11 * 16 + 14); h.regard = "cote"
		e.faim = 100.0; e.soif = 100.0; e.vie = 100.0
		print("Mitis présente : ", m != null, "  cachette = ", m.cachette / 16)
	if f == 20:
		print("nuit : ", root.get_node("Temps").facteur_nuit)
		venir(5)
		etape_suivante()   # 1 : héros immobile à 5 cases
	if etape == 1 and f - t_etape == 240:
		print("1. immobile à 5 cases, 4 s : état = ", noms[m.etat], "  vie = ", e.vie)
		venir(5)
		vie_avant = e.vie
		etape_suivante()   # 2 : il court sur place vers elle
	if etape == 2:
		if f - t_etape == 2: Input.action_press("courir"); Input.action_press("droite")
		if not m.etat in vus: vus.append(m.etat)
		if m.etat == 4 and not capture_faite:
			capture("mitis_signal"); capture_faite = true
			Input.action_release("courir"); Input.action_release("droite")
		if m.etat == 7 or f - t_etape > 400:
			Input.action_release("courir"); Input.action_release("droite")
			print("2. course : états vus = ", vus.map(func(x): return noms[x]), "  vie ", vie_avant, " → ", e.vie, "  instinct max = ", e.instinct)
			etape_suivante()
	if etape == 3 and f - t_etape == 120:
		# 3 : roulade pendant le signal
		e.vie = 100.0
		h.position = Vector2(10 * 16 + 8, 11 * 16 + 14)
		venir(5)
		vus = []
		etape_suivante()
	if etape == 4:
		if f - t_etape == 2: Input.action_press("courir"); Input.action_press("droite")
		if m.etat == 4 and h._roulade_reste <= 0.0 and m._minuteur < 0.2 and h._roulade_recharge <= 0.0:
			Input.action_release("courir"); Input.action_release("droite")
			Input.action_press("dash")   # immobile + C = roulade
		if f - t_etape > 3: Input.action_release("dash")
		if m.etat == 7 or f - t_etape > 400:
			Input.action_release("courir"); Input.action_release("droite")
			print("3. roulade pendant le signal : vie = ", e.vie, " (100 = esquivée)")
			etape_suivante()
	if etape == 5 and f - t_etape == 120:
		# 4 : feu allumé à côté du héros
		e.vie = 100.0
		var feu = get_first_node_in_group("feux")
		feu.restaurer({"allume": true, "combustible": feu._duree()})
		h.position = feu.position + Vector2(0, 10)
		print("4. feu : portée = ", feu.portee() / 16, " cases, héros protégé = ", feu.protege(h.global_position))
		m.global_position = h.global_position + Vector2(6 * 16, 0)
		m.visible = true; m.modulate.a = 1.0; m.etat = 2  # APPROCHE
		m._cible = h.global_position
		vus = []
		etape_suivante()
	if etape == 6:
		h._ramasse = 0.5   # il récolte sans bouger : du bruit (4 cases), mais il reste dans la lumière
		if not m.etat in vus: vus.append(m.etat)
		if f - t_etape == 660:
			var feu = get_first_node_in_group("feux")
			print("   après 11 s (héros protégé = ", get_first_node_in_group("feux").protege(h.global_position), ") : états vus = ", vus.map(func(x): return noms[x]), "  vie = ", e.vie, "  Mitis à ", snapped(m.global_position.distance_to(feu.position) / 16, 0.1), " cases du feu")
			quit()
	return false
