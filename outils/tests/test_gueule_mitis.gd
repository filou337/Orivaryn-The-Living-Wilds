extends SceneTree
## Teste Mitis entre la Lisière et la Gueule (fiches docs/fiches/gueule.md et passage_grotte.md, étape 4) :
## le jour dehors, elle n'est pas là (pas d'instinct près de l'entrée) ; la nuit, elle rôde autour de l'entrée ;
## à l'aube, elle rentre par l'ouverture. Dans la Gueule le jour, elle dort dans sa couche (son oiseau aussi) :
## marcher près d'elle ne la réveille pas, frapper si ; si elle ne trouve rien, elle retourne dormir. Au crépuscule
## elle sort par l'ouverture ; à l'aube elle arrive par l'ouverture. La nuit, elle suit le héros qui passe
## l'ouverture si elle le poursuit tout près, pas si elle est loin ; le jour, elle ne le suit pas dehors ; la nuit,
## dans la Gueule, quand elle perd sa trace, elle ressort ; un feu dans l'entrée ne l'empêche pas de sortir. Capture : gueule_mitis_dort.
var f := 0
var t0 := 0
var etape := 0
var e; var T; var R
var echecs := 0
const AILLEURS := 11
const DORT := 10
const RODE := 1
const APPROCHE := 2
const CHERCHE := 3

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
func mitis(): return get_first_node_in_group("mitis")
func entree() -> Vector2: return zone().pied_de(zone()._case_entree)
func jour(): T.secondes = 30.0
func nuit(): T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + R.val("temps", "nuit_s") / 2.0
func poser(p: Vector2, regard := "bas") -> void:
	heros().position = p; heros().velocity = Vector2.ZERO; heros().regard = regard
