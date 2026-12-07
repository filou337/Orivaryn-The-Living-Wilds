class_name Harde
extends Node2D
## Une harde : un cerf et une ou deux biches (fiche docs/fiches/cerf.md). Elle décide pour tout le groupe :
## - CALME : ils broutent, se reposent, font quelques pas (aube, crépuscule) ou restent couchés (jour, nuit) ;
## - ALERTE : le héros approche (8 cases s'il court, 6 s'il marche, 3 immobile) : tête haute, figés ;
##   s'il ne s'approche plus pendant 2 s, ils se calment ;
## - PIED : le héros est trop près (4 cases) ou insiste : le cerf tape du pied ;
## - FUITE : tous détalent à l'opposé, en bonds, et s'effacent ; Mitis à moins de 8 cases : fuite aussitôt ;
## - PARTIE : invisibles ; ils reviennent 1 à 2 min plus tard près de leur place, si le héros est loin.
## Réglages : section « cerf » de reglages.json.

enum Etat { CALME, ALERTE, PIED, FUITE, PARTIE }

var zone: Zone
var etat := Etat.CALME
var membres: Array[Cerf] = []
var _maison := Vector2.ZERO
var _minuteur := 0.0
var _calme_depuis := 0.0     # en alerte : depuis combien de temps le héros ne s'approche plus
var _alerte_depuis := 0.0
var _distance_avant := INF
var _fuite := Vector2.RIGHT
var _pas_restants := {}      # membre → [direction, temps restant] : quelques pas au calme
var _modeles: Array[String] = []   # la harde complète (« cerf », « biche »…) : elle se reforme 5 jours après un mort
var _mort_a := -1.0          # Temps.total du dernier tué (-1 : aucun)
var _a_garder: Array = []    # partie reprise : les modèles encore vivants (null : rien à faire)
var _pris: Array[Cerf] = []  # retenus par un piège (fiche docs/fiches/pieges.md) : hors de la harde


func _ready() -> void:
	_maison = position
	var nombre := 1 + (1 if randf() < 0.5 else 2)   # le cerf + 1 ou 2 biches
	for i in nombre:
		_modeles.append("cerf" if i == 0 else "biche")
		_nouveau(_modeles[i], true)
	add_to_group("hardes")


func _nouveau(modele: String, visible_: bool) -> void:
	var cerf := Cerf.new(modele)
	cerf.zone = zone
	cerf.harde = self
	cerf.position = _place(membres.size())
	if not visible_:
		cerf.ready.connect(cerf.montrer.bind(false))   # caché (et sans collision) jusqu'au retour de la harde
	get_parent().add_child.call_deferred(cerf)
	membres.append(cerf)


## La place du membre i autour de la maison : la i-ème place libre (ni arbre, ni rocher, ni eau) d'une liste.
func _place(i: int) -> Vector2:
	var libres := []
	for decalage in [Vector2(0, 0), Vector2(-22, 10), Vector2(22, 12), Vector2(-20, -12), Vector2(24, -10),
			Vector2(0, 20), Vector2(-36, 0), Vector2(36, 0)]:
		if zone.est_praticable(_maison + decalage):
			libres.append(_maison + decalage)
	return libres[i] if i < libres.size() else _maison + Vector2(i * 6, 0)


func _r(cle: String) -> float:
	return Reglages.val("cerf", cle)


