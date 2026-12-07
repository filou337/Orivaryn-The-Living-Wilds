class_name Cabane
extends StaticBody2D
## La cabane du joueur, bâtie par étapes (fiche docs/fiches/cabane.md, réglages : section « cabane »).
## Elle couvre 3 × 3 cases ; son origine est au milieu du bord avant (devant la porte).
## Deux couches : le plan et le plancher sont dessinés dans la couche du sol de la zone (on marche dessus) ;
## poteaux, murs et toit sont sur ce nœud, triés avec le héros (on passe derrière).
##
## Action devant elle (appui court) : on dépose les matériaux de l'étape en cours ; toit posé : on entre.
## Tenir Action : la hache en main, on construit l'étape ; la pioche en main, on la démonte ; le plan seul, on le
## reprend. C'est le héros qui gère l'appui (voir Heros) : il demande `duree_maintien()`, puis appelle
## `interagir()` (appui court) ou `maintien_fini()` (tenu jusqu'au bout).

const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const GRIS := Color("B3AC9E")
const NOMS := ["plan", "sol", "charpente", "murs", "toit", "cheminee"]
const SOL := 1
const MURS := 3
const TOIT := 4
const CHEMINEE := 5
const CHEMINEE_HAUT := Vector2(14, -78)   # le haut de la cheminée, d'où sort la fumée

var zone: Zone
## La case du milieu, au bord avant (celle de la porte). La cabane couvre aussi les 2 rangées derrière.
var case_avant := Vector2i.ZERO
## 0 : le plan seul ; puis le numéro de la dernière étape construite (1 sol … 5 cheminée).
var etape := 0
## Ce qui est déjà déposé pour l'étape en cours : { id: nombre }.
var depose := {}
## Le coffre : des places comme celles du sac ({} : vide).
var coffre: Array[Dictionary] = []
## Le feu de la cheminée.
var feu_allume := false
var combustible := 0.0   # secondes de jeu avant qu'il s'éteigne
## Pour le héros : on peut toujours agir avec elle ; hauteur de l'icône « main ».
var disponible := true
var hauteur := 4.0

var _au_sol: Sprite2D      # le plan ou le plancher, dans la couche du sol de la zone
var _debout: Sprite2D      # poteaux, murs, toit
var _forme: CollisionShape2D
var _action_longue := ""   # ce que fera l'appui long en cours : « construire », « demonter », « reprendre »
var _fumee: Array[Dictionary] = []   # { pos, age }
var _prochaine_fumee := 0.0


static func nouvelle(zone_: Zone, case: Vector2i) -> Cabane:
	var cabane := Cabane.new()
	cabane.zone = zone_
	cabane.case_avant = case
	cabane.position = zone_.pied_de(case) + Vector2(0, 2)   # le bas de la case
	return cabane


func _ready() -> void:
	add_to_group("interactifs")
	add_to_group("cabanes")
	while coffre.size() < int(_r("coffre_places")):
		coffre.append({})
	_au_sol = Sprite2D.new()
	_au_sol.centered = false
	_au_sol.offset = Vector2(-26, -78)
	_au_sol.position = position
	zone.couche_sol().add_child(_au_sol)
	_debout = Sprite2D.new()
	_debout.centered = false
	_debout.offset = Vector2(-26, -78)
	add_child(_debout)
	# Dès les murs, la cabane bloque le passage : un rectangle de 3 cases de large, 2,5 de profondeur (le dessin).
	_forme = CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(46, 40)
	_forme.shape = rectangle
	_forme.position = Vector2(0, -20)
	add_child(_forme)
	_montrer()


func _exit_tree() -> void:
	if is_instance_valid(_au_sol):
		_au_sol.queue_free()


func _r(cle: String) -> float:
	return Reglages.val("cabane", cle)


## Les étapes de reglages.json : [{ nom, materiaux }] (sol, charpente, murs, toit, cheminée).
static func etapes() -> Array:
	return Reglages.donnees.get("cabane", {}).get("etapes", [])


## Les matériaux de l'étape en cours (celle qu'on bâtit maintenant) ; vide si tout est construit.
func materiaux() -> Dictionary:
	return etapes()[etape].materiaux if etape < etapes().size() else {}


## Ce qui manque encore pour l'étape en cours (déposé + sac) : { id: nombre }.
func manque(avec_le_sac := true) -> Dictionary:
	var reste := {}
	var besoin := materiaux()
	for id in besoin:
		var a := int(depose.get(id, 0)) + (EtatJoueur.quantite(id) if avec_le_sac else 0)
		if a < int(besoin[id]):
			reste[id] = int(besoin[id]) - a
	return reste


## Cette case fait-elle partie de la cabane (3 × 3 cases) ?
func couvre(case: Vector2i) -> bool:
	return absi(case.x - case_avant.x) <= 1 and case.y <= case_avant.y and case.y >= case_avant.y - 2


## Bloque-t-elle le passage (les murs sont montés) ?
func bloque() -> bool:
	return etape >= MURS


