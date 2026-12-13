class_name Sauvegarde
## Lit et écrit la sauvegarde de la partie : un fichier JSON dans le dossier de l'utilisateur
## (user://sauvegarde.json). C'est la zone qui rassemble ce qu'il faut sauvegarder (voir Zone.sauvegarder).
## Fiche : docs/fiches/mort_reapparition.md
##
## Un second fichier, la « reprise » (user://reprise.json), est écrit quand le téléphone interrompt le jeu
## ou quand on ferme la fenêtre : il garde aussi la place du héros, et ne sert qu'une fois (effacé une fois relu).

##
## Format (version 2) : le joueur, l'heure, la zone où est le héros, et l'état de chaque zone à part
## ({"version": 2, "joueur", "temps", "zone_actuelle", "zones": {"lisiere": {…}, "gueule": {…}}}).
## L'ancien format (version 1, une seule zone) se relit comme la Lisière. Fiche docs/fiches/passage_grotte.md

const CHEMIN := "user://sauvegarde.json"
const CHEMIN_REPRISE := "user://reprise.json"
## Ce qui n'appartient à aucune zone dans un fichier de version 1.
const CLES_GLOBALES := ["version", "joueur", "temps", "heros", "zone_actuelle", "zones"]

## L'état de chaque zone, gardé en mémoire pendant la partie (celle qu'on a quittée attend ici qu'on revienne).
static var zones := {}


static func existe(chemin := CHEMIN) -> bool:
	return FileAccess.file_exists(chemin)


static func reprise_existe() -> bool:
	return existe(CHEMIN_REPRISE)


## Vrai s'il y a une partie à continuer (sauvegarde des feux ou reprise).
static func partie_existe() -> bool:
	return existe() or reprise_existe()


static func ecrire(donnees: Dictionary, chemin := CHEMIN) -> void:
	var fichier := FileAccess.open(chemin, FileAccess.WRITE)
	if fichier == null:
		push_error("Impossible d'écrire la sauvegarde : %s" % chemin)
		return
	fichier.store_string(JSON.stringify(donnees, "\t"))


## Change seulement la difficulté dans la sauvegarde existante (sans sauvegarder le reste de la partie :
## sinon, changer la difficulté permettrait de sauvegarder n'importe où). La reprise aussi, s'il y en a une.
static func ecrire_difficulte(difficulte: String) -> void:
	for chemin in [CHEMIN, CHEMIN_REPRISE]:
		if not existe(chemin):
			continue
		var donnees := lire(chemin)
		if donnees.has("joueur"):
			donnees.joueur["difficulte"] = difficulte
			ecrire(donnees, chemin)


## Retient l'état des zones d'une partie lue (version 1 : tout est la Lisière) ; une partie vide efface tout.
static func memoriser(donnees: Dictionary) -> void:
	zones = {}
	if donnees.has("zones"):
		zones = donnees.zones.duplicate(true)
	elif not donnees.is_empty():
		var lisiere := {}
		for cle in donnees:
			if not cle in CLES_GLOBALES:
				lisiere[cle] = donnees[cle]
		zones["lisiere"] = lisiere


## La partie complète à écrire : le joueur, l'heure, la zone où est le héros et toutes les zones.
static func partie(zone_actuelle: String) -> Dictionary:
	return {
		"version": 2,
		"joueur": EtatJoueur.vers_dict(),
		"temps": {"secondes": Temps.secondes, "total": Temps.total},
		"zone_actuelle": zone_actuelle,
		"zones": zones,
	}


## L'état d'une zone dans un fichier (pour les tests et les vérifications), quel que soit son format.
static func lire_zone(nom := "lisiere", chemin := CHEMIN) -> Dictionary:
	var donnees := lire(chemin)
	if donnees.has("zones"):
		return donnees.zones.get(nom, {})
	return donnees if nom == "lisiere" else {}


static func lire(chemin := CHEMIN) -> Dictionary:
	var lu = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	return lu if lu is Dictionary else {}


static func effacer(chemin := CHEMIN) -> void:
	if existe(chemin):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))


static func effacer_reprise() -> void:
	effacer(CHEMIN_REPRISE)


## Nouvelle partie : efface la sauvegarde (et la reprise), remet le joueur et l'heure à zéro, puis lance la scène du jeu.
## Appelée par F9 (main.gd) et par le menu principal (menu.gd), qui donne la difficulté choisie.
static func nouvelle_partie(arbre: SceneTree, difficulte := "") -> void:
	effacer()
	effacer_reprise()
	zones = {}
	EtatJoueur.reinitialiser()
	if difficulte != "":
		EtatJoueur.difficulte = difficulte
	Temps.secondes = Reglages.val("temps", "heure_depart_s")
	Temps.total = 0.0
	arbre.change_scene_to_file("res://scenes/main.tscn")
