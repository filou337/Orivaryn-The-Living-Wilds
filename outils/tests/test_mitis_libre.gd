extends SceneTree
## Teste Mitis « libre » : chemin à travers la rivière vers un coup d'arbre ; poursuite limitée puis renoncement.
var f := 0
var h; var e; var m
var etape := 0
var t0 := 0
var coup := Vector2.ZERO
var dmin := 1e9
var vus := []
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE", "RECULE"]
var eau_traversee := false

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis")
		e.faim = 100.0; e.soif = 100.0; e.difficulte = "facile"
		root.get_node("Temps").secondes = 950.0   # pleine nuit
		suivante()
	# A. Un coup sur un arbre de l'autre côté de la rivière (colonne 24, ligne 2) ; Mitis est chez elle (colonne 37).
	if etape == 1 and dt == 30:
		var arbre = null
		for a in get_nodes_in_group("frappables"):
			if a.get_script().resource_path.ends_with("arbre.gd") and a.global_position.x < 27 * 16 and a.global_position.x > 18 * 16 \
					and a.global_position.distance_to(m.global_position) < 14 * 16:
				arbre = a; break
		h.position = arbre.global_position + Vector2(0, 10); h.velocity = Vector2.ZERO; h.regard = "haut"
		print("A. Mitis (", noms[m.etat], ") à ", snapped(m.global_position.distance_to(h.global_position) / 16, 0.1), " cases, rivière entre les deux")
		suivante()
		return false
	if etape == 2:
		if dt == 5: Input.action_press("frapper")
		if dt == 7: Input.action_release("frapper")
		if dt == 30:
			print("   appel prévu dans ", snapped(m._appel_reste, 0.1), " s ; coup bruyant = ", h._coup_bruyant, " ; nuit ", root.get_node("Temps").facteur_nuit, " ; distance ", snapped(m.global_position.distance_to(h.global_position) / 16, 0.1))
			m._appel_reste = 0.2
			coup = h.global_position
			h.position = Vector2(4 * 16, 15 * 16)   # le héros s'en va loin, en silence
		if dt > 30:
			dmin = min(dmin, m.global_position.distance_to(coup))
			if m.zone.lettre(m.global_position) in ["~", "n", "g"]: eau_traversee = true
		if dt == 30 + 60 * 12:
			print("   ", (60 * 12) / 60, " s plus tard : au plus près à ", snapped(dmin / 16, 0.1), " cases du coup ; a traversé l'eau = ", eau_traversee, " ; état ", noms[m.etat], "  poursuite restante ", snapped(m._poursuite_reste, 0.1), " s (facile : 30)")
			suivante()
	# B. Poursuite : le héros court sur place à 6 cases ; on écourte la poursuite à 0,5 s.
	if etape == 3 and dt == 30:
		h.position = Vector2(10 * 16 + 8, 11 * 16 + 14)
		m.global_position = h.global_position + Vector2(6 * 16, 0)
		m.visible = true; m.modulate.a = 1.0; m.etat = 1; m._poursuite_reste = 0.0; m._renonce_reste = 0.0
		m._chemin = PackedVector2Array()
		vus = []
		Input.action_press("courir")
		suivante()
		return false
	if etape == 4:
		var sens := "gauche" if (dt / 8) % 2 == 0 else "droite"
		Input.action_release("gauche"); Input.action_release("droite"); Input.action_press(sens)
		if not m.etat in vus: vus.append(m.etat)
		if m.etat == 2 and dt < 200 and m._poursuite_reste > 1.0:
			m._poursuite_reste = 0.5
		if dt == 60 * 6:
			Input.action_release("gauche"); Input.action_release("droite"); Input.action_release("courir")
			print("B. héros bruyant à 6 cases, poursuite écourtée : états ", vus.map(func(x): return noms[x]), "  renonce encore ", snapped(m._renonce_reste, 0.1), " s ; vie ", snapped(e.vie, 0.1))
			quit()
	return false
