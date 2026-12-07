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


func _ready() -> void:
	_maison = position
	var nombre := 1 + (1 if randf() < 0.5 else 2)   # le cerf + 1 ou 2 biches
	for i in nombre:
		var cerf := Cerf.new("cerf" if i == 0 else "biche")
		cerf.zone = zone
		cerf.position = _place(i)
		get_parent().add_child.call_deferred(cerf)
		membres.append(cerf)
	add_to_group("hardes")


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
	if membres.is_empty() or not is_instance_valid(membres[0]) or not membres[0].is_inside_tree():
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
			if heros and d < heros.portee_bruit("cerf"):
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
			if d < _r("fuite_cases") * 16.0 or (_alerte_depuis > 3.0 and _calme_depuis == 0.0):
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
					etat = Etat.CALME
					_minuteur = 0.0
				else:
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
