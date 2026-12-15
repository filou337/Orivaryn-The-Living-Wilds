extends SceneTree
## Beta-test : un coup qui met la vie à 0 tue-t-il le héros ? (nourri et désaltéré, puis affamé)
var f := 0
var cas := [[100.0, 100.0], [30.0, 30.0]]
var t0 := 0
func _initialize(): change_scene_to_file("res://scenes/main.tscn")
func E(): return root.get_node("EtatJoueur")
func _process(_d) -> bool:
	f += 1
	if f == 20 or (f == t0 + 120 and not cas.is_empty() and t0 > 0):
		if t0 > 0: print("   → 2 s après : en vie ", E().en_vie, "  vie ", E().vie)
		if cas.is_empty(): quit(); return true
		var c = cas.pop_front()
		E().reapparaitre() if not E().en_vie else null
		E().en_vie = true; E().faim = c[0]; E().soif = c[1]; E().vie = 10.0; E().invulnerable = false
		var h = get_first_node_in_group("heros"); h._invuln_reste = 0.0
		print("faim ", c[0], " soif ", c[1], " vie 10, coup de 25 : touché ", h.recevoir_coup(25.0, Vector2.RIGHT, 0.0))
		t0 = f
	if f == t0 + 120 and cas.is_empty() and t0 > 0:
		print("   → 2 s après : en vie ", E().en_vie, "  vie ", E().vie); quit(); return true
	return false
