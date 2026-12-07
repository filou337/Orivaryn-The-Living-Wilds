class_name Troupeau
extends Node2D
## Le troupeau de moutons ensauvagés et son ancien enclos (fiche docs/fiches/mouton.md). Il décide pour tous :
## - le jour, il broute en groupe autour de l'enclos (le centre du groupe bouge lentement) ; la nuit, il rentre
##   et se couche dans l'enclos ;
## - méfiant (confiance < 3) : un mouton trottine plus loin si le héros marche vers lui (ou court près) ;
##   le héros immobile avec des baies dans le sac : le plus proche s'approche ; Action = il mange une baie ;
## - apprivoisé (3 baies) : ne fuit plus ; après une baie, il suit le héros 30 s ; couteau en main : tondre ;
## - un prédateur à 8 cases (loup visible, ours énervé, Mitis) : ils bêlent et se serrent ;
## - les loups (voir Meute) peuvent en tuer un la nuit si aucun feu ne protège l'enclos ;
## - un agneau naît tous les 5 jours ; l'agneau devient brebis au bout de 5 jours.
## Sauvegardé par la zone (etat / restaurer). Réglages : section « mouton » de reglages.json.

const CASE := 16.0
## Les places dans l'enclos (autour de la lettre Y), la nuit.
const PLACES := [Vector2(-16, -14), Vector2(0, -16), Vector2(16, -14), Vector2(-8, 0), Vector2(10, 0)]

var zone: Zone
var membres: Array[Mouton] = []
var confiance := 0
var _enclos := Vector2.ZERO
var _centre := Vector2.ZERO
var _prochain_centre := 0.0
var _suivre_reste := 0.0
var _immobile := 0.0                 # depuis combien de temps le héros est immobile (approche)
var _naissance := 0.0                # Temps.total de la dernière naissance
var _derniere_attaque := -100000.0   # Temps.total du dernier mouton tué
var _alerte := 0.0                   # > 0 : ils bêlent et se serrent
var _prochain_bele := 0.0
var en_danger := false               # des loups l'attaquent (posé par la meute)


func _ready() -> void:
	_enclos = position
	_centre = position
	add_to_group("troupeaux")
	_naissance = Temps.total
	_troupeau_de_depart.call_deferred()


var _restaure := false   # la partie sauvegardée a donné le troupeau : pas de troupeau de départ


## Une partie neuve : 1 bélier, 2 brebis, 1 agneau. Appelée un peu après _ready, quand la zone a fini de
## charger la sauvegarde (sinon on créerait des moutons aussitôt remplacés).
func _troupeau_de_depart() -> void:
	if _restaure:
		return
	for modele in ["belier", "brebis", "brebis", "agneau"]:
		_ajouter(modele, Temps.total, 0.0)


func _r(cle: String) -> float:
	return Reglages.val("mouton", cle)


func _ajouter(modele: String, ne_a: float, laine_a: float) -> Mouton:
	var mouton := Mouton.new()
	mouton.troupeau = self
	mouton.zone = zone
	mouton.modele = modele
	mouton.ne_a = ne_a
	mouton.laine_a = laine_a
	mouton.vie = Reglages.val("chasse", "vie_mouton")
	mouton.position = _enclos + PLACES[membres.size() % PLACES.size()]
	mouton.but = mouton.position
	get_parent().add_child.call_deferred(mouton)
	membres.append(mouton)
	return mouton


