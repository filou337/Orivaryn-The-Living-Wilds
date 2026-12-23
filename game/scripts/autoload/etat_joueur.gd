extends Node
## Etat du joueur, independant des scenes.
## Fiches : docs/fiches/jauges_survie.md, docs/fiches/recolte.md, docs/fiches/mort_reapparition.md
##
## Vie, faim, soif, maladie et sac (inventaire) vivent ici et non dans la scene du heros :
## on peut changer de scene (surface, grotte, et plus tard vue de cote)
## sans rien perdre. Les scenes lisent et modifient cet etat ; elles ne le
## possedent pas. Accessible partout sous le nom EtatJoueur.

signal jauges_changees
signal inventaire_change
## Un petit message à afficher au-dessus du heros (« +30 soif », « Malade ! »…).
signal message(texte: String, couleur: Color)
## La vie vient de tomber a 0.
signal mort

const ABRICOT := Color("F0BE86")
const PAPIER := Color("F9F6EF")
const VERT := Color("A7B067")

const JAUGE_MAX := 100.0

var vie := JAUGE_MAX
var faim := JAUGE_MAX   # 100 = rassasie, 0 = affame
var soif := JAUGE_MAX   # 100 = desaltere, 0 = assoiffe
## Secondes de jeu de maladie restantes (0 = pas malade).
var malade := 0.0
## Le heros court-il en ce moment ? (donne par le heros : la course fait baisser faim et soif plus vite)
var en_course := false
## Vrai pendant une roulade (et juste après un coup) : les loups et l'ours ne le touchent pas. Fiche docs/fiches/roulade.md
var invulnerable := false
## Vrai pendant une partie ; faux dans le menu principal (faim et soif ne baissent pas). Réglé par les scènes.
var en_jeu := false
## L'instinct (0 à 100) : jauge invisible, calculée par l'interface (instinct.gd). Pas sauvegardée.
var instinct := 0.0
## "facile", "moyen" ou "difficile" (difficulte.json). Modifiable a tout moment dans les parametres.
var difficulte := "moyen"
## Faux pendant la mort (les jauges ne bougent plus jusqu'a la reapparition).
var en_vie := true
## Le heros est-il dans le cercle d'un feu allume ? (donne par le heros : la vie y remonte plus vite)
var pres_du_feu := false
## Identifiant du dernier feu allume ou nourri : on y reapparait. "" : aucun (on reapparait au depart).
var dernier_feu := ""
## La zone de ce dernier feu ("lisiere" ou "gueule"). Fiche docs/fiches/passage_grotte.md
var zone_feu := "lisiere"
## Malus apres la mort : la vie maximale est reduite, puis remonte a 100 pendant malus_duree secondes.
var vie_max := JAUGE_MAX
var malus_reste := 0.0
var malus_duree := 0.0
var malus_vie_depart := JAUGE_MAX

## Le sac : une liste de places. Chaque place est vide ({}) ou contient {"id": "pierre", "quantite": 3}.
## Nombre de places : reglages.json, section "inventaire". Pile maximale par objet : objets.json.
var sac: Array[Dictionary] = []
## Les deux mains (fiche docs/fiches/torche.md) : chacune est une place, comme dans le sac.
## Une torche : {"id": "torche", "quantite": 1, "reste": secondes qu'elle peut encore brûler, "allumee": vrai/faux}.
var mains := {"gauche": {}, "droite": {}}
## > 0 : les dégâts du coup en cours sont imposés (une flèche : ceux de l'arc, fiche docs/fiches/arc.md).
var degats_force := -1.0
## Le bandage en cours (fiche docs/fiches/cuisine_soins.md) : secondes de soin qui restent (0 : aucun).
var soin_reste := 0.0


func _ready() -> void:
	difficulte = Reglages.difficulte_depart()
	for i in int(Reglages.val("inventaire", "places")):
		sac.append({})


