extends SceneTree
## Sac, onglet Fabriquer, à la souris : cliquer une recette la choisit ; la survoler ne fait que l'entourer.
## En allant vers « Fabriquer », la souris passe sur une autre recette : c'est quand même la recette cliquée
## qui est fabriquée.
var f := 0
var h; var e; var inv
var attendu := ""
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func ecran(local: Vector2) -> Vector2:
	return root.get_final_transform() * (inv.position + local)

func clic(local: Vector2, appuye: bool) -> void:
	var t := InputEventScreenTouch.new()   # le projet change les clics de souris en touchers
	t.index = 0; t.pressed = appuye; t.position = ecran(local)
	Input.parse_input_event(t)

func souris(local: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = ecran(local)
	Input.parse_input_event(m)

func centre_case(i: int) -> Vector2:
	return inv._coin_place(i) + Vector2(10, 10)

func _process(_d) -> bool:
	f += 1
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); inv = get_first_node_in_group("inventaire")
		e.faim = 100.0; e.soif = 100.0
		for i in e.sac.size(): e.sac[i] = {}
		var recettes: Array = root.get_node("Reglages").recettes_a_la_main()
		for id in recettes[0].ingredients: e.ajouter_objet(id, int(recettes[0].ingredients[id]))
		for id in recettes[1].ingredients: e.ajouter_objet(id, int(recettes[1].ingredients[id]))
		attendu = recettes[0].donne
		inv.ouvert = true; inv.visible = true; inv._changer_onglet("Fabriquer")
		print("recettes : ", recettes[0].donne, " et ", recettes[1].donne)
	if f == 7: clic(centre_case(0), true)
	if f == 8: clic(centre_case(0), false)
	if f == 10:
		print("1. après le clic sur la 1re : choisie ", inv._choisie, " (0 attendu)")
		souris(centre_case(1))
	if f == 12:
		print("2. souris sur la 2e : choisie ", inv._choisie, " (0 attendu)  survolée ", inv._survolee, " (1 attendu)  bord ", inv._bord(1) == inv.PAPIER)
		souris(inv._rect_bouton_manger().get_center())
	if f == 14:
		print("3. souris sur le bouton : choisie ", inv._choisie, "  survolée ", inv._survolee, " (-1 attendu)  bouton ", inv._texte_bouton())
		clic(inv._rect_bouton_manger().get_center(), true)
	if f == 15: clic(inv._rect_bouton_manger().get_center(), false)
	if f == 20:
		var fab = h._fabrication
		print("4. fabrique : ", fab.get("donne", "?"), " (", attendu, " attendu)  sac fermé ", not inv.ouvert)
		var ok: bool = fab.get("donne", "") == attendu and not inv.ouvert
		print("RÉSULTAT ", "ok" if ok else "ÉCHEC")
		if not ok: push_error("SCRIPT ERROR: la recette fabriquée n'est pas la recette cliquée")
		quit()
	return false
