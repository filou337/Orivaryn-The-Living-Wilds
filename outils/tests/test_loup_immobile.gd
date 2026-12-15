extends SceneTree
## Teste « Le héros reste immobile » (fiche docs/fiches/loup.md) : après immobile_s de suivi, le loup le plus proche
## s'avance et gronde ; le héros tient bon : la meute repart ; il fuit (roulade) pendant le grognement : charge.
var f := 0
var t0 := 0
var etape := 0
var echecs := 0
var h; var e; var T; var R; var mt
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)
func nom_etat() -> String: return mt.NOMS[mt.etat]
func preparer():
	var j = R.val("temps", "jour_s"); var c = R.val("temps", "crepuscule_s")
	T.secondes = j + c + 20.0   # la nuit
	e.faim = 100.0; e.soif = 100.0; e.vie = e.vie_max; e.invulnerable = true   # les morsures ne comptent pas ici
	for i in mt.loups.size():
		mt.loups[i].visible = true; mt.loups[i].modulate.a = 1.0
		mt.loups[i].global_position = mt._taniere + mt._decalage(i)
	mt._morsures = 0; mt._recharge = 0.0
	h.position = mt._taniere + Vector2(-6 * 16, 0); h.velocity = Vector2.ZERO
	mt._suivre()
	mt._suivi_s = R.val("loup", "immobile_s") - 1.0   # presque 30 s de suivi
func _process(_d) -> bool:
	f += 1
	if f == 10:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); T = root.get_node("Temps"); R = root.get_node("Reglages")
		mt = get_first_node_in_group("meutes")
		h.set_physics_process(false)   # il ne bouge pas
		preparer(); etape = 1; t0 = f
	if etape == 0: return false
	var dt := f - t0
	if etape == 1:
		if dt == 2: verifier("la meute suit le héros", nom_etat() == "SUIT")
		if dt == 120:
			verifier("après le temps réglé, un loup s'avance et gronde (intimidation)", nom_etat() == "GRONDE" and mt._intimide)
		if mt._intimide and nom_etat() == "GRONDE" and mt._attaquant.global_position.distance_to(h.global_position) <= R.val("loup", "gronde_cases") * 16 + 4:
			etape = 2; t0 = f
		if dt > 600: verifier("le loup arrive à 4 cases", false); quit(echecs); return true
	elif etape == 2:
		if dt == int(R.val("loup", "gronde_s") * 60) + 30:
			verifier("le héros a tenu bon : la meute repart", nom_etat() == "PARTIE")
			preparer(); etape = 3; t0 = f
	elif etape == 3:
		if mt._intimide and nom_etat() == "GRONDE" and mt._attaquant.global_position.distance_to(h.global_position) <= R.val("loup", "gronde_cases") * 16 + 4:
			h._roulade_reste = 0.5   # il roule pour fuir pendant le grognement
			etape = 4; t0 = f
		if dt > 600: verifier("deuxième intimidation", false); quit(echecs); return true
	elif etape == 4:
		if dt == 3:
			verifier("il fuit pendant le grognement : le loup charge", nom_etat() in ["CHARGE", "RECUL"])
			quit(echecs); return true
	return false