func _process(delta: float) -> void:
	_se_reformer()
	if membres.is_empty() or not is_instance_valid(membres[0]) or not membres[0].is_inside_tree():
		return
	if _a_garder != []:
		_garder_les_vivants()
		if membres.is_empty():
			return
	_minuteur -= delta
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	var d := _distance(heros.global_position) if heros else INF
	if etat != Etat.PARTIE and etat != Etat.FUITE:
		var mitis := _mitis_proche()
		if mitis:
			_fuir(mitis.global_position)   # ils la sentent avant le héros
			return
	match etat:
		Etat.CALME:
			if heros and d < _portee_alerte(heros):
				etat = Etat.ALERTE
				_alerte_depuis = 0.0
				_calme_depuis = 0.0
				_distance_avant = d
				for m in membres:
					m.jouer("alerte")
					m.tourner_vers(heros.global_position.x)
			else:
				_vivre(delta)
		Etat.ALERTE:
			_alerte_depuis += delta
			if d < _distance_avant - 2.0:
				_calme_depuis = 0.0   # il s'approche encore
			else:
				_calme_depuis += delta
			_distance_avant = minf(_distance_avant, d)
			if d < _portee_fuite(heros) or (_alerte_depuis > 3.0 and _calme_depuis == 0.0):
				etat = Etat.PIED
				_minuteur = _r("pied_s")
				membres[0].jouer("pied")
			elif _calme_depuis >= _r("calme_apres_s"):
				etat = Etat.CALME
				_minuteur = 0.0
		Etat.PIED:
			if _minuteur <= 0.0:
				_fuir(heros.global_position if heros else position + Vector2.LEFT)
		Etat.FUITE:
			for m in membres:
				if not m.avancer(_fuite, _r("vitesse_fuite") * delta):
					_fuite = _fuite.rotated(PI / 3.0 * (1 if randf() < 0.5 else -1))
				m.modulate.a = clampf(_minuteur / 0.5, 0.0, 1.0)
			if _minuteur <= 0.0:
				etat = Etat.PARTIE
				for m in membres:
					m.montrer(false)
				_minuteur = randf_range(_r("retour_min_s"), _r("retour_max_s"))
		Etat.PARTIE:
			if _minuteur <= 0.0:
				var loin := heros == null or heros.global_position.distance_to(_maison) > 10 * 16
				if loin and _mitis_proche() == null:
					for i in membres.size():
						membres[i].position = _place(i)
						membres[i].montrer(true)
						membres[i].vie = Reglages.val("chasse", "vie_cerf")   # un blessé revient guéri
					etat = Etat.CALME
					_minuteur = 0.0
				else:
					_minuteur = 5.0


## Caché dans les herbes hautes (fiche docs/fiches/chasse.md), le héros n'est repéré que de près (3 cases),
## et la harde ne détale qu'à 2 cases (la lance touche à 3).
func _portee_alerte(heros: Heros) -> float:
	var portee := heros.portee_bruit("cerf")
	if heros.dans_herbes_hautes():
		portee = minf(portee, Reglages.val("chasse", "herbes_alerte_cases") * 16.0)
	return portee


func _portee_fuite(heros: Heros) -> float:
	if heros and heros.dans_herbes_hautes():
		return Reglages.val("chasse", "herbes_fuite_cases") * 16.0
	return _r("fuite_cases") * 16.0


## Le héros frappe un cerf : double dégâts si la harde ne l'a pas repéré (calme). Mort, son corps reste ; sinon,
## blessé, il détale avec les autres (et guérit).
func cerf_frappe(cerf: Cerf) -> bool:
	if cerf in _pris:
		# Retenu par un piège : il prend les coups, sans surprise.
		cerf.vie -= EtatJoueur.degats_frappe()
		if cerf.vie <= 0.0:
			_pris.erase(cerf)
			_poser_le_corps(cerf)
		return true
	if etat == Etat.PARTIE:
		return false
	var surprise := etat == Etat.CALME
	cerf.vie -= EtatJoueur.degats_frappe() * (Reglages.val("chasse", "surprise") if surprise else 1.0)
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	var depuis := heros.global_position if heros else cerf.global_position + Vector2.LEFT
	if cerf.vie <= 0.0:
		_poser_le_corps(cerf)
		if membres.is_empty():
			etat = Etat.PARTIE
			_minuteur = 5.0
			return true
	if etat != Etat.FUITE:
		_fuir(depuis)
	return true


func _poser_le_corps(cerf: Cerf) -> void:
	Corps.poser(cerf.get_parent(), cerf.global_position, cerf.modele,
		"res://assets/sprites/faune/cerf/%s/%s_mort.png" % [cerf.modele, cerf.modele], Corps.butin_de(cerf.modele),
		cerf.vers_gauche())
	membres.erase(cerf)
	_pas_restants.erase(cerf)
	cerf.queue_free()
	_mort_a = Temps.total


## Un cerf pris dans un piège : il quitte la harde le temps de la retenue ; les autres détalent.
func cerf_pris(cerf: Cerf) -> void:
	membres.erase(cerf)
	_pas_restants.erase(cerf)
	_pris.append(cerf)
	if membres.is_empty():
		etat = Etat.PARTIE
		_minuteur = 5.0
	elif not etat in [Etat.FUITE, Etat.PARTIE]:
		_fuir(cerf.global_position)


