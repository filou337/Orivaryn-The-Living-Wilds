extends SceneTree
## Teste la récolte progressive et les branches des arbres.
var f := 0
var h; var e
var etape := 0
var t0 := 0
var caillou
var arbre
var bruits := []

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

func conseil_affiche():
	return h._messages.any(func(m): return m.texte == "Reste appuyé")

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur")
		e.faim = 100.0; e.soif = 100.0; e.instinct = 0.0
		for r in get_nodes_in_group("recoltables"):
			if r.source == "caillou" and r.disponible: caillou = r; break
		suivante()
	# 1. Tenir Action 0,2 s puis lâcher : rien.
	if etape == 1:
		if dt == 1: devant(caillou.global_position, "haut")
		if dt == 35: Input.action_press("action")
		if dt == 40: print("   cible = ", h._cible, "  récolte en cours = ", h._recolte != null)
		if dt == 40 and h._recolte == null: print("ÉCHEC : la récolte devrait avoir commencé")
		if dt == 47: Input.action_release("action")
		if dt == 50 and not conseil_affiche(): print("ÉCHEC : lâché trop tôt, « Reste appuyé » devrait s'afficher")
		if dt == 70:
			print("1. lâché à 0,2 s : caillou encore là = ", caillou.disponible, "  pierres = ", nb("pierre"))
			suivante()
	# 2. Tenir Action et bouger : rien.
	if etape == 2:
		if dt == 1: h._messages.clear()
		if dt == 5: Input.action_press("action")
		if dt == 15: Input.action_press("droite")
		if dt == 18 and h._recolte != null: print("ÉCHEC : bouger devrait annuler la récolte")
		if dt == 23 and conseil_affiche(): print("ÉCHEC : en bougeant, « Reste appuyé » ne devrait pas s'afficher")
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
	# (6 et 7, l'appel de Mitis après un coup le soir, retirés le 2026-12-14.)
	if etape == 7:
		quit()
	return false
