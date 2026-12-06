extends Node
## Etat du joueur, independant des scenes.
##
## Vie, faim, soif et sac (inventaire) vivent ici et non dans la scene du heros :
## on peut changer de scene (surface, grotte, et plus tard vue de cote)
## sans rien perdre. Les scenes lisent et modifient cet etat ; elles ne le
## possedent pas. Accessible partout sous le nom EtatJoueur.

signal jauges_changees
signal inventaire_change

const JAUGE_MAX := 100.0

var vie := JAUGE_MAX
var faim := JAUGE_MAX   # 100 = rassasie, 0 = affame
var soif := JAUGE_MAX   # 100 = desaltere, 0 = assoiffe

## Le sac : une liste de places. Chaque place est vide ({}) ou contient {"id": "pierre", "quantite": 3}.
## Nombre de places : reglages.json, section "inventaire". Pile maximale par objet : objets.json.
var sac: Array[Dictionary] = []


func _ready() -> void:
	for i in int(Reglages.val("inventaire", "places")):
		sac.append({})


func modifier_jauges(delta_vie := 0.0, delta_faim := 0.0, delta_soif := 0.0) -> void:
	vie = clampf(vie + delta_vie, 0.0, JAUGE_MAX)
	faim = clampf(faim + delta_faim, 0.0, JAUGE_MAX)
	soif = clampf(soif + delta_soif, 0.0, JAUGE_MAX)
	jauges_changees.emit()


## Combien d'objets de ce type peuvent encore entrer dans le sac.
func place_libre(id: String) -> int:
	var pile := int(Reglages.objet(id).get("pile_max", 20))
	var libre := 0
	for place in sac:
		if place.is_empty():
			libre += pile
		elif place.id == id:
			libre += pile - int(place.quantite)
	return libre


## Range des objets dans le sac : d'abord sur les piles du même objet, puis dans les places vides.
## Renvoie false (et ne range rien) s'il n'y a pas assez de place.
func ajouter_objet(id: String, quantite := 1) -> bool:
	if place_libre(id) < quantite:
		return false
	var pile := int(Reglages.objet(id).get("pile_max", 20))
	for passage in 2:   # passage 0 : piles existantes ; passage 1 : places vides
		for i in sac.size():
			if quantite == 0:
				break
			var place := sac[i]
			if passage == 0 and not place.is_empty() and place.id == id:
				var ajout := mini(quantite, pile - int(place.quantite))
				place.quantite += ajout
				quantite -= ajout
			elif passage == 1 and place.is_empty():
				var ajout := mini(quantite, pile)
				sac[i] = {"id": id, "quantite": ajout}
				quantite -= ajout
	inventaire_change.emit()
	return true


## Nombre total d'objets de ce type dans le sac.
func quantite(id: String) -> int:
	var total := 0
	for place in sac:
		if not place.is_empty() and place.id == id:
			total += int(place.quantite)
	return total


## Retire des objets (en vidant les dernières places d'abord). Renvoie false s'il n'y en a pas assez.
func retirer_objet(id: String, combien := 1) -> bool:
	if quantite(id) < combien:
		return false
	for i in range(sac.size() - 1, -1, -1):
		var place := sac[i]
		if combien == 0 or place.is_empty() or place.id != id:
			continue
		var retrait := mini(combien, int(place.quantite))
		place.quantite -= retrait
		combien -= retrait
		if place.quantite == 0:
			sac[i] = {}
	inventaire_change.emit()
	return true