## Mitis en pleine poursuite, à `p`.
func poursuit(p: Vector2) -> void:
	var m = mitis()
	m.global_position = p; m.visible = true; m.modulate.a = 1.0; m._chemin = PackedVector2Array()
	m._renonce_reste = 0.0; m._poursuite_reste = 30.0; m._cible = heros().global_position; m.etat = APPROCHE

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
		e = root.get_node("EtatJoueur"); T = root.get_node("Temps"); R = root.get_node("Reglages")
		e.faim = 100.0; e.soif = 100.0; e.vie = 100.0
		for meute in get_nodes_in_group("meutes"): meute.etat = 9   # les loups ne gênent pas
		jour()
		suivante()
		return false
	# 1. Dehors, le jour : pas de Mitis ; la nuit, elle rôde autour de l'entrée ; à l'aube, elle rentre.
	if etape == 1:
		if dt == 5:
			var m = mitis()
			verifier("dehors, le jour : Mitis est dans la Gueule (ailleurs, invisible)", m.etat == AILLEURS and not m.visible and not m.presente())
			verifier("dehors : plus de cachette, elle part de devant l'entrée", m.cachette == zone().point_d_arrivee())
			poser(zone().point_d_arrivee() + Vector2(0, 16))
		if dt == 60:
			verifier("le jour, près de l'entrée : pas d'instinct", e.instinct < 1.0)
			poser(zone().point_d_arrivee() + Vector2(0, 20 * 16))   # loin, pour la suite
			nuit()
		if dt == 70:
			var m = mitis()
			verifier("au crépuscule : elle sort par l'ouverture et rôde", m.visible and m.etat == RODE and m.global_position.distance_to(entree()) < 3 * 16)
		if dt == 75:
			mitis().global_position = entree() + Vector2(16, 3 * 16); mitis()._chemin = PackedVector2Array()
			jour()
		if dt == 400:
			verifier("à l'aube : elle rentre dans la Gueule par l'ouverture", mitis().etat == AILLEURS and not mitis().visible)
			current_scene._changer_zone("gueule", "entree")
			suivante()
	# 2. Dans la Gueule, le jour : elle dort ; marcher ne la réveille pas, frapper si ; puis elle retourne dormir.
	elif etape == 2:
		var m = mitis()
		if dt == 5:
			verifier("dans la Gueule, le jour : elle dort dans sa couche", m.etat == DORT and m.visible and m.global_position == m.cachette)
			verifier("son oiseau dort aussi (yeux fermés, il ne voit rien)", not m._oiseau._yeux.visible and not m._oiseau.voit_heros)
			verifier("endormie, elle ne repère pas le héros", not m.repere)
			e.donner_torche_allumee()   # (pour la capture ; on l'éteint après)
			poser(m.global_position + Vector2(-3 * 16, 0))
			Input.action_press("bas")
		if dt == 40:
			Input.action_release("bas")
			verifier("marcher à 3 cases d'elle : elle dort toujours", m.etat == DORT)
			poser(m.global_position + Vector2(2 * 16, 4), "cote"); heros()._sprite_jour.flip_h = true
		if dt == 46:
			capture("gueule_mitis_dort")
			e.mains = {"gauche": {}, "droite": {}}
			poser(m.global_position + Vector2(-2.5 * 16, 0), "cote"); heros()._sprite_jour.flip_h = false
		if dt == 50:
			Input.action_press("frapper")
		if dt == 52:
			Input.action_release("frapper")
		if dt == 65:
			verifier("frapper à 2,5 cases : elle se réveille et vient", m.etat in [APPROCHE, 4, 5, 6, 7, 8])
			# on la remet : elle a perdu la trace, à 3 cases de sa couche, le héros loin et immobile
			poser(entree() + Vector2(0, -16))
			m.global_position = m.cachette + Vector2(3 * 16, 0); m.visible = true; m.modulate.a = 1.0; m._chemin = PackedVector2Array()
			m._poursuite_reste = 0.0; m.etat = CHERCHE; m._minuteur = 0.1
		if dt == 400:
			verifier("si elle ne trouve rien : elle retourne dormir dans sa couche", m.etat == DORT and m.global_position.distance_to(m.cachette) < 2.0)
			nuit()   # le crépuscule
		if dt == 410:
			verifier("au crépuscule : elle se lève pour sortir", m.etat == RODE and m._cible == entree())
			m.global_position = entree() + Vector2(0, -3 * 16); m._chemin = PackedVector2Array()
			poser(zone().pied_de(Vector2i(24, 26)))   # le héros loin de son chemin (sinon elle le chasse)
		if dt == 600:
			verifier("elle est sortie par l'ouverture (la nuit, la Gueule est vide)", m.etat == AILLEURS and not m.visible)
			jour()   # l'aube
		if dt == 610:
			verifier("à l'aube : elle arrive par l'ouverture et va vers sa couche", m.visible and m.etat == RODE and m.global_position.distance_to(entree()) < 2 * 16)
			suivante()
	# 3. La nuit, elle suit le héros qui passe l'ouverture ; elle ressort quand elle perd sa trace.
	elif etape == 3:
		if dt == 1:
			nuit()   # (déjà la nuit quand il sort : elle est dehors, quelque part ; l'heure compte à l'image suivante)
		if dt == 3:
			current_scene._changer_zone("lisiere", "entree")
		if dt == 6:
			var m = mitis()
			verifier("revenu dehors la nuit : elle rôde loin du héros (plus de 8 cases)", m.visible and m.global_position.distance_to(heros().global_position) > 8 * 16)
			poursuit(entree() + Vector2(0, 4 * 16))
			verifier("elle le poursuit à 4 cases de l'entrée : elle le suivra", m.suit_le_heros())
			current_scene._passer("gueule")
		if dt == 75:
			verifier("dans la Gueule : elle n'est pas encore là", zone().nom == "gueule" and mitis().etat == AILLEURS)
		if dt == 75 + 200:
			var m = mitis()
			verifier("2 à 3 s plus tard : elle arrive par l'ouverture et le poursuit", m.visible and m.etat in [APPROCHE, CHERCHE, 4, 5, 6, 7, 8])
			# elle perd sa trace : la nuit, elle ressort
			poser(zone().pied_de(Vector2i(24, 26)))
			m.global_position = entree() + Vector2(16, -2 * 16); m._chemin = PackedVector2Array(); m._poursuite_reste = 0.0; m.etat = CHERCHE; m._minuteur = 0.1
			m._renonce_reste = 99.0
		if dt == 75 + 500:
			verifier("la nuit, sa trace perdue : elle ressort de la Gueule", mitis().etat == AILLEURS and not mitis().visible)
			suivante()
	# 4. Loin de l'entrée, elle ne suit pas ; le jour, elle ne le suit pas dehors.
	elif etape == 4:
		if dt == 1:
			current_scene._changer_zone("lisiere", "entree")
		if dt == 5:
			poursuit(entree() + Vector2(0, 10 * 16))
			verifier("à 10 cases de l'entrée : elle ne le suit pas", not mitis().suit_le_heros())
			current_scene._passer("gueule")
		if dt == 75 + 240:
			verifier("dans la Gueule, la nuit : pas de Mitis", mitis().etat == AILLEURS and not mitis().visible)
			jour()
		if dt == 75 + 250:
			# le jour dans la Gueule : elle le poursuit tout près de l'ouverture, il sort
			poursuit(entree() + Vector2(0, -2 * 16))
			verifier("le jour : elle ne le suit pas dehors", not mitis().suit_le_heros())
			current_scene._passer("lisiere")
		if dt == 75 + 250 + 260:
			verifier("dehors, le jour : pas de Mitis", zone().nom == "lisiere" and mitis().etat == AILLEURS)
			suivante()
	# 5. Un feu allumé juste dans l'entrée de la Gueule, au crépuscule : elle doit quand même sortir.
	elif etape == 5:
		if dt == 1:
			current_scene._changer_zone("gueule", "entree")
		if dt == 5:
			var z = zone()
			var case: Vector2i = z._case_entree + Vector2i(1, -2)
			var feu = z.poser("feu_de_camp", case)
			feu.allume = true; feu.combustible = 300.0; feu._mettre_a_jour_aspect()
			poser(z.pied_de(Vector2i(24, 26)))
			var m = mitis()
			m.global_position = entree() + Vector2(0, -6 * 16); m._chemin = PackedVector2Array()
			nuit()
		if dt == 5 + 1500:
			verifier("un feu dans l'entrée : elle sort quand même", mitis().etat == AILLEURS)
			print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
			quit(1 if echecs else 0)
	return false
