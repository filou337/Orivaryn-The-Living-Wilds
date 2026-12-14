extends SceneTree
## Cliquer (ou toucher) un objet du monde (fiche docs/fiches/clic_objets.md) :
## 1. à portée : le clic tenu tient Action, la récolte commence sur l'objet cliqué ; lâcher arrête ;
## 2. trop loin, clic bref : « Trop loin », rien n'est récolté ;
## 3. sol vide : rien (pas d'Action) ;
## 4. sac ouvert : le monde ne répond pas ;
## 5. PC réglé sur « Jamais » (pas de commandes tactiles) : le clic sur l'objet marche quand même ;
## 6-7. la cabane, la hache en main : murs sans toit, un clic bref dit ce qui manque ; toit posé, il fait entrer.
var f := 0
var t0 := 0
var etape := 1
var h; var e; var z; var inv; var P
var proche; var loin
var cab
var rates := []   # les vérifications qui ont échoué

func verifier(nom: String, vrai: bool) -> void:
	if not vrai: rates.append(nom)

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

## Un point du monde, en position d'écran (ce que reçoit le jeu pour un clic).
func ecran(monde: Vector2) -> Vector2:
	return root.get_final_transform() * (root.get_canvas_transform() * monde)

func clic(monde: Vector2, appuye: bool) -> void:
	var t := InputEventScreenTouch.new()   # le projet change les clics de souris en touchers
	t.index = 0; t.pressed = appuye; t.position = ecran(monde)
	Input.parse_input_event(t)

## Le milieu de l'image d'un objet (au-dessus du pied).
func image(objet) -> Vector2:
	return objet.global_position - Vector2(0, objet.hauteur * 0.5 + 2)

## Le milieu de la façade de la cabane (au-dessus de la porte).
func facade() -> Vector2:
	return cab.global_position + Vector2(0, -28)

func suivante() -> void:
	etape += 1; t0 = f

