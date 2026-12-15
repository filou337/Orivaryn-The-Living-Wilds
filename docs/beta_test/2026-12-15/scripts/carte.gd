extends SceneTree
## Beta-test : chaque zone en entier, de jour et de nuit (Lisière), éclairée et telle quelle (Gueule).
var f := 0
var cam: Camera2D
var plan := []    # [zone, mode] à faire
var cases := []
var attente := 0
var images := {}  # nom -> Image recollée
var actuel := []
const B := "/tmp/claude-1000/s/292525446955/scratchpad/beta2/"
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
	plan = [["gueule", "eclairee"]]
func T(): return root.get_node("Temps")
func R(): return root.get_node("Reglages")
func regler_heure(mode):
	var j: float = R().val("temps", "jour_s"); var c: float = R().val("temps", "crepuscule_s"); var n: float = R().val("temps", "nuit_s")
	T().secondes = {"jour": 30.0, "nuit": j + c + n / 2, "crepuscule": j + c * 0.5}.get(mode, 30.0)
func commencer():
	actuel = plan.pop_front()
	var m = current_scene
	if m._zone.nom != actuel[0]:
		m._changer_zone(actuel[0], null)
		plan.push_front(actuel); actuel = []
		attente = 30; cases.clear(); return
	for n in m.get_children():
		if n is CanvasLayer: n.visible = false
	m._lumiere.visible = actuel[1] != "eclairee"
	var z = m._zone
	var l: int = z.largeur() * 16; var t: int = z.carte.size() * 16
	print(actuel, " ", l, "x", t)
	images[actuel[0] + "_" + actuel[1]] = Image.create(l, t, false, Image.FORMAT_RGBA8)
	cases.clear()
	for y in range(0, t, 180):
		for x in range(0, l, 320):
			cases.append(Vector2(x, y))
	attente = 4
func _process(_d) -> bool:
	f += 1
	if f < 20: return false
	if f == 20:
		cam = Camera2D.new(); cam.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
		current_scene.add_child(cam); cam.make_current()
		var h = get_first_node_in_group("heros"); h.set_physics_process(false)
	if actuel.size() > 0: regler_heure(actuel[1])
	if attente > 0:
		attente -= 1; return false
	if cases.is_empty():
		if actuel.size() > 0 and images.has(actuel[0] + "_" + actuel[1]):
			images[actuel[0] + "_" + actuel[1]].save_png(B + actuel[0] + "_" + actuel[1] + ".png")
			actuel = []
		if plan.is_empty():
			quit(); return true
		commencer(); return false
	var c: Vector2 = cases[0]
	if cam.position != c:
		cam.position = c; attente = 3; return false
	var img := root.get_texture().get_image()
	var im: Image = images[actuel[0] + "_" + actuel[1]]
	im.blit_rect(img, Rect2i(0, 0, mini(320, im.get_width() - int(c.x)), mini(180, im.get_height() - int(c.y))), Vector2i(c))
	cases.pop_front()
	return false
