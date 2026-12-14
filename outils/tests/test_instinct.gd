extends SceneTree
## Teste l'instinct face aux animaux dangereux (fiche docs/fiches/instinct.md) : un loup qui suit le héros le fait
## monter (voile du bon côté, tête tournée vers lui) ; un loup qui gronde : d'un coup à 100 ; l'ours qui mange
## tout près : rien ; l'ours dressé : il monte ; l'ours qui charge alors que le héros tient une torche : pas plus
## de abri_max ; plus de menace : il redescend.
## Les bêtes sont figées (process_mode) : le test choisit lui-même leur état et leur place.
var f := 0
var t0 := 0
var etape := 0
var h; var e; var R; var meute; var ours; var instinct
var echecs := 0


func _initialize():
	change_scene_to_file("res://scenes/main.tscn")


func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom + "   (instinct %.1f)" % e.instinct)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)


## Le numéro d'un état de la meute / de l'ours, d'après son nom (un test ne peut pas écrire Meute.Etat.SUIT).
func em(nom: String) -> int: return meute.NOMS.find(nom)
func eo(nom: String) -> int: return ours.NOMS.find(nom)


func suivante():
	etape += 1; t0 = f


## Les loups de la meute à `cases` cases à droite du héros (visibles), la meute dans l'état `etat_meute`.
func loups_a(cases: float, etat_meute: int) -> void:
	meute.etat = etat_meute
	for i in meute.loups.size():
		meute.loups[i].visible = true
		meute.loups[i].global_position = h.global_position + Vector2(cases * 16 + i * 16, 0)


func loups_partis() -> void:
	meute.etat = em("PARTIE")
	for loup in meute.loups:
		loup.visible = false


func ours_a(cases: float, etat_ours: int) -> void:
	ours._montrer(true)
	ours.etat = etat_ours
	ours.global_position = h.global_position + Vector2(cases * 16, 0)


func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 10:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); R = root.get_node("Reglages")
		meute = get_first_node_in_group("meutes"); ours = get_first_node_in_group("ours")
		instinct = get_first_node_in_group("instinct")
		e.difficulte = "moyen"
		for n in [meute, ours] + meute.loups:
			n.process_mode = Node.PROCESS_MODE_DISABLED
		loups_partis()
		ours.etat = eo("PARTI"); ours.visible = false
		e.instinct = 0.0
		print("meute ", meute != null, " (", meute.loups.size(), " loups)  ours ", ours != null, "  instinct ", instinct != null,
			"  à l'abri au départ ", instinct._a_l_abri(h))
		suivante()
	if f < 10:
		return false
	e.faim = 100.0; e.soif = 100.0; e.vie = 100.0
	match etape:
		1:   # Un loup qui le suit, à 2 cases (portée 8 au moyen) : l'instinct monte, le voile est à droite.
			if dt == 1: loups_a(2.0, em("SUIT"))
			if dt == 120:
				verifier("loups qui le suivent : il monte au-dessus de 50", e.instinct > 50.0)
				verifier("le voile est du côté des loups (droite)", instinct.direction.x > 0.9)
				verifier("immobile, il tourne la tête vers eux", h.regard == "cote" and not h._sprite_jour.flip_h)
				suivante()
		2:   # Le loup gronde : d'un coup à 100.
			if dt == 1: loups_a(3.0, em("GRONDE"))
			if dt == 3:
				verifier("un loup gronde : instinct au maximum", e.instinct >= 100.0)
				suivante()
		3:   # Les loups partis ; l'ours mange à 2 cases : rien.
			if dt == 1:
				loups_partis(); e.instinct = 0.0
				ours_a(2.0, eo("VIT"))
			if dt == 60:
				verifier("l'ours qui mange tout près : rien", e.instinct < 0.5)
				verifier("pas de direction de danger", instinct.direction == Vector2.ZERO)
				suivante()
		4:   # L'ours se dresse, à 3 cases : il monte.
			if dt == 1: ours_a(3.0, eo("DRESSE"))
			if dt == 60:
				verifier("l'ours dressé : il monte", e.instinct > 10.0)
				suivante()
		5:   # Torche allumée en main : l'ours qui charge à 1 case ne la fait pas dépasser abri_max.
			if dt == 1:
				e.mains = {"gauche": {"id": "torche", "quantite": 1, "reste": 500.0, "allumee": true}, "droite": {}}
				ours_a(1.0, eo("CHARGE"))
			if dt == 3:
				verifier("à l'abri : pas de saut à 100", e.instinct < 50.0)
			if dt == 300:
				var plafond: float = R.val("instinct", "abri_max")
				verifier("à l'abri : il monte jusqu'à abri_max (%.0f), pas plus" % plafond, absf(e.instinct - plafond) < 0.5)
				suivante()
		6:   # Plus de menace : il redescend doucement.
			if dt == 1:
				ours.etat = eo("PARTI"); ours.visible = false
				e.mains = {"gauche": {}, "droite": {}}
			if dt == 2:
				verifier("plus de menace : il ne retombe pas d'un coup", e.instinct > 60.0)
			if dt == 120:
				verifier("plus de menace : il redescend", e.instinct < 60.0)
				print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
				quit(1 if echecs else 0)
	return false