func messages() -> Array:
	return h._messages.map(func(m): return m.texte)

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone
		inv = get_first_node_in_group("inventaire"); P = root.get_node("Parametres")
		e.faim = 100.0; e.soif = 100.0
		root.get_node("Temps").secondes = 100.0
		# Deux cailloux (ou brindilles) : l'un pour le héros, l'autre à plus de 4 cases mais à l'écran.
		var liste = get_nodes_in_group("recoltables").filter(func(r): return r.source in ["caillou", "brindilles", "branche"] and r.disponible)
		proche = liste[0]
		for r in liste:
			var d: float = r.global_position.distance_to(proche.global_position)
			if loin == null and d > 64.0 and d < 120.0: loin = r
		h.position = proche.global_position + Vector2(0, 12); h.velocity = Vector2.ZERO; h.regard = "haut"
		print("proche : ", proche.source, " ", proche.global_position, "  loin : ", loin.source if loin else "aucun", " ", loin.global_position if loin else "")
		t0 = f
		return false
	if f < 5: return false
	match etape:
		1:
			if dt == 60:   # la caméra a rejoint le héros (téléporté) : l'objet est à l'écran
				var avant = e.quantite(proche.gain().donne)
				h.set_meta("avant", avant)
				clic(image(proche), true)
			if dt == 63:
				print("1. clic tenu : Action ", Input.is_action_pressed("action"), "  cible ", h._cible == proche, "  récolte ", h._recolte == proche)
				verifier("1 récolte au clic", Input.is_action_pressed("action") and h._recolte == proche)
			if dt == 260:
				clic(image(proche), false)
			if dt == 265:
				print("   après : Action ", Input.is_action_pressed("action"), "  récolte finie ", h._recolte == null, "  ", proche.gain().donne, " ", h.get_meta("avant"), " -> ", e.quantite(proche.gain().donne))
				verifier("1 objet récolté, Action lâchée", e.quantite(proche.gain().donne) > h.get_meta("avant") and not Input.is_action_pressed("action"))
				suivante()
		2:
			if dt == 2:
				h._messages.clear()
				h.set_meta("avant", e.quantite(loin.gain().donne))
				clic(image(loin), true)
			if dt == 6: clic(image(loin), false)
			if dt == 10:
				print("2. trop loin : messages ", messages(), "  Action ", Input.is_action_pressed("action"), "  récolte ", h._recolte != null)
				verifier("2 trop loin", "Trop loin" in messages() and h._recolte == null)
				suivante()
		3:
			if dt == 2:
				h._messages.clear()
				clic(h.global_position + Vector2(40, 30), true)   # de l'herbe, à côté
			if dt == 4:
				print("3. sol vide : Action ", Input.is_action_pressed("action"), "  clic cible ", h._clic_cible)
				verifier("3 sol vide", not Input.is_action_pressed("action"))
				clic(h.global_position + Vector2(40, 30), false)
			if dt == 8: suivante()
		4:
			if dt == 2:
				inv.ouvert = true; inv.visible = true
				clic(image(proche), true)
			if dt == 4:
				print("4. sac ouvert : Action ", Input.is_action_pressed("action"))
				verifier("4 sac ouvert", not Input.is_action_pressed("action"))
				clic(image(proche), false)
			if dt == 6:
				inv.ouvert = false; inv.visible = false
				suivante()
		5:
			if dt == 2:
				proche.disponible = true
				P.modifier("tactile_pc", "jamais")
				clic(image(proche), true)
			if dt == 6:
				print("5. « Jamais » : Action ", Input.is_action_pressed("action"), "  récolte ", h._recolte == proche)
				verifier("5 « Jamais »", Input.is_action_pressed("action") and h._recolte == proche)
				clic(image(proche), false)
			if dt == 10:
				print("   lâché : Action ", Input.is_action_pressed("action"))
				verifier("5 lâché", not Input.is_action_pressed("action"))
				P.modifier("tactile_pc", "auto")
				suivante()
		# 6. La cabane aux murs montés, sans toit, la hache en main : un clic bref dit ce qui manque.
		6:
			if dt == 2:
				var c0 = z.case_de(h.position)
				var c = null
				for dy in range(-6, 7):
					for dx in range(-8, 9):
						if c == null and z.peut_poser_cabane(c0 + Vector2i(dx, dy)): c = c0 + Vector2i(dx, dy)
				cab = z.poser_cabane(c)
				while cab.etape < 3:
					for id in cab.materiaux(): e.ajouter_objet(id, int(cab.materiaux()[id]))
					cab.construire()
				e.mains = {"gauche": {}, "droite": {"id": "hache", "quantite": 1}}
				h.position = cab.porte(); h.velocity = Vector2.ZERO; h.regard = "haut"
				print("6. cabane en ", c, " étape ", cab.etape)
			if dt == 62:
				h._messages.clear()
				clic(facade(), true)
			if dt == 66: clic(facade(), false)
			if dt == 72:
				var dit = messages().filter(func(m): return "manque" in m)
				print("   clic bref, murs sans toit : ", dit, "  dedans ", h.dans_cabane())
				verifier("6 il manque le toit", not dit.is_empty() and not h.dans_cabane())
				suivante()
		# 7. Toit posé, toujours la hache en main : un clic bref fait entrer ; le lâcher n'appuie sur aucun bouton.
		7:
			if dt == 2:
				for id in cab.materiaux(): e.ajouter_objet(id, int(cab.materiaux()[id]))
				cab.construire()
				h.position = cab.porte(); h.velocity = Vector2.ZERO; h.regard = "haut"
			if dt == 40: clic(facade(), true)   # après les 0,3 s où le héros reste baissé (le clic d'avant)
			if dt == 44: clic(facade(), false)
			if dt == 60:
				var panneau = get_first_node_in_group("panneau_cabane")
				print("7. toit (étape ", cab.etape, "), clic bref : dedans ", h.dans_cabane(), "  panneau ouvert ", panneau.ouvert)
				verifier("7 entrer au clic, hache en main", h.dans_cabane() and panneau.ouvert)
				h.sortir_cabane()
				print("RÉSULTAT ", "ok" if rates.is_empty() else "ÉCHEC " + str(rates))
				if not rates.is_empty(): push_error("SCRIPT ERROR: " + str(rates))
				quit()
	return false