## Le toit est posé : on peut entrer.
func finie() -> bool:
	return etape >= TOIT


## Là où se tient le héros devant la porte (et où il réapparaît).
func porte() -> Vector2:
	return position + Vector2(0, 7)


## Le milieu de la cabane, au sol.
func centre() -> Vector2:
	return position + Vector2(0, -22)


func _process(_delta: float) -> void:
	if feu_allume:
		combustible -= Temps.delta_jeu
		if combustible <= 0.0:
			combustible = 0.0
			feu_allume = false
	_animer_fumee(_delta)
	queue_redraw()


# --- Action du héros -----------------------------------------------------------------------------------------

## Combien de temps tenir Action pour l'action longue, selon ce qu'on a en main (0 : pas d'action longue).
func duree_maintien() -> float:
	_action_longue = ""
	if EtatJoueur.tient("pioche") and etape >= SOL:
		_action_longue = "demonter"
		return _r("demonter_s")
	if EtatJoueur.tient("hache") and etape < etapes().size():
		_action_longue = "construire"
		return _r("construire_s")
	if etape == 0:
		_action_longue = "reprendre"
		return _r("reprendre_plan_s")
	return 0.0


## Appui court : toit posé, on entre ; sinon on dépose ce qu'on a pour l'étape en cours.
func interagir() -> void:
	if finie():
		var heros := get_tree().get_first_node_in_group("heros")
		if heros:
			heros.entrer_cabane(self)
		return
	var texte := []
	var besoin := materiaux()
	for id in besoin:
		var donne := mini(int(besoin[id]) - int(depose.get(id, 0)), EtatJoueur.quantite(id))
		if donne > 0:
			EtatJoueur.retirer_objet(id, donne)
			depose[id] = int(depose.get(id, 0)) + donne
			texte.append("+%d %s" % [donne, _nom(id, donne)])
	if not texte.is_empty():
		EtatJoueur.message.emit("  ".join(texte), PAPIER)
	var reste := manque(false)
	if reste.is_empty():
		EtatJoueur.message.emit("Tout est là : tiens Action, la hache en main", SABLE)
	else:
		EtatJoueur.message.emit("%s : il manque %s" % [_majuscule(_nom_etape(etape + 1)), _liste(reste)], ABRICOT)


## Action tenue jusqu'au bout.
func maintien_fini() -> void:
	match _action_longue:
		"construire":
			construire()
		"demonter":
			demonter()
		"reprendre":
			reprendre()


## Bâtit l'étape en cours : ce qui n'est pas déposé est pris dans le sac. Les murs : pas de feu sur le plancher.
func construire() -> void:
	if etape >= etapes().size():
		return
	if etape + 1 == MURS and zone.feu_sur(self):
		EtatJoueur.message.emit("Retire d'abord le feu du plancher", ABRICOT)
		return
	var reste := manque()
	if not reste.is_empty():
		EtatJoueur.message.emit("Il manque %s" % _liste(reste), ABRICOT)
		return
	var besoin := materiaux()
	for id in besoin:
		EtatJoueur.retirer_objet(id, int(besoin[id]) - int(depose.get(id, 0)))
	depose = {}
	etape += 1
	_montrer()
	zone.cabane_changee()
	Sons.jouer("bois")
	Impact.trembler(1.0, 0.2)
	var textes := {SOL: "Le sol est posé", 2: "La charpente est montée", MURS: "Les murs sont montés",
		TOIT: "La cabane est finie : Action devant la porte pour entrer", CHEMINEE: "La cheminée est bâtie"}
	EtatJoueur.message.emit(textes.get(etape, ""), SABLE)
	zone.sauvegarder()


## La pioche : on démonte tout. On récupère une part des étapes construites et tout ce qui était déposé ;
## le contenu du coffre tombe dans un baluchon devant la porte.
func demonter() -> void:
	var rendu := {}
	var part := _r("demonter_part")
	for i in etape:
		var besoin: Dictionary = etapes()[i].materiaux
		for id in besoin:
			rendu[id] = int(rendu.get(id, 0)) + int(floor(int(besoin[id]) * part))
	for id in depose:
		rendu[id] = int(rendu.get(id, 0)) + int(depose[id])
	var dans_le_coffre := coffre.filter(func(p): return not p.is_empty())
	if not dans_le_coffre.is_empty():
		var baluchon := Baluchon.new(dans_le_coffre.map(func(p): return p.duplicate()))
		baluchon.position = porte() + Vector2(10, 0)
		zone.ajouter_au_monde(baluchon)
	for id in rendu.keys():
		if int(rendu[id]) <= 0:
			rendu.erase(id)   # (la moitié de 1 : rien)
	if not rendu.is_empty():
		EtatJoueur.donner_ou_deposer(rendu, porte(), zone.monde())
	Sons.jouer("bois")
	EtatJoueur.message.emit("Cabane démontée", SABLE)
	zone.retirer_cabane()
	zone.sauvegarder()


