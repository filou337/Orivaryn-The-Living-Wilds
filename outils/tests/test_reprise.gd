extends SceneTree
## Teste la sauvegarde d'interruption (fiche docs/fiches/mort_reapparition.md) : le téléphone met le jeu en
## arrière-plan (reprise écrite, pause), il revient (reprise effacée), la fenêtre se ferme (reprise écrite),
## on relance (on reprend sur place avec le sac, puis la reprise est effacée) ; pas de reprise pendant la mort ;
## un feu efface une reprise plus ancienne ; « Nouvelle partie » efface tout.
var f := 0
var t0 := 0
var etape := 0
var h; var e; var principal
var place := Vector2.ZERO
var avant_feux := ""
var echecs := 0
var S   # la classe Sauvegarde, chargée une fois le jeu lancé (pas connue à la compilation du test)

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)   # compté comme une erreur par lancer_tests.sh

func suivante():
	etape += 1; t0 = f

func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 2:   # on part d'une partie neuve, sans sauvegarde ni reprise
		S = load("res://scripts/monde/sauvegarde.gd")
		S.effacer()
		S.effacer_reprise()
		change_scene_to_file("res://scenes/main.tscn")
		return false
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); principal = current_scene
		e.difficulte = "moyen"
		for i in e.sac.size(): e.sac[i] = {}
		e.ajouter_objet("bois", 3)
		h.position += Vector2(40, 24)   # loin du point de départ
		place = h.position
		suivante()
		return false
	# 1. Le téléphone met le jeu en arrière-plan : reprise écrite, pas la sauvegarde des feux, jeu en pause.
	if etape == 1 and dt == 2:
		principal.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		verifier("arrière-plan : reprise écrite", S.reprise_existe())
		verifier("arrière-plan : sauvegarde des feux pas écrite", not S.existe())
		verifier("arrière-plan : jeu en pause", paused)
		var lu: Dictionary = S.lire(S.CHEMIN_REPRISE)
		verifier("reprise : place du héros gardée", lu.has("heros") and Vector2(lu.heros.x, lu.heros.y) == place)
		verifier("menu : « Continuer » proposé", S.partie_existe())
		suivante()
	# 2. Il revient dans le jeu : la reprise ne sert plus.
	if etape == 2 and dt == 2:
		principal.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		verifier("retour : reprise effacée", not S.reprise_existe())
		verifier("retour : toujours en pause (Paramètres ouverts)", paused)
		paused = false
		suivante()
	# 3. Pendant la mort, pas de reprise.
	if etape == 3 and dt == 2:
		e.en_vie = false
		principal.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		verifier("mort : pas de reprise", not S.reprise_existe())
		e.en_vie = true
		suivante()
	# 4. Un feu sauvegarde : une reprise plus ancienne est effacée.
	if etape == 4 and dt == 2:
		principal.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		principal._zone.sauvegarder()
		verifier("feu : la reprise plus ancienne est effacée", not S.reprise_existe())
		avant_feux = FileAccess.get_file_as_string(S.CHEMIN)
		suivante()
	# 5. On ferme la fenêtre (reprise), puis on relance la partie.
	if etape == 5 and dt == 2:
		e.ajouter_objet("bois", 2)   # ramassé après le feu : seule la reprise le connaît
		principal.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		verifier("fermer la fenêtre : reprise écrite", S.reprise_existe())
		e.reinitialiser()   # comme un jeu relancé : l'état du joueur repart de zéro
		change_scene_to_file("res://scenes/main.tscn")
		suivante()
	if etape == 6 and dt == 10:
		h = get_first_node_in_group("heros")
		verifier("relance : le héros est là où il était", h.position == place)
		verifier("relance : le sac est celui de la reprise (5 bois)", e.quantite("bois") == 5)
		verifier("relance : la reprise est effacée (elle ne sert qu'une fois)", not S.reprise_existe())
		verifier("relance : la sauvegarde des feux n'a pas changé",
			FileAccess.get_file_as_string(S.CHEMIN) == avant_feux)
		suivante()
	# 7. Sans reprise, on repart du dernier feu (ou du départ) comme avant.
	if etape == 7 and dt == 2:
		e.reinitialiser()
		change_scene_to_file("res://scenes/main.tscn")
		suivante()
	if etape == 8 and dt == 10:
		h = get_first_node_in_group("heros")
		verifier("sans reprise : pas sur place", h.position != place)
		verifier("sans reprise : le sac du feu (3 bois)", e.quantite("bois") == 3)
		principal = current_scene
		principal.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		paused = false
		S.nouvelle_partie(self)
		verifier("nouvelle partie : tout est effacé", not S.existe() and not S.reprise_existe())
		suivante()
	if etape == 9 and dt == 5:
		print("Terminé : %d échec(s)" % echecs)
		quit(1 if echecs > 0 else 0)
	return false
