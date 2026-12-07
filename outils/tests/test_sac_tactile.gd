extends SceneTree
## Sac ouvert (onglet Établi, fenêtre haute) : toucher « Fabriquer » lance la fabrication, sans élan ni joystick.
var f := 0
var h; var e; var inv; var z; var ct
var toucher_pos
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func touche(pos, appuye):
	var t := InputEventScreenTouch.new()
	t.index = 0; t.pressed = appuye; t.position = root.get_final_transform() * pos
	Input.parse_input_event(t)
func _process(_d) -> bool:
	f += 1
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); inv = get_first_node_in_group("inventaire")
		ct = get_first_node_in_group("controles_tactiles"); z = h.zone
		e.faim = 100.0; e.soif = 100.0
		for i in e.sac.size(): e.sac[i] = {}
		e.ajouter_objet("pierre", 10); e.ajouter_objet("fibres", 5)
		var c = z.case_de(h.position)
		var k0 = null
		for dy in range(-5, 6):
			for dx in range(-5, 6):
				if k0 == null and z.case_libre(c + Vector2i(dx, dy)) and z.case_libre(c + Vector2i(dx, dy + 1)): k0 = c + Vector2i(dx, dy)
		var et = z.poser("etabli", k0)
		h.position = et.position + Vector2(0, 14); h.regard = "haut"
	if f == 8:
		touche(Vector2(40, 120), true)   # un doigt sur le joystick avant d'ouvrir le sac
	if f == 12:
		print("joystick tenu avant : ", ct._doigt_joystick != -1)
		inv.ouvrir_onglet("Établi"); inv._choisie = 4   # couteau
	if f == 14:
		touche(Vector2(40, 120), false)
		print("sac ouvert : boutons tactiles ", ct._boutons().map(func(b): return b.action), "  joystick lâché ", ct._doigt_joystick == -1)
		toucher_pos = inv.position + inv._rect_bouton_manger().get_center()
		print("bouton Fabriquer à ", toucher_pos, " (écran ", root.get_visible_rect().size, ")  texte ", inv._texte_bouton())
	if f == 16: touche(toucher_pos, true)
	if f == 18: touche(toucher_pos, false)
	if f == 60:
		print("après 0,7 s : fabrique ", not h._fabrication.is_empty(), "  élan ", h.get("_dash_reste"), "  sac fermé ", not inv.ouvert, "  boutons revenus ", ct._boutons().size())
	if f == 240:
		print("couteau : ", e.quantite("couteau"))
		quit()
	return false