## Chaque image : faim et soif baissent ; la vie baisse si l'une est vide, remonte si les deux vont bien.
func _process(delta: float) -> void:
	if not en_vie or not en_jeu:
		return
	if malus_reste > 0.0:
		malus_reste = maxf(malus_reste - delta, 0.0)
		vie_max = lerpf(JAUGE_MAX, malus_vie_depart, malus_reste / malus_duree)
	var dt := Temps.delta_jeu
	var jour := Temps.duree_jour()
	var vitesse := 1.0
	if en_course:
		vitesse *= _r("facteur_course")
	if malade > 0.0:
		vitesse *= _r("facteur_malade")
		malade = maxf(malade - dt, 0.0)
	var perte_vie := 0.0
	if faim <= 0.0:
		perte_vie += 1.0
	if soif <= 0.0:
		perte_vie += 1.0
	var delta_vie := -perte_vie * JAUGE_MAX / (_r("vie_perte_jours") * jour) * dt
	if faim > _r("seuil_soin") and soif > _r("seuil_soin"):
		delta_vie = JAUGE_MAX / (_r("vie_soin_jours") * jour) * dt
		if pres_du_feu:
			delta_vie *= Reglages.val("feu", "facteur_soin")
	modifier_jauges(delta_vie,
		-JAUGE_MAX / (_r("faim_jours") * jour) * vitesse * dt,
		-JAUGE_MAX / (_r("soif_jours") * jour) * vitesse * dt)
	_bruler_torches(dt)
	_soigner_peu_a_peu(delta)
	_verifier_mort()   # (si la vie a été mise à 0 directement, sans modifier_jauges)


## Les torches allumées tenues en main s'usent ; usée jusqu'au bout, une torche disparaît.
func _bruler_torches(dt: float) -> void:
	for main in mains:
		var place: Dictionary = mains[main]
		if place.get("allumee", false):
			place.reste = float(place.reste) - dt
			if place.reste <= 0.0:
				mains[main] = {}
				message.emit("La torche s'éteint", ABRICOT)
				inventaire_change.emit()


## Faim ou soif sous le seuil bas : le heros marche moins vite et ne peut plus courir.
func est_affaibli() -> bool:
	return faim < _r("seuil_bas") or soif < _r("seuil_bas")


## Une gorgee d'eau de riviere. Petit risque de tomber malade (selon la difficulte).
## propre : l'eau froide et claire d'un bassin de la Gueule, sans aucun risque (fiche docs/fiches/gueule.md).
func boire(propre := false) -> void:
	if soif >= JAUGE_MAX:
		message.emit("Plus soif", PAPIER)
		return
	var gorgee := _r("gorgee_soif")
	modifier_jauges(0.0, 0.0, gorgee)
	message.emit("+%d soif" % int(gorgee), PAPIER)
	if not propre and randf() < Reglages.difficulte("risque_eau"):
		tomber_malade()


func tomber_malade() -> void:
	malade = _r("malade_jours") * Temps.duree_jour()
	message.emit("Malade !", VERT)
	jauges_changees.emit()


## Peut-on manger cet objet ?
func est_mangeable(id: String) -> bool:
	return Reglages.objet(id).has("nourrit")


## Mange un objet du sac. Renvoie false s'il n'y en a pas, ou s'il ne se mange pas.
func manger(id: String) -> bool:
	if not est_mangeable(id) or not retirer_objet(id, 1):
		return false
	if Reglages.objet(id).get("toxique", false):
		tomber_malade()   # le luisant : toujours malade, et il ne nourrit pas (fiche docs/fiches/gueule.md)
		return true
	var nourrit: Dictionary = Reglages.objet(id).nourrit
	modifier_jauges(float(nourrit.get("vie", 0)), float(nourrit.get("faim", 0)), float(nourrit.get("soif", 0)))
	var texte := "+%d faim" % int(nourrit.get("faim", 0))
	if int(nourrit.get("soif", 0)) > 0:
		texte += "  +%d soif" % int(nourrit.soif)
	if int(nourrit.get("vie", 0)) > 0:
		texte += "  +%d vie" % int(nourrit.vie)
	message.emit(texte, PAPIER)
	# Crue (viande) : même risque d'être malade que l'eau non bouillie.
	if Reglages.objet(id).get("crue", false) and randf() < Reglages.difficulte("risque_eau"):
		tomber_malade()
	return true


