extends SceneTree
## Teste les sons (fiche docs/fiches/sons.md), sans les écouter : on vérifie QUAND chaque son est déclenché
## (Sons.compteur) et quelle ambiance joue.
## Ambiance de jour, de nuit (fondu), moitié moins forte en pause, coupée à 0 % ; sol sous les pieds (herbe, chemin,
## berge, gué, grotte) ; des pas en marchant, aucun immobile ; le cœur au battement ; le feu crépite allumé, se tait
## éteint ; dans la Gueule, l'ambiance de grotte et le sol de pierre.
var f := 0
var t0 := 0
var etape := 0
var e; var T; var R; var S; var P
var echecs := 0
var avant := {}   # les compteurs notés (noter())
var garde := {}   # ce que le test garde d'une image à l'autre

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)

func suivante():
	etape += 1; t0 = f

func zone(): return current_scene._zone
func heros(): return get_first_node_in_group("heros")
func jour(): T.secondes = 30.0
func nuit(): T.secondes = R.val("temps", "jour_s") + R.val("temps", "crepuscule_s") + R.val("temps", "nuit_s") / 2.0
func poser(p: Vector2) -> void:
	heros().position = p; heros().velocity = Vector2.ZERO
func compte(famille: String) -> int: return S.compteur.get(famille, 0)
func depuis(famille: String) -> int: return compte(famille) - avant.get(famille, 0)
func noter(): avant = S.compteur.duplicate()
func canal_db(nom: String) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(nom))
func canal_coupe(nom: String) -> bool: return AudioServer.is_bus_mute(AudioServer.get_bus_index(nom))