func _process(delta: float) -> void:
	if membres.is_empty() or not membres[0].is_inside_tree():
		return
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	if heros == null:
		return
	_suivre_reste -= delta
	_grandir_et_naitre()
	# Un prédateur près du troupeau : ils bêlent (chacun à son tour) et se serrent.
	_alerte -= delta
	if _predateur_proche() or en_danger:
		_alerte = 1.0
	if _alerte > 0.0:
		_prochain_bele -= delta
		var qui: Mouton = membres.pick_random()
		if _prochain_bele <= 0.0 and qui.is_node_ready():
			_prochain_bele = randf_range(0.4, 1.0)
			qui.beler()
	var nuit := Temps.phase == "nuit"
	# Où est le groupe : l'enclos la nuit ; derrière le héros s'il le suit ; sinon un coin d'herbe qui change.
	if nuit:
		_centre = _enclos
	elif confiance >= int(_r("baies_confiance")) and _suivre_reste > 0.0:
		_centre = heros.global_position + Vector2(0, -2 * CASE if heros.global_position.y > _enclos.y else 2 * CASE)
	else:
		_prochain_centre -= delta
		if _prochain_centre <= 0.0:
			_prochain_centre = randf_range(8.0, 15.0)
			var essai := _enclos + Vector2.from_angle(randf() * TAU) * randf_range(1.5, _r("broute_cases")) * CASE
			if zone.est_praticable(essai):
				_centre = essai
	# Méfiants : le héros immobile avec des baies → le plus proche vient.
	var sauvage := confiance < int(_r("baies_confiance"))
	_immobile = _immobile + delta if heros.bruit == Heros.Bruit.IMMOBILE else 0.0
	var curieux: Mouton = null
	if sauvage and not nuit and EtatJoueur.quantite("baie") > 0 and _immobile >= _r("approche_attente_s"):
		curieux = _plus_proche(heros.global_position)
		if curieux.global_position.distance_to(heros.global_position) > _r("approche_cases") * CASE:
			curieux = null
	for i in membres.size():
		var m := membres[i]
		if not m.is_node_ready():
			continue   # un agneau qui vient de naître : il arrive sur la carte à l'image suivante
		m.mettre_a_jour_image()
		var d := m.global_position.distance_to(heros.global_position)
		m.fuit_reste -= delta
		if sauvage and _heros_menace(heros, m, d):
			m.fuit_reste = 1.0
			m.but = m.global_position + (m.global_position - heros.global_position).normalized() * _r("trot_cases") * CASE
		if m.fuit_reste > 0.0:
			m.aller_vers(m.but, _r("vitesse_trot"), delta, "trotte")
			continue
		if m == curieux:
			var pres := heros.global_position + (m.global_position - heros.global_position).normalized() * 12.0
			if m.aller_vers(pres, _r("vitesse_marche") * 1.5, delta):
				m.jouer("repos")
				m.tourner_vers(heros.global_position.x)
			continue
		var place: Vector2 = PLACES[i % PLACES.size()]
		var serre := 0.5 if _alerte > 0.0 else 1.0
		var cible := (_enclos + place) if nuit else (_centre + place * 1.4 * serre)
		var vitesse := _r("vitesse_trot") if (nuit and m.global_position.distance_to(cible) > 3 * CASE) or _suivre_reste > 0.0 else _r("vitesse_marche")
		if m.global_position.distance_to(cible) > 6.0:
			m.aller_vers(cible, vitesse, delta, "trotte" if vitesse > _r("vitesse_marche") else "marche")
		elif _alerte > 0.0:
			m.jouer("repos")
		elif nuit:
			m.jouer("couche")
		elif m._sprite.animation in ["marche", "trotte"] or randf() < 0.002:
			m.jouer("broute" if randf() < 0.7 else "repos")


## Le héros fait peur à ce mouton : il marche vers lui à moins de 3 cases, ou court à moins de 5.
func _heros_menace(heros: Heros, m: Mouton, d: float) -> bool:
	if heros.bruit == Heros.Bruit.COURSE and d < _r("mefiance_course_cases") * CASE:
		return true
	return heros.bruit == Heros.Bruit.MARCHE and d < _r("mefiance_cases") * CASE \
		and heros.velocity.dot(m.global_position - heros.global_position) > 0.0


## Pour le héros : nourrir (des baies dans le sac) ou tondre (apprivoisé, couteau en main, de la laine).
func peut_interagir(m: Mouton) -> bool:
	if _peut_tondre(m):
		return true
	return EtatJoueur.quantite("baie") > 0


func _peut_tondre(m: Mouton) -> bool:
	return confiance >= int(_r("baies_confiance")) and EtatJoueur.tient("couteau") and m.a_de_la_laine()


func interagir(m: Mouton) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	m.tourner_vers(heros.global_position.x)
	if _peut_tondre(m):
		m.laine_a = Temps.total + _r("laine_jours") * Temps.duree_jour()
		m.mettre_a_jour_image()
		EtatJoueur.donner_ou_deposer({"laine": 1}, m.global_position, get_parent())
		return
	if not EtatJoueur.retirer_objet("baie"):
		return
	m.beler()
	m.fuit_reste = 0.0
	var avant := confiance
	confiance = mini(confiance + 1, 5)
	if avant < int(_r("baies_confiance")) and confiance >= int(_r("baies_confiance")):
		EtatJoueur.message.emit("Le troupeau vous fait confiance", Color("E3CD8B"))
	if confiance >= int(_r("baies_confiance")):
		_suivre_reste = _r("suivre_s")


func mouton_frappe(m: Mouton) -> void:
	# La chasse (fiche docs/fiches/chasse.md) : il perd de la vie (double s'il ne fuyait pas : surpris) ; mort, le
	# troupeau a peur et ne fait plus confiance.
	var surprise := m.fuit_reste <= 0.0
	m.vie -= EtatJoueur.degats_frappe() * (Reglages.val("chasse", "surprise") if surprise else 1.0)
	if m.vie <= 0.0:
		_mouton_tue(m)
		return
	confiance = maxi(confiance - 1, 0)
	_suivre_reste = 0.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	m.fuit_reste = 1.2
	m.but = m.global_position + (m.global_position - heros.global_position).normalized() * _r("trot_cases") * 1.5 * CASE
	m.beler()