## A la mort : retire du sac ce qui est perdu, selon la difficulte (facile : on garde la moitie de chaque
## pile, arrondie au-dessus). Renvoie ce qui va dans le baluchon ([] si tout est perdu, en difficile).
func vider_sac_a_la_mort() -> Array:
	var part := Reglages.difficulte("part_gardee")
	var recuperable := Reglages.difficulte("recuperable") > 0.0
	var laisse := []
	for i in sac.size():
		var place := sac[i]
		if place.is_empty():
			continue
		var garde := ceili(int(place.quantite) * part)
		var perdu := int(place.quantite) - garde
		if perdu > 0 and recuperable:
			var perdue := place.duplicate()   # avec son état : ce qui reste à la torche, l'eau de la gourde
			perdue.quantite = perdu
			laisse.append(perdue)
		if garde == 0:
			sac[i] = {}
		else:
			place.quantite = garde
	# Ce qu'on tient compte comme le sac (une torche : 1 objet ; elle s'éteint).
	for main in mains:
		var tenu: Dictionary = mains[main]
		if tenu.is_empty():
			continue
		if tenu.has("allumee"):
			tenu.allumee = false
		if ceili(int(tenu.quantite) * part) == 0:
			if recuperable:
				laisse.append(tenu.duplicate())
			mains[main] = {}
	inventaire_change.emit()
	return laisse


## Reapparition au feu : faim et soif selon la difficulte, maladie effacee, vie maximale reduite (malus qui s'estompe).
func reapparaitre() -> void:
	instinct = 0.0
	soin_reste = 0.0
	malus_vie_depart = Reglages.difficulte("vie_max_apres_mort")
	malus_duree = maxf(Reglages.difficulte("malus_duree_s"), 1.0)
	malus_reste = malus_duree
	vie_max = malus_vie_depart
	vie = vie_max
	faim = Reglages.difficulte("faim_soif_apres_mort")   # pas pleines : mourir ne doit pas servir à se nourrir
	soif = faim
	malade = 0.0
	en_vie = true
	jauges_changees.emit()


## Nouvelle partie : tout est remis a zero.
func reinitialiser() -> void:
	difficulte = Reglages.difficulte_depart()
	instinct = 0.0
	vie = JAUGE_MAX
	faim = JAUGE_MAX
	soif = JAUGE_MAX
	malade = 0.0
	vie_max = JAUGE_MAX
	malus_reste = 0.0
	soin_reste = 0.0
	dernier_feu = ""
	zone_feu = "lisiere"
	en_vie = true
	for i in sac.size():
		sac[i] = {}
	mains = {"gauche": {}, "droite": {}}
	inventaire_change.emit()


## Pour la sauvegarde.
func vers_dict() -> Dictionary:
	return {"difficulte": difficulte, "vie": vie, "faim": faim, "soif": soif, "malade": malade, "sac": sac, "mains": mains, "dernier_feu": dernier_feu, "zone_feu": zone_feu,
		"vie_max": vie_max, "malus_reste": malus_reste, "malus_duree": malus_duree, "malus_vie_depart": malus_vie_depart}


func depuis_dict(donnees: Dictionary) -> void:
	soin_reste = 0.0   # un bandage commencé dans la partie d'avant ne continue pas dans celle-ci
	instinct = 0.0
	vie = float(donnees.get("vie", JAUGE_MAX))
	faim = float(donnees.get("faim", JAUGE_MAX))
	soif = float(donnees.get("soif", JAUGE_MAX))
	malade = float(donnees.get("malade", 0.0))
	dernier_feu = donnees.get("dernier_feu", "")
	zone_feu = donnees.get("zone_feu", "lisiere")
	difficulte = donnees.get("difficulte", Reglages.difficulte_depart())
	vie_max = float(donnees.get("vie_max", JAUGE_MAX))
	malus_reste = float(donnees.get("malus_reste", 0.0))
	malus_duree = float(donnees.get("malus_duree", 0.0))
	malus_vie_depart = float(donnees.get("malus_vie_depart", JAUGE_MAX))
	var places: Array = donnees.get("sac", [])
	for i in sac.size():
		sac[i] = {}
		if i < places.size() and not places[i].is_empty():
			sac[i] = _place_lue(places[i])
	var tenus: Dictionary = donnees.get("mains", {})
	for main in mains:
		mains[main] = _place_lue(tenus.get(main, {}))
	en_vie = true
	inventaire_change.emit()
	jauges_changees.emit()


