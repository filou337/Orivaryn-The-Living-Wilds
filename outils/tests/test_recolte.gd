extends SceneTree
## Teste la récolte progressive, les branches des arbres, et l'appel de Mitis le soir.
var f := 0
var h; var e; var m
var etape := 0
var t0 := 0
var caillou
var arbre
var coup := Vector2.ZERO
var dmin := 1e9
var bruits := []
var noms := ["CACHEE", "RODE", "APPROCHE", "CHERCHE", "SIGNAL", "BOND", "TOUCHEE", "FUITE", "ABSENTE"]

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func source_de(r): return r.source

func nb(id):
	var n := 0
	for p in e.sac:
		if p.get("id") == id: n += int(p.quantite)
	return n

func devant(cible_pos, sens):
	h.position = cible_pos + Vector2(0, 10)
	h.velocity = Vector2.ZERO
	h.regard = sens

func branches_au_sol():
	return get_nodes_in_group("recoltables").filter(func(r): return r.source == "branche" and r.disponible)

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); m = get_first_node_in_group("mitis")
		e.faim = 100.0; e.soif = 100.0; e.instinct = 0.0
		for r in get_nodes_in_group("recoltables"):
			if r.source == "caillou" and r.disponible: caillou = r; break
		suivante()
	# 1. Tenir Action 0,2 s puis lâcher : rien.
	if etape == 1:
		if dt == 1: devant(caillou.global_position, "haut")
		if dt == 5: Input.action_press("action")
		if dt == 10: print("   cible = ", h._cible, "  récolte en cours = ", h._recolte != null)
		if dt == 17: Input.action_release("action")
		if dt == 40:
			print("1. lâché à 0,2 s : caillou encore là = ", caillou.disponible, "  pierres = ", nb("pierre"))
			suivante()
	# 2. Tenir Action et bouger : rien.
	if etape == 2:
		if dt == 5: Input.action_press("action")
		if dt == 15: Input.action_press("droite")
		if dt == 20: Input.action_release("droite"); Input.action_release("action")
		if dt == 50:
			print("2. bougé pendant la récolte : caillou encore là = ", caillou.disponible, "  pierres = ", nb("pierre"))
			suivante()
	# 3. Tenir Action jusqu'au bout (0,5 s) : ramassé ; noter la pose à mi-chemin.
	if etape == 3:
		if dt == 1: devant(caillou.global_position, "haut")
		if dt == 5: Input.action_press("action")
		if dt == 10: print("   à 0,08 s : pose ", h._sprite_jour.animation)
		if dt == 30: print("   à 0,4 s : pose ", h._sprite_jour.animation, "  encore là = ", caillou.disponible)
		if dt == 31:
			root.get_texture().get_image().save_png("user://captures/recolte_cercle.png")
		if dt == 45:
			Input.action_release("action")
			print("3. tenu 0,6 s : caillou ramassé = ", not caillou.disponible, "  pierres = ", nb("pierre"))
			suivante()
	# 4. Arbre : 3 coups → 1 branche ; le coup est bruyant.
	if etape == 4 and dt == 30:
		var plus_proche = null
		for a in get_nodes_in_group("frappables"):
			if a.get_script().resource_path.ends_with("arbre.gd") and (plus_proche == null or a.global_position.distance_to(h.global_position) < plus_proche.global_position.distance_to(h.global_position)):
				plus_proche = a
		arbre = plus_proche
		devant(arbre.global_position, "haut")
		suivante()
	if etape == 5:
		if h._frappe_reste > 0.0 and not h.bruit in bruits: bruits.append(h.bruit)
		for k in 9:
			if dt == 5 + k * 50: Input.action_press("frapper")
			if dt == 7 + k * 50: Input.action_release("frapper")
			if dt == 49 + k * 50 and (k + 1) % 3 == 0:
				print("   après ", k + 1, " coups : branches au sol = ", branches_au_sol().size(), "  branches restantes dans l'arbre = ", arbre._branches)
		if dt == 470:
			print("4. bruits pendant les coups : ", bruits, " (2 = course)")
			suivante()
	# 5. Ramasser les branches au sol (0,4 s chacune).
	if etape == 6:
		var sol = branches_au_sol()
		if dt == 1 and sol.size() > 0:
			h.position = sol[0].global_position + Vector2(0, 8); h.regard = "haut"
		if dt == 5: Input.action_press("action")
		if dt == 40:
			Input.action_release("action")
			if branches_au_sol().size() > 0:
				t0 = f   # la suivante
			else:
				print("5. branches dans le sac = ", nb("branche"))
				suivante()
	# 6. Le jour : un coup sur un arbre ne programme pas d'appel. 7. La nuit : oui, puis elle y va.
	if etape == 7 and dt == 10:
		print("6. le jour : appel prévu = ", m._appel_reste > 0.0, " (false attendu)")
		var t = root.get_node("Temps"); t.secondes = t.secondes + 200
		suivante()
	if etape == 8 and dt == 30:
		# Un arbre près du héros ; Mitis placée à 10-13 cases, du même côté de la rivière, sur un endroit praticable.
		var plus_proche = null
		for a in get_nodes_in_group("frappables"):
			if a.get_script().resource_path.ends_with("arbre.gd") and a.global_position.x < 26 * 16 and a.global_position.y > 3 * 16 \
					and (plus_proche == null or a.global_position.distance_to(h.global_position) < plus_proche.global_position.distance_to(h.global_position)):
				plus_proche = a
		arbre = plus_proche
		devant(arbre.global_position, "haut")
		for essai in 200:
			var p = arbre.global_position + Vector2.from_angle(randf() * TAU) * randf_range(10.5, 12.5) * 16
			if p.x > 16 and p.x < 27 * 16 and p.y > 16 and h.zone.est_praticable(p):
				m.global_position = p; m.cachette = p; break
		m.etat = 1; m._minuteur = 5.0
		print("   nuit = ", root.get_node("Temps").facteur_nuit, "  Mitis à ", snapped(arbre.global_position.distance_to(m.global_position) / 16.0, 0.1), " cases de l'arbre (état ", noms[m.etat], ")")
		suivante()
	if etape == 9:
		if dt == 5: Input.action_press("frapper")
		if dt == 7: Input.action_release("frapper")
		if dt == 40:
			print("7. la nuit : appel dans ", snapped(m._appel_reste, 0.1), " s (10 à 20)  état ", noms[m.etat])
			m._appel_reste = 0.3   # on avance le temps
			coup = h.global_position
			h.position += Vector2(0, 5 * 16)   # le héros s'éloigne (pour qu'elle aille au point du coup, pas vers lui)
		if dt > 40: dmin = min(dmin, m.global_position.distance_to(coup))
		if dt == 70:
			print("   après le délai : état ", noms[m.etat], "  elle va vers le coup = ", m._cible.distance_to(coup) < 2.0, "  à ", snapped(m.global_position.distance_to(coup) / 16.0, 0.1), " cases")
		if dt == 900:
			print("   15 s plus tard : au plus près à ", snapped(dmin / 16.0, 0.1), " cases du coup (0 = arrivée) ; état ", noms[m.etat])
			quit()
	return false