## La première case portant cette lettre, entourée de cases qui vérifient `voisines` (ou n'importe lesquelles).
func case_lettre(lettre: String, voisines := Callable()) -> Vector2:
	var carte: Array = zone().carte
	for y in range(2, carte.size() - 2):
		for x in range(2, carte[y].length() - 2):
			if carte[y][x] != lettre:
				continue
			var bon := true
			if voisines.is_valid():
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						bon = bon and voisines.call(carte[y + dy][x + dx])
			if bon:
				return Vector2(x * 16 + 8, y * 16 + 12)
	return Vector2.INF

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 2:   # une partie neuve
		var Sv = load("res://scripts/monde/sauvegarde.gd")
		Sv.effacer(); Sv.effacer_reprise()
		root.get_node("EtatJoueur").reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		return false
	if f == 6:
		e = root.get_node("EtatJoueur"); T = root.get_node("Temps"); R = root.get_node("Reglages")
		S = root.get_node("Sons"); P = root.get_node("Parametres")
		e.faim = 100.0; e.soif = 100.0; e.vie = 100.0
		P.valeurs["volume_ambiance"] = "100"; P.valeurs["volume_effets"] = "100"
		verifier("deux canaux : Effets et Ambiance", AudioServer.get_bus_index("Effets") > 0 and AudioServer.get_bus_index("Ambiance") > 0)
		verifier("l'ambiance est active en jeu", S.ambiance_active)
		jour()
		suivante()
	if f < 6:
		return false
	e.faim = 100.0; e.soif = 100.0; e.vie = 100.0
	match etape:
		1:   # 0. ambiances
			if dt == 120:
				print("0. jour : poids jour %.2f nuit %.2f grotte %.2f" % [S.poids_ambiance("jour"), S.poids_ambiance("nuit"), S.poids_ambiance("grotte")])
				verifier("le jour : la forêt de jour, seule", S.poids_ambiance("jour") > 0.95 and S.poids_ambiance("nuit") < 0.05 and S.poids_ambiance("grotte") == 0.0)
				verifier("le lecteur de jour joue", S._ambiances.jour.playing and not S._ambiances.grotte.playing)
				nuit()
			if dt == 150:
				var p: float = S.poids_ambiance("nuit")
				verifier("au changement d'heure, fondu (pas d'un coup) : nuit %.2f" % p, p > 0.05 and p < 0.95)
			if dt == 260:
				verifier("la nuit : la forêt de nuit", S.poids_ambiance("nuit") > 0.95 and S.poids_ambiance("jour") < 0.05)
				var normal := canal_db("Ambiance")
				paused = true
				garde["db"] = normal
			if dt == 263:
				var ecart: float = garde["db"] - canal_db("Ambiance")
				print("   en pause : ambiance %.1f dB plus bas" % ecart)
				verifier("en pause : l'ambiance moitié moins forte (≈ 6 dB)", absf(ecart - 6.02) < 0.5)
				paused = false
				P.valeurs["volume_ambiance"] = "0"
			if dt == 266:
				verifier("volume de l'ambiance à 0 : canal coupé, effets pas coupés", canal_coupe("Ambiance") and not canal_coupe("Effets"))
				P.valeurs["volume_ambiance"] = "100"
				jour()
				suivante()
		2:   # 1. sol sous les pieds
			if dt == 1:
				var chemin := case_lettre(":")
				var herbe := case_lettre(".", func(l): return l == ".")
				var gue := case_lettre("g")
				var berge := Vector2.INF   # une berge : de l'herbe, avec de l'eau à droite ou en dessous
				var carte: Array = zone().carte
				for y in range(2, carte.size() - 2):
					for x in range(2, carte[y].length() - 2):
						if carte[y][x] == "." and (carte[y][x + 1] == "~" or carte[y + 1][x] == "~") and berge == Vector2.INF:
							berge = Vector2(x * 16 + 8, y * 16 + 8)
				garde["cases"] = [chemin, herbe, gue, berge]
				poser(chemin)
			if dt == 3:
				verifier("sur le chemin : terre (%s)" % heros().surface_sous(), heros().surface_sous() == "terre")
				poser(garde.cases[1])
			if dt == 5:
				verifier("en pleine herbe : herbe (%s)" % heros().surface_sous(), heros().surface_sous() == "herbe")
				poser(garde.cases[3])
			if dt == 7:
				verifier("au bord de l'eau : terre (%s)" % heros().surface_sous(), heros().surface_sous() == "terre")
				poser(garde.cases[2])
			if dt == 10:
				verifier("dans le gué : eau (%s)" % heros().surface_sous(), heros().surface_sous() == "eau")
				poser(garde.cases[1])
				noter()
			if dt == 70:
				verifier("immobile : aucun pas (%d)" % depuis("pas_herbe"), depuis("pas_herbe") == 0)
				Input.action_press("droite")
			if dt == 130:
				Input.action_release("droite")
				var n := depuis("pas_herbe")
				print("1. une seconde de marche dans l'herbe : %d pas" % n)
				verifier("en marchant : des pas dans l'herbe (3 à 10 par seconde)", n >= 3 and n <= 10)
				suivante()
		3:   # 2. cœur, feu
			if dt == 1:
				noter()
				var instinct = get_first_node_in_group("instinct") if get_first_node_in_group("instinct") else current_scene.find_child("Instinct", true, false)
				if instinct == null:
					for n in current_scene.find_children("*", "Node2D", true, false):
						if n.get_script() and n.get_script().get_global_name() == "Instinct":
							instinct = n
				e.instinct = 90.0
				instinct._prochain_battement = 0.0
				instinct._battre(0.0)
				verifier("un battement de cœur → le son du cœur", depuis("coeur") == 1)
				e.instinct = 10.0
				instinct._prochain_battement = 0.0
				instinct._battre(0.0)
				verifier("instinct bas : pas de cœur", depuis("coeur") == 1)
				var feu = get_first_node_in_group("feux")
				garde["feu"] = feu
				poser(feu.global_position + Vector2(0, 24))
				feu.allume = true; feu.combustible = 10000.0
			if dt == 5:
				verifier("feu allumé : il crépite", garde.feu._crepitement.playing)
				verifier("on l'entend jusqu'à 6 cases", absf(garde.feu._crepitement.max_distance - 96.0) < 0.1)
				garde.feu.combustible = 1.0
			if dt == 8:
				verifier("feu qui faiblit : plus bas (%.0f dB)" % garde.feu._crepitement.volume_db, garde.feu._crepitement.volume_db < R.val("sons", "feu_db"))
				garde.feu.allume = false
			if dt == 11:
				verifier("feu éteint : silence", not garde.feu._crepitement.playing)
				suivante()
		4:   # 3. (les sons de Mitis, retirée le 2026-12-14) : on descend dans la Gueule.
			if dt == 1:
				current_scene._changer_zone("gueule", "entree")
				suivante()
		5:   # 4. la Gueule, le jour
			if dt == 120:
				print("4. Gueule : poids grotte %.2f jour %.2f" % [S.poids_ambiance("grotte"), S.poids_ambiance("jour")])
				verifier("sous terre : l'ambiance de grotte, seule", S.poids_ambiance("grotte") > 0.95 and S.poids_ambiance("jour") < 0.05)
				verifier("sur le sol de la grotte : pierre (%s)" % heros().surface_sous(), heros().surface_sous() == "pierre")
				print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
				quit(1 if echecs else 0)
	return false