func _r(cle: String) -> float:
	return Reglages.val("survie", cle)


func modifier_jauges(delta_vie := 0.0, delta_faim := 0.0, delta_soif := 0.0) -> void:
	vie = clampf(vie + delta_vie, 0.0, vie_max)
	faim = clampf(faim + delta_faim, 0.0, JAUGE_MAX)
	soif = clampf(soif + delta_soif, 0.0, JAUGE_MAX)
	jauges_changees.emit()
	_verifier_mort()


## La mort se décide tout de suite, quand la vie tombe à 0 : sinon, à l'image suivante, la vie qui remonte
## (héros nourri et désaltéré) la faisait repasser au-dessus de 0 et un coup mortel ne tuait pas (beta-test n°2).
func _verifier_mort() -> void:
	if vie <= 0.0 and en_vie and en_jeu:
		en_vie = false
		mort.emit()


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


## Une place relue dans la sauvegarde : le JSON rend des décimaux, la quantité redevient un entier.
func _place_lue(place: Dictionary) -> Dictionary:
	if place.is_empty():
		return {}
	var copie := place.duplicate()
	copie.quantite = int(place.quantite)
	return copie


## Une place qui ne s'empile pas et garde son état : une torche (ce qui lui reste), une gourde (son eau).
static func est_unique(place: Dictionary) -> bool:
	return place.has("reste") or place.has("eau")


## Range une place entière (une torche, avec ce qui lui reste) dans le sac. Renvoie false si le sac est plein.
func ajouter_place(place: Dictionary) -> bool:
	if not est_unique(place):
		return ajouter_objet(place.id, int(place.quantite))
	for i in sac.size():
		if sac[i].is_empty():
			sac[i] = place
			inventaire_change.emit()
			return true
	return false


## Le nom de l'icône d'une place : une torche éteinte a la sienne ; la gourde : vide, d'eau, d'eau bouillie.
func icone(place: Dictionary) -> String:
	if place.get("id", "") == "gourde" and int(place.get("eau", 0)) > 0:
		return "gourde_bouillie" if place.get("bouillie", false) else "gourde_eau"
	return place.id + "_eteinte" if place.has("allumee") and not place.allumee else place.id


# --- Cuisine et soins (fiche docs/fiches/cuisine_soins.md, réglages : section « cuisine ») ----------------------

func _rc(cle: String) -> float:
	return Reglages.val("cuisine", cle)


## La place de la gourde dans le sac (-1 : pas de gourde).
func place_gourde() -> int:
	for i in sac.size():
		if sac[i].get("id", "") == "gourde":
			return i
	return -1


## La gourde peut-elle encore prendre de l'eau ?
func gourde_a_remplir() -> bool:
	var i := place_gourde()
	return i != -1 and int(sac[i].get("eau", 0)) < int(_rc("gorgees_gourde"))


## Remplit la gourde à la rivière : l'eau de la rivière n'est pas bouillie (toute l'eau redevient non bouillie).
## propre : à un bassin de la Gueule, l'eau est propre : la gourde compte comme bouillie (fiche docs/fiches/gueule.md).
func remplir_gourde(propre := false) -> bool:
	if not gourde_a_remplir():
		return false
	var gourde := sac[place_gourde()]
	gourde["eau"] = int(_rc("gorgees_gourde"))
	gourde["bouillie"] = propre
	message.emit("Gourde remplie", PAPIER)
	inventaire_change.emit()
	return true


