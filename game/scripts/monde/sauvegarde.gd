class_name Sauvegarde
## Lit et écrit la sauvegarde de la partie : un fichier JSON dans le dossier de l'utilisateur
## (user://sauvegarde.json). C'est la zone qui rassemble ce qu'il faut sauvegarder (voir Zone.sauvegarder).
## Fiche : docs/fiches/mort_reapparition.md

const CHEMIN := "user://sauvegarde.json"


static func existe() -> bool:
	return FileAccess.file_exists(CHEMIN)


static func ecrire(donnees: Dictionary) -> void:
	var fichier := FileAccess.open(CHEMIN, FileAccess.WRITE)
	if fichier == null:
		push_error("Impossible d'écrire la sauvegarde : %s" % CHEMIN)
		return
	fichier.store_string(JSON.stringify(donnees, "\t"))


## Change seulement la difficulté dans la sauvegarde existante (sans sauvegarder le reste de la partie :
## sinon, changer la difficulté permettrait de sauvegarder n'importe où).
static func ecrire_difficulte(difficulte: String) -> void:
	if not existe():
		return
	var donnees := lire()
	if donnees.has("joueur"):
		donnees.joueur["difficulte"] = difficulte
		ecrire(donnees)


static func lire() -> Dictionary:
	var lu = JSON.parse_string(FileAccess.get_file_as_string(CHEMIN))
	return lu if lu is Dictionary else {}


static func effacer() -> void:
	if existe():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CHEMIN))


## Nouvelle partie : efface la sauvegarde, remet le joueur et l'heure à zéro, puis lance la scène du jeu.
## Appelée par F9 (main.gd) et par le menu principal (menu.gd), qui donne la difficulté choisie.
static func nouvelle_partie(arbre: SceneTree, difficulte := "") -> void:
	effacer()
	EtatJoueur.reinitialiser()
	if difficulte != "":
		EtatJoueur.difficulte = difficulte
	Temps.secondes = Reglages.val("temps", "heure_depart_s")
	Temps.total = 0.0
	arbre.change_scene_to_file("res://scenes/main.tscn")
