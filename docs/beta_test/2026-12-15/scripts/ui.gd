extends SceneTree
var f := 0
var nom := "ui"
func _initialize():
	for a in OS.get_cmdline_user_args(): nom = a
	change_scene_to_file("res://scenes/main.tscn")
func _process(_d) -> bool:
	f += 1
	if f == 60: root.get_texture().get_image().save_png("/tmp/claude-1000/s/292525446955/scratchpad/beta2/" + nom + "_jeu.png"); Input.action_press("inventaire")
	if f == 62: Input.action_release("inventaire")
	if f == 80: root.get_texture().get_image().save_png("/tmp/claude-1000/s/292525446955/scratchpad/beta2/" + nom + "_sac.png"); quit(); return true
	return false