## Une gorgée de la gourde (bouton « Boire » du sac) : bouillie, aucun risque.
func boire_gourde() -> bool:
	var i := place_gourde()
	if i == -1 or int(sac[i].get("eau", 0)) <= 0:
		return false
	if soif >= JAUGE_MAX:
		message.emit("Plus soif", PAPIER)
		return false
	var gourde := sac[i]
	var bouillie: bool = gourde.get("bouillie", false)
	gourde["eau"] = int(gourde.eau) - 1
	if gourde.eau <= 0:
		gourde.erase("eau")
		gourde.erase("bouillie")
	var gorgee := _r("gorgee_soif")
	modifier_jauges(0.0, 0.0, gorgee)
	message.emit("+%d soif" % int(gorgee), PAPIER)
	if not bouillie and randf() < Reglages.difficulte("risque_eau"):
		tomber_malade()
	inventaire_change.emit()
	return true


## L'eau de la gourde bout (au feu).
func bouillir_gourde() -> void:
	var i := place_gourde()
	if i != -1 and int(sac[i].get("eau", 0)) > 0:
		sac[i]["bouillie"] = true
		message.emit("Eau bouillie", PAPIER)
		inventaire_change.emit()


## Ce qu'on peut faire au feu avec ce qu'on a : [{ "type": "cuire" / "bouillir", "icone", "cru"… }], dans l'ordre.
func choses_au_feu() -> Array:
	var liste := []
	for entree in Reglages.au_feu:
		if quantite(entree.cru) >= int(entree.nombre):
			liste.append({"type": "cuire", "icone": entree.cru, "entree": entree})
	var i := place_gourde()
	if i != -1 and int(sac[i].get("eau", 0)) > 0 and not sac[i].get("bouillie", false):
		liste.append({"type": "bouillir", "icone": "gourde_eau"})
	return liste


## Cuit un morceau : retire le cru, donne le cuit. Renvoie false s'il n'y a plus de cru (ou pas de place).
func cuire(entree: Dictionary) -> bool:
	var nombre := int(entree.nombre)
	if not retirer_objet(entree.cru, nombre):
		return false
	if not ajouter_objet(entree.donne, 1):
		ajouter_objet(entree.cru, nombre)
		message.emit("Sac plein", ABRICOT)
		return false
	message.emit("+1 " + str(Reglages.objet(entree.donne).get("nom", entree.donne)), PAPIER)
	return true


## Un bandage (bouton « Soigner » du sac) : la vie remonte doucement.
func soigner() -> bool:
	if vie >= vie_max:
		message.emit("Pas blessé", PAPIER)
		return false
	if not retirer_objet("bandage", 1):
		return false
	soin_reste = _rc("bandage_s")
	message.emit("Bandage", PAPIER)
	return true


## Courir, frapper, être touché : le soin s'arrête (ce qui est soigné le reste).
func arreter_soin() -> void:
	soin_reste = 0.0


func _soigner_peu_a_peu(delta: float) -> void:
	if soin_reste <= 0.0:
		return
	if en_course:
		arreter_soin()
		return
	var pas := minf(delta, soin_reste)
	soin_reste -= pas
	modifier_jauges(_rc("bandage_vie") / _rc("bandage_s") * pas)


## Tient l'objet de la place `i` du sac dans une main (« gauche » ou « droite »). Ce que la main tenait
## retourne dans le sac (à sa place si elle se libère : les deux s'échangent).
func placer_en_main(i: int, main: String) -> void:
	var place: Dictionary = sac[i]
	if place.is_empty() or not Reglages.objet(place.id).get("placable", false):
		return
	var ancien: Dictionary = mains[main]
	# La place du sac ne se libère pas (une pile de plusieurs) : il faut de la place pour ce que la main tenait.
	if not ancien.is_empty() and int(place.quantite) > 1 and not _a_de_la_place(ancien):
		message.emit("Sac plein", ABRICOT)
		return
	var pris := place.duplicate()
	pris.quantite = 1
	if int(place.quantite) > 1:
		place.quantite = int(place.quantite) - 1
	else:
		sac[i] = {}
	if not ancien.is_empty():
		if ancien.has("allumee"):
			ancien.allumee = false   # rangée dans le sac, une torche s'éteint
		if sac[i].is_empty():
			sac[i] = ancien          # les deux s'échangent
		else:
			ajouter_place(ancien)
	mains[main] = pris
	# L'arc prend les deux mains (fiche docs/fiches/arc.md) : l'autre main range ce qu'elle tient, ou range l'arc.
	var autre := "droite" if main == "gauche" else "gauche"
	if not mains[autre].is_empty() and (prend_deux_mains(pris.id) or prend_deux_mains(mains[autre].id)):
		ranger_main(autre)
	inventaire_change.emit()


