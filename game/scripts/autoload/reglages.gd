extends Node
## Lit game/data/reglages.json et game/data/objets.json au démarrage.
## Utilisation partout : Reglages.val("heros", "vitesse_marche"), Reglages.objet("pierre"), Reglages.source("caillou")

const CHEMIN := "res://data/reglages.json"
const CHEMIN_OBJETS := "res://data/objets.json"
const CHEMIN_DIFFICULTE := "res://data/difficulte.json"

var donnees: Dictionary = {}
var objets: Dictionary = {}       # contenu de objets.json : "objets" et "sources"
var difficultes: Dictionary = {}  # contenu de difficulte.json


func _ready() -> void:
	donnees = _lire(CHEMIN)
	objets = _lire(CHEMIN_OBJETS)
	difficultes = _lire(CHEMIN_DIFFICULTE)


## Un réglage de la difficulté choisie (reglages.json, survie → difficulte). Exemple : difficulte("risque_eau")
func difficulte(cle: String) -> float:
	return float(difficultes.get(EtatJoueur.difficulte, {}).get(cle, 0.0))


## Difficulté d'une nouvelle partie (reglages.json, survie.difficulte).
func difficulte_depart() -> String:
	return donnees.get("survie", {}).get("difficulte", "moyen")


func _lire(chemin: String) -> Dictionary:
	var lu = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if lu is Dictionary:
		return lu
	push_error("Impossible de lire %s : vérifie les virgules et les guillemets." % chemin)
	return {}


## La fiche d'un objet (nom, pluriel, pile_max). Exemple : objet("pierre").nom
func objet(id: String) -> Dictionary:
	return objets.get("objets", {}).get(id, {})


## Ce que donne une source à récolter (donne, quantite, repousse_jours). Exemple : source("caillou")
func source(id: String) -> Dictionary:
	return objets.get("sources", {}).get(id, {})


## Renvoie un réglage numérique. Exemple : val("lapin", "vitesse_fuite").
func val(section: String, cle: String) -> float:
	return float(donnees.get(section, {}).get(cle, 0.0))
