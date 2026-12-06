extends Node
## Lit game/data/reglages.json au démarrage.
## Utilisation partout : Reglages.val("heros", "vitesse_marche")

const CHEMIN := "res://data/reglages.json"

var donnees: Dictionary = {}


func _ready() -> void:
	var texte := FileAccess.get_file_as_string(CHEMIN)
	var lu = JSON.parse_string(texte)
	if lu is Dictionary:
		donnees = lu
	else:
		push_error("Impossible de lire %s : vérifie les virgules et les guillemets." % CHEMIN)


## Renvoie un réglage numérique. Exemple : val("lapin", "vitesse_fuite").
func val(section: String, cle: String) -> float:
	return float(donnees.get(section, {}).get(cle, 0.0))