func prend_deux_mains(id: String) -> bool:
	return Reglages.objet(id).get("deux_mains", false)


## L'arc tenu : sa fiche de tir (objets.json, « tir ») avec son id, ou {} s'il n'en tient pas.
func arc_tenu() -> Dictionary:
	for main in mains:
		var tir: Dictionary = Reglages.objet(mains[main].get("id", "")).get("tir", {})
		if not tir.is_empty():
			var arc := tir.duplicate()
			arc["id"] = mains[main].id
			return arc
	return {}


func _a_de_la_place(place: Dictionary) -> bool:
	if place.has("reste"):
		return sac.any(func(p): return p.is_empty())
	return place_libre(place.id) >= int(place.quantite)


## Range l'objet tenu dans une main. Renvoie false (il reste en main) si le sac est plein.
func ranger_main(main: String) -> bool:
	var tenu: Dictionary = mains[main]
	if tenu.is_empty():
		return false
	var copie := tenu.duplicate()
	if copie.has("allumee"):
		copie.allumee = false   # rangée dans le sac, une torche s'éteint
	if not ajouter_place(copie):
		message.emit("Sac plein", ABRICOT)
		return false
	mains[main] = {}
	return true


## La main qui tient une torche allumée ("" : aucune).
func main_torche_allumee() -> String:
	for main in mains:
		if mains[main].get("allumee", false):
			return main
	return ""


## Près d'un feu : y a-t-il de quoi allumer une torche (une torche éteinte en main, ou une branche) ?
func peut_allumer_torche() -> bool:
	for main in mains:
		if mains[main].has("allumee") and not mains[main].allumee:
			return true
	return quantite("branche") > 0


## Près d'un feu : rallume la torche éteinte tenue ; sinon une branche devient une torche allumée,
## dans une main libre (gauche d'abord), ou dans le sac, éteinte, si les deux mains sont prises.
func allumer_torche() -> void:
	for main in mains:
		if mains[main].has("allumee") and not mains[main].allumee:
			mains[main].allumee = true
			message.emit("Torche allumée", PAPIER)
			inventaire_change.emit()
			return
	if not retirer_objet("branche", 1):
		return
	if not donner_torche_allumee():
		ajouter_objet("branche", 1)   # pas de place : on rend la branche


## Une torche neuve (« torche » ou « torche_longue »), allumée, dans une main libre (gauche d'abord) ;
## mains pleines : dans le sac, éteinte. Renvoie false (et ne donne rien) si le sac est plein aussi.
func donner_torche_allumee(id := "torche") -> bool:
	var torche := {"id": id, "quantite": 1, "reste": float(Reglages.objet(id).get("duree_s", 180)), "allumee": true}
	for main in ["gauche", "droite"]:
		var autre := "droite" if main == "gauche" else "gauche"
		if mains[main].is_empty() and not prend_deux_mains(mains[autre].get("id", "")):
			mains[main] = torche
			message.emit("Torche allumée", PAPIER)
			inventaire_change.emit()
			return true
	torche.allumee = false
	if ajouter_place(torche):
		message.emit("Mains pleines : torche dans le sac", ABRICOT)
		return true
	message.emit("Sac plein", ABRICOT)
	return false


## A-t-on tous les ingrédients de cette recette (recettes.json), et ses outils ?
func peut_fabriquer(recette: Dictionary) -> bool:
	for id in recette.ingredients:
		if quantite(id) < int(recette.ingredients[id]):
			return false
	for outil in recette.get("outils", {}):
		if not a_l_outil(outil):
			return false
	return true


