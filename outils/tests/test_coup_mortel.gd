extends SceneTree
## Teste qu'un coup qui fait tomber la vie à 0 tue le héros, même nourri et désaltéré (la vie remonte peu à peu
## quand faim et soif sont hautes : elle ne doit pas le sauver). Bug trouvé au beta-test n°2 (2026-12-15).
var f := 0
var echecs := 0
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func E(): return root.get_node("EtatJoueur")
func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)
func coup(vie: float, degats: float) -> void:
	var h = get_first_node_in_group("heros")
	E().faim = 100.0; E().soif = 100.0; E().vie = vie
	E().invulnerable = false; h._invuln_reste = 0.0
	h.recevoir_coup(degats, Vector2.RIGHT, 0.0)
func _process(_d) -> bool:
	f += 1
	if f == 20:
		coup(40.0, 25.0)   # pas mortel
	if f == 80:
		verifier("un coup de 25 sur 40 de vie ne tue pas", E().en_vie and E().vie > 14.0)
		var morts := [0]
		E().mort.connect(func(): morts[0] += 1)
		coup(10.0, 25.0)   # mortel, héros nourri et désaltéré
		verifier("le coup mortel tue tout de suite", not E().en_vie)
		set_meta("morts", morts)
	if f == 140:
		verifier("la mort n'est annoncée qu'une fois", get_meta("morts")[0] == 1)
		quit(echecs)
		return true
	return false