## Libéré : il s'enfuit (il disparaît) et revient avec la harde.
func cerf_libere(cerf: Cerf) -> void:
	if not cerf in _pris:
		return
	_pris.erase(cerf)
	cerf.montrer(false)
	cerf.vie = Reglages.val("chasse", "vie_cerf")
	membres.append(cerf)
	if etat != Etat.FUITE:
		etat = Etat.PARTIE
		_minuteur = maxf(_minuteur, 5.0)


## 5 jours après le dernier tué, la harde est de nouveau au complet ; les nouveaux arrivent avec elle, quand
## elle revient (ou tout de suite s'il n'en restait plus).
func _se_reformer() -> void:
	if _mort_a < 0.0 or Temps.total < _mort_a + Reglages.val("chasse", "retour_jours") * Temps.duree_jour():
		return
	if not membres.is_empty() and etat != Etat.PARTIE:
		return
	var restants := membres.map(func(m): return m.modele)
	for modele in _modeles:
		if modele in restants:
			restants.erase(modele)
		else:
			_nouveau(modele, false)
	_mort_a = -1.0
	etat = Etat.PARTIE
	_minuteur = 1.0


func _garder_les_vivants() -> void:
	var gardes: Array = _a_garder.duplicate()
	_a_garder = []
	for m in membres.duplicate():
		if m.modele in gardes:
			gardes.erase(m.modele)
		else:
			membres.erase(m)
			m.queue_free()


## Pour la sauvegarde : la harde complète, les vivants, le dernier tué.
func etat_sauve() -> Dictionary:
	return {"modeles": _modeles, "vivants": (membres + _pris).map(func(m): return m.modele), "mort_a": _mort_a}


func restaurer(donnees: Dictionary) -> void:
	_mort_a = float(donnees.get("mort_a", -1.0))
	var modeles: Array = donnees.get("modeles", [])
	if modeles.is_empty():
		return
	_modeles.assign(modeles)
	var vivants: Array = donnees.get("vivants", [])
	for modele in vivants:   # il en faut assez de chaque sorte (la harde de départ est tirée au hasard)
		while membres.filter(func(m): return m.modele == modele).size() < vivants.count(modele):
			_nouveau(modele, true)
	_a_garder = vivants if not vivants.is_empty() else ["aucun"]
	if vivants.is_empty():
		etat = Etat.PARTIE
		_minuteur = 5.0


## La harde détale à l'opposé de ce point ; elle s'efface au bout de 2,5 s.
func _fuir(point: Vector2) -> void:
	_fuite = (_centre() - point).normalized()
	if _fuite == Vector2.ZERO:
		_fuite = Vector2.RIGHT
	etat = Etat.FUITE
	_minuteur = 2.5
	for m in membres:
		m.jouer("course")


## Au calme : couchés en plein jour et la nuit ; à l'aube et au crépuscule, ils broutent et font quelques pas.
func _vivre(delta: float) -> void:
	var couches := Temps.phase == "jour" or Temps.phase == "nuit"
	for m in membres:
		if couches:
			m.jouer("couche")
			continue
		var pas: Array = _pas_restants.get(m, [])
		if not pas.is_empty() and pas[1] > 0.0:
			pas[1] -= delta
			if not m.avancer(pas[0], _r("vitesse_marche") * delta) or pas[1] <= 0.0:
				_pas_restants.erase(m)
			m.jouer("repos")
		elif randf() < delta * 0.25:
			var vers := Vector2.from_angle(randf() * TAU)
			if m.position.distance_to(_maison) > 40.0:
				vers = (_maison - m.position).normalized()
			_pas_restants[m] = [vers, randf_range(0.8, 2.0)]
		elif randf() < delta * 0.4:
			m.jouer("broute" if randf() < 0.65 else "repos")


func _distance(point: Vector2) -> float:
	var plus_pres := INF
	for m in membres:
		if m.visible:
			plus_pres = minf(plus_pres, m.global_position.distance_to(point))
	return plus_pres


func _centre() -> Vector2:
	var somme := Vector2.ZERO
	for m in membres:
		somme += m.global_position
	return somme / membres.size()


func _mitis_proche() -> Node2D:
	for mitis in get_tree().get_nodes_in_group("mitis"):
		# Même tapie et invisible pour le joueur, ils la sentent (sauf si elle est partie loin).
		if mitis.etat != Mitis.Etat.ABSENTE and _distance(mitis.global_position) < _r("mitis_cases") * 16.0:
			return mitis
	return null