## Un outil, dans le sac ou dans une main (fiche docs/fiches/etabli.md : il n'est pas retiré).
func a_l_outil(id: String) -> bool:
	return quantite(id) > 0 or mains.gauche.get("id", "") == id or mains.droite.get("id", "") == id


## Fin de la fabrication (fiche docs/fiches/fabrication.md) : retire les ingrédients et donne le résultat.
## Pas assez d'ingrédients, ou pas de place pour le résultat : rien ne change, renvoie false.
func fabriquer(recette: Dictionary) -> bool:
	if not peut_fabriquer(recette):
		message.emit("Il manque quelque chose", ABRICOT)
		return false
	var resultat: String = recette.donne
	var torche: bool = Reglages.objet(resultat).get("tenu", "") == "torche"
	var place_ok: bool = (mains.gauche.is_empty() or mains.droite.is_empty() or sac.any(func(p): return p.is_empty())) if torche \
		else place_libre(resultat) >= int(recette.quantite)
	if not place_ok:
		message.emit("Sac plein", ABRICOT)
		return false
	for id in recette.ingredients:
		retirer_objet(id, int(recette.ingredients[id]))
	if torche:
		donner_torche_allumee(resultat)
	else:
		ajouter_objet(resultat, int(recette.quantite))
		var fiche := Reglages.objet(resultat)
		var nom: String = fiche.get("nom", resultat) if int(recette.quantite) == 1 else fiche.get("pluriel", resultat)
		message.emit("+%d %s" % [int(recette.quantite), nom], PAPIER)
	return true


## Donne ces objets ({ id: nombre }) : dans le sac ; ce qui ne rentre pas va dans un petit baluchon posé à ce
## point (Action pour le reprendre). Fiches hache.md, pioche_pelle.md.
func donner_ou_deposer(gains: Dictionary, point: Vector2, monde: Node) -> void:
	var reste := []
	var texte := []
	for id in gains:
		var nombre := mini(int(gains[id]), place_libre(id))
		if nombre > 0:
			ajouter_objet(id, nombre)
		if int(gains[id]) - nombre > 0:
			reste.append({"id": id, "quantite": int(gains[id]) - nombre})
		var fiche := Reglages.objet(id)
		texte.append("+%d %s" % [int(gains[id]), fiche.get("nom" if int(gains[id]) == 1 else "pluriel", id)])
	message.emit("  ".join(texte), PAPIER)
	if not reste.is_empty():
		var baluchon := Baluchon.new(reste)
		baluchon.position = point
		monde.add_child(baluchon)
		message.emit("Sac plein : le reste est posé au sol", Color("F0BE86"))


## Tient-on cet objet dans une main (la hache pour couper, fiche docs/fiches/hache.md) ?
func tient(id: String) -> bool:
	return mains.gauche.get("id", "") == id or mains.droite.get("id", "") == id


## Jusqu'où porte la frappe (en cases) : le plus long des objets tenus (bâton taillé : 2), sinon le bâton de base.
func portee_frappe_cases() -> float:
	var portee := Reglages.val("frappe", "portee_cases")
	for main in mains:
		if not mains[main].is_empty():
			portee = maxf(portee, float(Reglages.objet(mains[main].id).get("portee_frappe_cases", 0.0)))
	return portee


## Les dégâts d'un coup (fiche docs/fiches/chasse.md) : le plus fort des objets tenus (« degats » dans
## objets.json : lance 4, hache 3, bâton taillé 2…), sinon les mains nues (1).
func degats_frappe() -> float:
	if degats_force > 0.0:
		return degats_force
	var degats := Reglages.val("frappe", "degats")
	for main in mains:
		if not mains[main].is_empty():
			degats = maxf(degats, float(Reglages.objet(mains[main].id).get("degats", 0.0)))
	return degats


## Le temps entre deux coups : la lance est plus lente (« recharge_frappe_s » dans objets.json).
func recharge_frappe() -> float:
	var recharge := Reglages.val("frappe", "recharge")
	for main in mains:
		if not mains[main].is_empty():
			recharge = maxf(recharge, float(Reglages.objet(mains[main].id).get("recharge_frappe_s", 0.0)))
	return recharge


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