## Pour la meute : le troupeau est-il une proie cette nuit ? (la nuit, pas de feu près de l'enclos, pas déjà
## un mouton tué cette nuit)
func vulnerable() -> bool:
	if membres.is_empty() or Temps.phase != "nuit":
		return false
	if Temps.total - _derniere_attaque < Temps.duree_jour() * 0.6:
		return false
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.allume and feu.global_position.distance_to(_enclos) < _r("feu_protege_cases") * CASE:
			return false
	return true


func enclos() -> Vector2:
	return _enclos


## Le héros a tué un mouton : son corps reste (2 viandes, et sa laine s'il n'était pas tondu) ; les autres
## s'enfuient et la confiance retombe à 0.
func _mouton_tue(m: Mouton) -> void:
	var butin := Corps.butin_de("mouton")
	if m.a_de_la_laine():
		butin["laine"] = 1
	Corps.poser(m.get_parent(), m.global_position, "mouton", m.image_morte(), butin, m.vers_gauche())
	membres.erase(m)
	m.queue_free()
	confiance = 0
	_suivre_reste = 0.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	for autre in membres:
		autre.fuit_reste = 2.0
		autre.but = autre.global_position + (autre.global_position - heros.global_position).normalized() * _r("mefiance_course_cases") * CASE
		autre.beler()


## La meute a gagné : un mouton (un agneau s'il y en a) disparaît et laisse de la laine à terre.
func tuer_un() -> void:
	if membres.is_empty():
		return
	var victime: Mouton = membres[0]
	for m in membres:
		if m.modele == "agneau":
			victime = m
	membres.erase(victime)
	_derniere_attaque = Temps.total
	var tas := Baluchon.new([{"id": "laine", "quantite": int(_r("laine_perdue"))}])
	tas.position = victime.global_position
	get_parent().add_child(tas)
	victime.queue_free()
	EtatJoueur.message.emit("Les loups ont emporté un mouton", Color("F0BE86"))


func _grandir_et_naitre() -> void:
	var jour := Temps.duree_jour()
	for m in membres:
		if m.modele == "agneau" and Temps.total - m.ne_a >= _r("croissance_jours") * jour:
			m.modele = "brebis"
			m.mettre_a_jour_image()
	if Temps.total - _naissance >= _r("naissance_jours") * jour and Temps.phase == "aube":
		_naissance = Temps.total
		if membres.size() >= 2 and membres.size() < int(_r("troupeau_max")):
			_ajouter("agneau", Temps.total, 0.0)


func _predateur_proche() -> bool:
	var portee := _r("alerte_cases") * CASE
	var centre := _centre_groupe()
	for loup in get_tree().get_nodes_in_group("loups"):
		if loup.visible and loup.global_position.distance_to(centre) < portee:
			return true
	for ours in get_tree().get_nodes_in_group("ours"):
		if ours.visible and ours.etat in [Ours.Etat.DRESSE, Ours.Etat.GROGNE, Ours.Etat.FIXE, Ours.Etat.CHARGE] \
				and ours.global_position.distance_to(centre) < portee:
			return true
	for mitis in get_tree().get_nodes_in_group("mitis"):
		if mitis.etat != Mitis.Etat.ABSENTE and mitis.global_position.distance_to(centre) < portee:
			return true
	return false


func _centre_groupe() -> Vector2:
	var somme := Vector2.ZERO
	for m in membres:
		somme += m.global_position
	return somme / membres.size()


func _plus_proche(point: Vector2) -> Mouton:
	var choisi := membres[0]
	for m in membres:
		if m.global_position.distance_to(point) < choisi.global_position.distance_to(point):
			choisi = m
	return choisi


## Sauvegarde : chaque mouton (modèle, naissance, laine), la confiance, la dernière naissance, la dernière attaque.
func etat() -> Dictionary:
	var moutons := []
	for m in membres:
		moutons.append({"modele": m.modele, "ne_a": m.ne_a, "laine_a": m.laine_a})
	return {"confiance": confiance, "naissance": _naissance, "attaque": _derniere_attaque, "moutons": moutons}


func restaurer(donnees: Dictionary) -> void:
	_restaure = true
	for m in membres:
		m.queue_free()
	membres.clear()
	confiance = int(donnees.get("confiance", 0))
	_naissance = float(donnees.get("naissance", Temps.total))
	_derniere_attaque = float(donnees.get("attaque", -100000.0))
	for m in donnees.get("moutons", []):
		_ajouter(String(m.get("modele", "brebis")), float(m.get("ne_a", 0.0)), float(m.get("laine_a", 0.0)))
