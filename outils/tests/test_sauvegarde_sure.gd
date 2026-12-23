extends SceneTree
## Teste ce qui protège la partie : l'état des objets gardé dans le baluchon (torche entamée, eau de la gourde), la
## reprise ou la sauvegarde illisibles, le bandage qui ne passe pas d'une partie à l'autre, deux messages à la suite.
var f := 0
var echecs := 0
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
func ecrire(chemin: String, texte: String) -> void:
	var fichier := FileAccess.open(chemin, FileAccess.WRITE)
	fichier.store_string(texte)
	fichier.close()
func place(e, id: String) -> Dictionary:
	for p in e.sac:
		if not p.is_empty() and p.id == id:
			return p
	return {}
func _process(_d) -> bool:
	f += 1
	if f != 20:
		return false
	var S = load("res://scripts/monde/sauvegarde.gd")
	var e = root.get_node("EtatJoueur")
	var h = get_first_node_in_group("heros")
	var z = h.zone
	# 1. Le baluchon garde l'état des objets, même après sauvegarde et relecture.
	e.difficulte = "moyen"
	for i in e.sac.size(): e.sac[i] = {}
	e.sac[0] = {"id": "torche", "quantite": 1, "reste": 42.0, "allumee": false}
	e.sac[1] = {"id": "gourde", "quantite": 1, "eau": 2, "bouillie": true}
	e.sac[2] = {"id": "bois", "quantite": 7}
	e.faim = 5.0; e.soif = 90.0
	z.mourir()
	verifier("moyen : faim et soif à 50 après la mort", e.faim == 50.0 and e.soif == 50.0)
	verifier("mort : le sac est vide", e.quantite("bois") == 0 and e.quantite("torche") == 0)
	z.sauvegarder()
	var contenu: Array = S.lire_zone("lisiere").baluchon.contenu
	for objet in contenu:
		objet.quantite = int(objet.quantite)
	z._baluchon.contenu = contenu   # comme relu dans la sauvegarde
	z._baluchon.interagir()
	verifier("la torche entamée le reste", is_equal_approx(float(place(e, "torche").get("reste", -1.0)), 42.0))
	verifier("la gourde garde son eau bouillie", int(place(e, "gourde").get("eau", 0)) == 2 and place(e, "gourde").get("bouillie", false))
	verifier("les 7 bois sont repris", e.quantite("bois") == 7)
	# 2. Écriture : pas de fichier .tmp oublié ; dossier absent : l'échec est annoncé.
	verifier("pas de fichier .tmp", not FileAccess.file_exists("user://sauvegarde.json.tmp"))
	verifier("une écriture impossible renvoie faux", not S.ecrire({"a": 1}, "user://dossier_absent/x.json"))
	# 3. Reprise illisible : on relit la sauvegarde du feu, et la reprise ne sert qu'une fois.
	e.faim = 55.0
	z.sauvegarder()
	e.faim = 10.0
	e.soin_reste = 3.0
	ecrire("user://reprise.json", "{ coupé")
	current_scene._lire_partie()
	verifier("reprise illisible : la sauvegarde sert", absf(e.faim - 55.0) < 1.0)
	verifier("la reprise est effacée", not S.reprise_existe())
	verifier("le bandage ne continue pas dans la partie relue", e.soin_reste == 0.0)
	# 4. Sauvegarde illisible : mise de côté, pas écrasée.
	ecrire("user://sauvegarde.json", "{ abîmé")
	current_scene._lire_partie()
	verifier("sauvegarde illisible gardée de côté", FileAccess.get_file_as_string("user://sauvegarde_abimee.json") == "{ abîmé" and not S.existe())
	# 5. Deux messages à la suite ne se recouvrent pas.
	h._messages.clear()
	e.message.emit("Feu allumé", Color.WHITE)
	e.message.emit("Partie sauvegardée", Color.WHITE)
	verifier("deux messages : deux lignes", h._messages[1].pos.y - h._messages[0].pos.y >= 8.0)
	quit(echecs)
	return true
