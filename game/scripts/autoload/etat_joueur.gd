extends Node
## Etat du joueur, independant des scenes.
##
## Vie, faim, soif et inventaire vivent ici et non dans la scene du heros :
## on peut changer de scene (surface, grotte, et plus tard vue de cote)
## sans rien perdre. Les scenes lisent et modifient cet etat ; elles ne le
## possedent pas. Accessible partout sous le nom EtatJoueur.

signal jauges_changees
signal inventaire_change

const JAUGE_MAX := 100.0

var vie := JAUGE_MAX
var faim := JAUGE_MAX   # 100 = rassasie, 0 = affame
var soif := JAUGE_MAX   # 100 = desaltere, 0 = assoiffe

## Objets possedes : identifiant -> quantite. Exemple : {"baie": 3}
var inventaire: Dictionary = {}


func modifier_jauges(delta_vie := 0.0, delta_faim := 0.0, delta_soif := 0.0) -> void:
	vie = clampf(vie + delta_vie, 0.0, JAUGE_MAX)
	faim = clampf(faim + delta_faim, 0.0, JAUGE_MAX)
	soif = clampf(soif + delta_soif, 0.0, JAUGE_MAX)
	jauges_changees.emit()


func ajouter_objet(id: String, quantite := 1) -> void:
	inventaire[id] = inventaire.get(id, 0) + quantite
	inventaire_change.emit()


func retirer_objet(id: String, quantite := 1) -> bool:
	if inventaire.get(id, 0) < quantite:
		return false
	inventaire[id] -= quantite
	if inventaire[id] == 0:
		inventaire.erase(id)
	inventaire_change.emit()
	return true