## Le plan seul : il revient dans le sac, avec ce qui était déposé.
func reprendre() -> void:
	var rendu := {"plan_cabane": 1}
	for id in depose:
		rendu[id] = int(depose[id])
	EtatJoueur.donner_ou_deposer(rendu, porte(), zone.monde())
	zone.retirer_cabane()


# --- La cheminée (dans le panneau, quand on est dedans) ----------------------------------------------------------

func a_cheminee() -> bool:
	return etape >= CHEMINEE


## Allumer (3 bois) ou nourrir (1 bois) le feu de la cheminée, comme un feu de camp (section « feu »).
func feu_action() -> void:
	var duree := Reglages.val("feu", "duree_jours") * Temps.duree_jour()
	if not feu_allume:
		var cout := int(Reglages.val("feu", "cout_allumage"))
		if not EtatJoueur.retirer_objet("bois", cout):
			EtatJoueur.message.emit("Il faut %d bois" % cout, ABRICOT)
			return
		feu_allume = true
		combustible = duree
		EtatJoueur.message.emit("Feu allumé", SABLE)
		return
	if combustible > duree * 0.95:
		EtatJoueur.message.emit("Le feu est vif", SABLE)
		return
	if not EtatJoueur.retirer_objet("bois", 1):
		EtatJoueur.message.emit("Il faut 1 bois", ABRICOT)
		return
	combustible = minf(combustible + Reglages.val("feu", "bois_ajout_jours") * Temps.duree_jour(), duree)
	EtatJoueur.message.emit("+1 bois au feu", SABLE)


## Le temps passe d'un coup (on a dormi) : le feu brûle d'autant.
func passer_temps(secondes: float) -> void:
	if feu_allume:
		combustible -= secondes
		if combustible <= 0.0:
			combustible = 0.0
			feu_allume = false


# --- Sauvegarde ----------------------------------------------------------------------------------------------

func etat() -> Dictionary:
	return {"x": case_avant.x, "y": case_avant.y, "etape": etape, "depose": depose, "coffre": coffre,
		"feu_allume": feu_allume, "combustible": combustible}


static func depuis(zone_: Zone, donnees: Dictionary) -> Cabane:
	var cabane := Cabane.nouvelle(zone_, Vector2i(int(donnees.get("x", 0)), int(donnees.get("y", 0))))
	cabane.etape = int(donnees.get("etape", 0))
	for id in donnees.get("depose", {}):
		cabane.depose[id] = int(donnees.depose[id])
	for place in donnees.get("coffre", []):
		cabane.coffre.append(EtatJoueur._place_lue(place) if place is Dictionary else {})
	cabane.feu_allume = donnees.get("feu_allume", false)
	cabane.combustible = float(donnees.get("combustible", 0.0))
	return cabane


# --- Dessin --------------------------------------------------------------------------------------------------

func _montrer() -> void:
	_au_sol.texture = load("res://assets/sprites/decors/cabane/cabane_%s.png" % ("plan" if etape == 0 else "sol"))
	_debout.visible = etape >= 2
	if etape >= 2:
		_debout.texture = load("res://assets/sprites/decors/cabane/cabane_%s.png" % NOMS[etape])
	_forme.set_deferred("disabled", not bloque())
	hauteur = 18.0 if bloque() else 4.0   # l'icône « main » : au-dessus de la porte, ou au ras du sol


## La fumée de la cheminée, quand le feu brûle : de petites bouffées grises qui montent et s'effacent.
func _animer_fumee(delta: float) -> void:
	_prochaine_fumee -= delta
	if feu_allume and a_cheminee() and _prochaine_fumee <= 0.0:
		_prochaine_fumee = randf_range(0.5, 0.9)
		_fumee.append({"pos": CHEMINEE_HAUT + Vector2(randf_range(-1, 1), 0), "age": 0.0})
	for bouffee in _fumee:
		bouffee.age += delta
		bouffee.pos += Vector2(sin(bouffee.age * 2.0) * 3.0 + 2.0, -6.0) * delta
	_fumee = _fumee.filter(func(b): return b.age < 3.0)


func _draw() -> void:
	for bouffee in _fumee:
		var t: float = bouffee.age / 3.0
		var r := 1.0 + t * 2.0
		draw_circle(bouffee.pos.round(), r, Color(GRIS, 0.7 * (1.0 - t)))


func _nom(id: String, nombre: int) -> String:
	var fiche := Reglages.objet(id)
	return fiche.get("nom" if nombre == 1 else "pluriel", id)


func _liste(objets: Dictionary) -> String:
	return ", ".join(objets.keys().map(func(id): return "%d %s" % [objets[id], _nom(id, int(objets[id]))]))


func _majuscule(texte: String) -> String:
	return texte[0].to_upper() + texte.substr(1) if texte != "" else texte


func _nom_etape(i: int) -> String:
	return {"sol": "le sol", "charpente": "la charpente", "murs": "les murs", "toit": "le toit",
		"cheminee": "la cheminée"}.get(NOMS[mini(i, NOMS.size() - 1)], "")
