extends SceneTree
## Teste ce qu'on trouve dans la Gueule (fiche docs/fiches/gueule.md, étape 3) : boire à un bassin (eau propre :
## jamais malade, alors que la rivière peut rendre malade), remplir la gourde au bassin (elle compte comme bouillie),
## cueillir un pied-pâle (2, la touffe disparaît) et le manger (+15 faim), le luisant (il éclaire ; le manger rend
## malade sans nourrir ; 2 luisants se grillent en 1 luisant grillé, toujours toxique), 2 pieds-pâles grillés
## donnent des champignons grillés. Capture : gueule_champignons.
var f := 0
var t0 := 0
var etape := 0
var e
var echecs := 0
var touffe = null

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)

func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")

func suivante():
	etape += 1; t0 = f

func zone(): return current_scene._zone
func heros(): return get_first_node_in_group("heros")
func classe(n) -> String:
	return n.get_script().get_global_name() if n.get_script() else ""
func champignons(sorte: String) -> Array:
	return zone()._monde.get_children().filter(func(n): return classe(n) == "ChampignonGrotte" and n.sorte == sorte)
func poser(p: Vector2, regard := "bas") -> void:
	heros().position = p; heros().velocity = Vector2.ZERO; heros().regard = regard

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 2:   # une partie neuve
		var S = load("res://scripts/monde/sauvegarde.gd")
		S.effacer(); S.effacer_reprise()
		root.get_node("EtatJoueur").reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		return false
	if f == 6:
		e = root.get_node("EtatJoueur")
		e.difficulte = "difficile"   # le plus de risque avec l'eau non bouillie
		e.faim = 100.0
		root.get_node("Temps").secondes = 30.0
		# À la surface : la rivière, elle, peut rendre malade (100 gorgées en difficile).
		for i in 100:
			e.soif = 10.0; e.boire(heros().eau_propre())
		verifier("à la surface : l'eau de la rivière n'est pas propre", not heros().eau_propre() and e.malade > 0.0)
		e.malade = 0.0
		current_scene._changer_zone("gueule", "entree")
		suivante()
		return false
	# 1. Les bassins.
	if etape == 1:
		if dt == 5:
			verifier("6 touffes de pieds-pâles", champignons("pied_pale").size() == 6)
			verifier("4 touffes de luisants", champignons("luisant").size() == 4)
			verifier("le luisant éclaire, pas le pied-pâle", champignons("luisant")[0]._lumiere.enabled and champignons("pied_pale")[0]._lumiere == null)
			verifier("sous terre : l'eau est propre", heros().eau_propre())
			for i in 100:
				e.soif = 10.0; e.boire(heros().eau_propre())
			verifier("100 gorgées au bassin : jamais malade", e.malade == 0.0)
			# boire pour de vrai : au bord du grand bassin (à sa droite), Action
			e.soif = 40.0
			poser(zone().pied_de(Vector2i(38, 16)), "cote"); heros()._sprite_jour.flip_h = true
		if dt == 8:
			Input.action_press("action")
		if dt == 10:
			Input.action_release("action")
		if dt == 20:
			verifier("boire au bassin avec Action : la soif remonte", e.soif > 60.0 and e.malade == 0.0)
			e.ajouter_objet("gourde", 1)
			e.soif = 100.0
		if dt == 60:
			Input.action_press("action")   # tenir : remplir la gourde (une fois relevé de la gorgée)
		if dt == 160:
			Input.action_release("action")
			var g: Dictionary = e.sac[e.place_gourde()]
			verifier("gourde remplie au bassin : elle compte comme bouillie", int(g.get("eau", 0)) > 0 and g.get("bouillie", false))
			suivante()
	# 2. Les champignons.
	elif etape == 2:
		if dt == 1:
			touffe = champignons("pied_pale")[0]
			poser(touffe.position + Vector2(0, 8), "haut")
		if dt == 5:
			Input.action_press("action")
		if dt == 70:
			Input.action_release("action")
			verifier("cueillir un pied-pâle : 2 dans le sac", e.quantite("pied_pale") == 2)
			verifier("la touffe a disparu", not touffe.visible)
			e.faim = 50.0
			e.manger("pied_pale")
			verifier("manger un pied-pâle : +15 faim, pas malade", is_equal_approx(snappedf(e.faim, 0.1), 65.0) or absf(e.faim - 65.0) < 0.5)
			verifier("et pas malade", e.malade == 0.0)
			touffe = champignons("luisant")[0]
			poser(touffe.position + Vector2(0, 8), "haut")
		if dt == 75:
			capture("gueule_champignons")
			Input.action_press("action")
		if dt == 140:
			Input.action_release("action")
			verifier("cueillir un luisant : 2 dans le sac", e.quantite("luisant") == 2)
			verifier("cueilli, il n'éclaire plus", not touffe._lumiere.enabled)
			var faim: float = e.faim
			e.manger("luisant")
			verifier("manger un luisant : malade", e.malade > 0.0)
			verifier("le luisant ne nourrit pas", e.faim <= faim)
			e.malade = 0.0
			e.ajouter_objet("luisant", 1)   # de nouveau 2
			var au_feu: Array = e.choses_au_feu()
			var entree = null
			for c in au_feu:
				if c.type == "cuire" and c.entree.cru == "luisant":
					entree = c.entree
			verifier("2 luisants se grillent au feu", entree != null and e.cuire(entree) and e.quantite("luisant_grille") == 1)
			e.manger("luisant_grille")
			verifier("le luisant grillé rend malade aussi", e.malade > 0.0)
			e.malade = 0.0
			e.retirer_objet("pied_pale", e.quantite("pied_pale"))
			e.ajouter_objet("pied_pale", 2)
			for c in e.choses_au_feu():
				if c.type == "cuire" and c.entree.cru == "pied_pale":
					e.cuire(c.entree)
			verifier("2 pieds-pâles grillés : des champignons grillés", e.quantite("champignons_grilles") == 1 and e.quantite("pied_pale") == 0)
			# la cueillette est gardée dans l'état de la zone
			var recoltes: Dictionary = zone().etat_zone().recoltes
			verifier("la cueillette est sauvegardée", recoltes.keys().any(func(k): return k.begins_with("pied_pale@")))
			print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
			quit(1 if echecs else 0)
	return false
