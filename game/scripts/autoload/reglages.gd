extends Node
## Lit game/data/reglages.json, objets.json, difficulte.json et recettes.json au démarrage.
## Utilisation partout : Reglages.val("heros", "vitesse_marche"), Reglages.objet("pierre"), Reglages.source("caillou")

const CHEMIN := "res://data/reglages.json"
const CHEMIN_OBJETS := "res://data/objets.json"
const CHEMIN_DIFFICULTE := "res://data/difficulte.json"
const CHEMIN_RECETTES := "res://data/recettes.json"

var donnees: Dictionary = {}
var objets: Dictionary = {}       # contenu de objets.json : "objets" et "sources"
var difficultes: Dictionary = {}  # contenu de difficulte.json
var recettes: Array = []          # les recettes de recettes.json, dans l'ordre
var au_feu: Array = []            # ce qui se cuit au feu (recettes.json, « au_feu ») : { cru, nombre, donne }


func _ready() -> void:
	donnees = _lire(CHEMIN)
	objets = _lire(CHEMIN_OBJETS)
	difficultes = _lire(CHEMIN_DIFFICULTE)
	var lues := _lire(CHEMIN_RECETTES)
	recettes = lues.get("recettes", [])
	au_feu = lues.get("au_feu", [])


## Les recettes qui se fabriquent à la main (onglet « Fabriquer » du sac).
func recettes_a_la_main() -> Array:
	return recettes.filter(func(r): return r.get("a_la_main", false))


## Les recettes de l'établi (onglet « Établi », près d'un établi).
func recettes_etabli() -> Array:
	return recettes.filter(func(r): return r.get("etabli", false))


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
