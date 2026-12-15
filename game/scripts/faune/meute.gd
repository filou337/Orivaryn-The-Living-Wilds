class_name Meute
extends Node2D
## Une meute de 2 ou 3 loups, et sa tanière (fiche docs/fiches/loup.md). Elle décide pour tous les loups :
## - DORT    (jour, aube) : à la tanière, invisibles ; le héros passe à moins de 3 cases : ils se réveillent ;
## - HURLE   (crépuscule) : assis devant la tanière, ils hurlent de temps en temps (arcs à l'écran, instinct) ;
## - RODE    (nuit) : ils tournent en groupe sur un grand cercle autour de la tanière ;
## - SUIT    : le héros est à 8 cases : ils le suivent à 6 cases ; trop près (4 cases) : grognement ou charge ;
##             après 30 s sans qu'il approche : le plus proche s'avance et gronde (intimidation, voir _intimide) ;
## - GRONDE  (facile, moyen) : le plus proche gronde 1,5 s ; le héros toujours près : il charge ;
## - CHARGE  : un seul loup fonce et mord (dégâts selon la difficulté), puis RECUL de 3 cases, et 4 s d'attente ;
## - ATTEND  : le héros est au feu, tient une torche ou est perché : ils attendent à distance 20 s, puis partent ;
## - FUIT    : frappés (2 coups, 1 avec un outil) : toute la meute détale ;
## - PARTIE  : invisibles à la tanière jusqu'au crépuscule suivant (après une fuite, 2 morsures, l'attente).
## - CHASSE  (nuit) : ils sentent le troupeau de moutons (12 cases) sans feu près de l'enclos : ils tournent autour
##             10 s (les moutons bêlent), puis un mouton est tué et ils partent ; le héros près d'eux : SUIT.
## Réglages : section « loup » de reglages.json,
## et degats_loup, loup_previent, loup_vie_min dans difficulte.json.

enum Etat { DORT, HURLE, RODE, SUIT, GRONDE, CHARGE, RECUL, ATTEND, FUIT, PARTIE, CHASSE }
const NOMS := ["DORT", "HURLE", "RODE", "SUIT", "GRONDE", "CHARGE", "RECUL", "ATTEND", "FUIT", "PARTIE", "CHASSE"]

var zone: Zone
var etat := Etat.DORT
var loups: Array[Loup] = []
var _taniere := Vector2.ZERO
var _centre := Vector2.ZERO          # le point autour duquel la meute se tient
var _angle := 0.0                    # la nuit : où elle en est sur son cercle
var _minuteur := 0.0
var _recharge := 0.0                 # avant de pouvoir charger de nouveau
var _morsures := 0
var _coups := 0
var _image_coup := -1                # un seul coup compté par frappe, même s'il touche deux loups
var _attaquant: Loup
var _depart_charge := Vector2.ZERO
var _vu_le_jour := false             # PARTIE : il faut qu'un jour passe avant de revenir
var _prochain_hurlement := 0.0
var _proie: Troupeau                 # CHASSE : le troupeau attaqué
var _onde: Node2D                    # les arcs du hurlement, dessinés près du héros
var _onde_age := -1.0
var _onde_sens := Vector2.ZERO
var _nombre := 0                    # combien de loups au départ (la meute se reforme 5 jours après un mort)
var _mort_a := -1.0                 # Temps.total du dernier loup tué (-1 : aucun)
var _a_garder := -1                 # partie reprise : combien de loups vivaient (les autres sont retirés)
var _pris: Array[Loup] = []         # loups retenus par un piège (fiche docs/fiches/pieges.md) : hors de la meute
var _suivi_s := 0.0                 # depuis combien de temps la meute suit le héros (SUIT)
var _intimide := false              # GRONDE est une intimidation : le héros immobile depuis immobile_s


func _ready() -> void:
	_taniere = position
	_centre = position
	add_to_group("meutes")
	_nombre = 2 + (1 if randf() < 0.5 else 0)
	for i in _nombre:
		_nouveau_loup(i)
	_onde = Node2D.new()
	_onde.top_level = true
	_onde.z_index = 100
	_onde.draw.connect(_dessiner_onde)
	add_child(_onde)


func _nouveau_loup(i: int) -> void:
	var loup := Loup.new()
	loup.meute = self
	loup.zone = zone
	loup.position = _taniere + _decalage(i)
	loup.visible = false
	get_parent().add_child.call_deferred(loup)
	loups.append(loup)


func _decalage(i: int) -> Vector2:
	return [Vector2(0, 0), Vector2(-14, 8), Vector2(14, 10)][i]


func _r(cle: String) -> float:
	return Reglages.val("loup", cle)


func _process(delta: float) -> void:
	_se_reformer()
	if loups.is_empty() or not loups[0].is_inside_tree():
		return
	if _a_garder >= 0:
		while loups.size() > _a_garder:   # partie reprise : les loups tués ne reviennent pas
			loups.pop_back().queue_free()
		_a_garder = -1
		if loups.is_empty():
			return
	_minuteur -= delta
	_recharge -= delta
	_animer_onde(delta)
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	if heros == null:
		return
	var d := _distance(heros.global_position)
	var actifs := not etat in [Etat.DORT, Etat.PARTIE, Etat.FUIT]
	match etat:
		Etat.DORT:
			_montrer(false)
			if Temps.phase == "crepuscule":
				etat = Etat.HURLE
				_prochain_hurlement = 1.0
			elif Temps.phase == "nuit":
				etat = Etat.RODE
			elif heros.global_position.distance_to(_taniere) < 3 * 16:
				_montrer(true)   # réveillés en passant trop près de la tanière
				_suivre()
		Etat.HURLE:
			_montrer(true)
			_rester_autour(_taniere, delta, "assis")
			_prochain_hurlement -= delta
			if _prochain_hurlement <= 0.0:
				_hurler(heros)
			if Temps.phase == "nuit":
				etat = Etat.RODE
			elif Temps.phase != "crepuscule":
				etat = Etat.DORT
			elif d < _r("repere_cases") * 16:
				_suivre()
		Etat.RODE:
			_montrer(true)
			var appat := Piege.appat_proche(loups[0])
			if appat:
				# La viande d'un piège : le premier y va tout droit, les autres l'entourent.
				loups[0].aller_vers(appat.global_position, _r("vitesse_rode"), delta)
				for i in range(1, loups.size()):
					loups[i].aller_vers(appat.global_position + _decalage(i) * 1.6, _r("vitesse_rode"), delta)
				if Temps.phase != "nuit":
					_partir()
				elif d < _r("repere_cases") * 16:
					_suivre()
				return
			_angle += _r("vitesse_rode") / (_r("cercle_cases") * 16.0) * delta
			_centre = _taniere + Vector2.from_angle(_angle) * _r("cercle_cases") * 16.0
			if not zone.est_praticable(_centre):
				_centre = _taniere + Vector2.from_angle(_angle) * _r("cercle_cases") * 8.0
			_rester_autour(_centre, delta, "marche", _r("vitesse_rode"))
			if Temps.phase != "nuit":
				_partir()   # l'aube : ils rentrent
			elif d < _r("repere_cases") * 16:
				_suivre()
			else:
				_sentir_le_troupeau()
		Etat.CHASSE:
			# Ils tournent autour de l'enclos ; les moutons bêlent. Au bout du temps, un mouton est tué.
			if _proie == null or not _proie.vulnerable():
				_finir_chasse()
				_partir()
				return
			var t := Time.get_ticks_msec() / 1500.0
			for i in loups.size():
				var autour := _proie.enclos() + Vector2.from_angle(t + i * TAU / loups.size()) * 3.0 * 16
				if loups[i].aller_vers(autour, _r("vitesse_marche") * 1.5, delta, "course"):
					loups[i].jouer("gronde")
			if d < _r("repere_cases") * 16:
				_finir_chasse()
				_suivre()   # le héros arrive : ils s'occupent de lui
			elif _minuteur <= 0.0:
				_proie.tuer_un()
				_finir_chasse()
				_partir()
		Etat.SUIT:
			if _a_l_abri(heros):
				etat = Etat.ATTEND
				_minuteur = _r("attente_abri_s")
				return
			var sens := (_centre_meute() - heros.global_position).normalized()
			if sens == Vector2.ZERO:
				sens = Vector2.RIGHT
			_rester_autour(heros.global_position + sens * _r("suivi_cases") * 16.0, delta, "marche", _r("vitesse_marche"))
			for loup in loups:
				if loup.global_position.distance_to(heros.global_position) < 5 * 16:
					loup.tourner_vers(heros.global_position.x)
			_suivi_s += delta
			if d > _r("repere_cases") * 16 * 1.5:
				_retour_normal()
			elif _suivi_s >= _r("immobile_s") and _recharge <= 0.0 and d >= _r("gronde_cases") * 16:
				# Le héros ne bouge plus (fiche loup.md, « Le héros reste immobile ») : le plus proche s'avance et gronde.
				etat = Etat.GRONDE
				_intimide = true
				_minuteur = _r("gronde_s")
				_attaquant = _plus_proche(heros.global_position)
			elif d < _r("gronde_cases") * 16 and _recharge <= 0.0:
				if EtatJoueur.vie <= Reglages.difficulte("loup_vie_min"):
					_partir()   # facile : on ne meurt pas des loups
				elif Reglages.difficulte("loup_previent") > 0.0:
					etat = Etat.GRONDE
					_suivi_s = 0.0
					_minuteur = _r("gronde_s")
					_attaquant = _plus_proche(heros.global_position)
				else:
					_charger(heros)
		Etat.GRONDE:
			if _intimide and _attaquant.global_position.distance_to(heros.global_position) > _r("gronde_cases") * 16 + 4:
				# L'intimidation : il s'avance d'abord jusqu'à 4 cases (le grognement commence en arrivant ; 4 px de
				# marge : il s'arrête un peu avant le point visé).
				var face := heros.global_position + (_attaquant.global_position - heros.global_position).normalized() * (_r("gronde_cases") * 16 - 4)
				_attaquant.aller_vers(face, _r("vitesse_marche"), delta, "marche")
				_minuteur = _r("gronde_s")
				return
			_attaquant.jouer("gronde")
			_attaquant.tourner_vers(heros.global_position.x)
			if _a_l_abri(heros):
				etat = Etat.ATTEND
				_minuteur = _r("attente_abri_s")
				_intimide = false
			elif _intimide and (EtatJoueur.en_course or heros._roulade_reste > 0.0):
				_intimide = false
				_charger(heros)   # il fuit : le loup charge
			elif _intimide and _minuteur <= 0.0:
				_intimide = false
				_partir()   # il a tenu bon : la meute repart (comme devant un feu)
			elif _minuteur <= 0.0:
				if d < _r("gronde_cases") * 16:
					_charger(heros)
				else:
					etat = Etat.SUIT
		Etat.CHARGE:
			if _a_l_abri(heros):
				etat = Etat.ATTEND
				_minuteur = _r("attente_abri_s")
				return
			_attaquant.aller_vers(heros.global_position, _r("vitesse_charge"), delta, "course")
			if _attaquant.global_position.distance_to(heros.global_position) < 8.0:
				_mordre(heros)
			elif _minuteur <= 0.0:
				_reculer(heros)   # il l'a manqué (roulade, course)
		Etat.RECUL:
			var loin := heros.global_position + (_attaquant.global_position - heros.global_position).normalized() * _r("recul_cases") * 16.0
			if _attaquant.aller_vers(loin, _r("vitesse_marche") * 1.5, delta, "course") or _minuteur <= 0.0:
				if _morsures >= int(_r("morsures_max")):
					_partir()
				else:
					etat = Etat.SUIT
		Etat.ATTEND:
			# Ils tournent à distance (hors de la lumière), chacun de son côté, puis repartent.
			var distance := _r("distance_feu_cases") * 16.0 + _rayon_abri(heros)
			for loup in loups:
				var sens := (loup.global_position - heros.global_position).normalized().rotated(0.4 * delta)
				if sens == Vector2.ZERO:
					sens = Vector2.RIGHT
				if loup.aller_vers(heros.global_position + sens * distance, _r("vitesse_marche"), delta):
					loup.jouer("assis")
				loup.tourner_vers(heros.global_position.x)
			if _minuteur <= 0.0:
				_partir()
			elif not _a_l_abri(heros) and _minuteur < _r("attente_abri_s") - 1.0:
				etat = Etat.SUIT   # il est sorti de son abri
		Etat.FUIT:
			for loup in loups:
				var fuite := (loup.global_position - heros.global_position).normalized()
				loup.aller_vers(loup.global_position + fuite * 40.0, _r("vitesse_charge"), delta, "course")
				loup.modulate.a = clampf(_minuteur / 0.6, 0.0, 1.0)
			if _minuteur <= 0.0:
				_cacher_a_la_taniere()   # (_partir : ils guérissent)
		Etat.PARTIE:
			for loup in loups:
				if loup.visible and loup.aller_vers(_taniere, _r("vitesse_marche") * 1.5, delta, "marche"):
					loup.visible = false
			if Temps.phase == "jour":
				_vu_le_jour = true
			elif Temps.phase == "crepuscule" and _vu_le_jour:
				_vu_le_jour = false
				etat = Etat.DORT


## Le héros frappe un loup : il perd de la vie (double s'il ne l'avait pas repéré : la meute rôde ou chasse ;
## fiche docs/fiches/chasse.md). Un loup tué fait fuir la meute ; sinon, elle fuit au 2e coup.
func loup_frappe(loup: Loup) -> bool:
	if loup in _pris:
		# Retenu par un piège : il prend les coups, sans surprise (il voit le héros).
		loup.vie -= EtatJoueur.degats_frappe()
		if loup.vie <= 0.0:
			_tuer(loup)
		return true
	if etat in [Etat.DORT, Etat.PARTIE, Etat.FUIT]:
		return false
	var surprise := etat in [Etat.RODE, Etat.CHASSE, Etat.HURLE]
	loup.vie -= EtatJoueur.degats_frappe() * (Reglages.val("chasse", "surprise") if surprise else 1.0)
	var tue := loup.vie <= 0.0
	if tue:
		_tuer(loup)
	if Engine.get_process_frames() == _image_coup and not tue:
		return true   # un seul coup compté par frappe, même s'il touche deux loups
	_image_coup = Engine.get_process_frames()
	_coups += 1
	if not tue and _coups < int(_r("coups_fuite")) and etat in [Etat.RODE, Etat.HURLE, Etat.CHASSE]:
		_finir_chasse()
		etat = Etat.SUIT   # touchés sans l'avoir vu (une flèche de loin) : ils viennent vers lui
	if tue or _coups >= int(_r("coups_fuite")):
		_finir_chasse()
		etat = Etat.FUIT
		_minuteur = 2.0
		EtatJoueur.message.emit("Les loups s'enfuient", Color("E3CD8B"))
	return true


## Un loup tué : son corps reste là (fiche docs/fiches/chasse.md) ; il manque à la meute pendant 5 jours.
func _tuer(loup: Loup) -> void:
	Corps.poser(loup.get_parent(), loup.global_position, "loup", "res://assets/sprites/faune/loup/loup_mort.png",
		Corps.butin_de("loup"), loup.vers_gauche())
	loups.erase(loup)
	_pris.erase(loup)
	if _attaquant == loup:
		_attaquant = null
	loup.queue_free()
	_mort_a = Temps.total
	if loups.is_empty():
		etat = Etat.PARTIE


## 5 jours après le dernier loup tué, la meute est de nouveau au complet, à la tanière (si elle y dort ou
## qu'il n'en reste plus).
func _se_reformer() -> void:
	if _mort_a < 0.0 or Temps.total < _mort_a + Reglages.val("chasse", "retour_jours") * Temps.duree_jour():
		return
	if not loups.is_empty() and not etat in [Etat.DORT, Etat.PARTIE]:
		return
	while loups.size() < _nombre:
		_nouveau_loup(loups.size())
	_mort_a = -1.0
	etat = Etat.PARTIE
	_vu_le_jour = Temps.phase == "jour"


## Un loup pris dans un piège : il quitte la meute le temps de la retenue ; les autres s'enfuient.
func loup_pris(loup: Loup) -> void:
	loups.erase(loup)
	_pris.append(loup)
	if _attaquant == loup:
		_attaquant = null
	_finir_chasse()
	if loups.is_empty():
		etat = Etat.PARTIE
	elif not etat in [Etat.FUIT, Etat.PARTIE, Etat.DORT]:
		etat = Etat.FUIT
		_minuteur = 2.0
		EtatJoueur.message.emit("Les loups s'enfuient", Color("E3CD8B"))


## Libéré : il s'enfuit et rejoint la meute à la tanière.
func loup_libere(loup: Loup) -> void:
	if not loup in _pris:
		return
	_pris.erase(loup)
	loups.append(loup)
	loup.vie = Reglages.val("chasse", "vie_loup")
	loup.global_position = _taniere + _decalage(loups.size() - 1)
	loup.visible = false
	if etat != Etat.FUIT:
		etat = Etat.PARTIE
		_vu_le_jour = Temps.phase == "jour"


## Pour la sauvegarde : les loups vivants (les retenus comptent), le dernier tué.
func etat_sauve() -> Dictionary:
	return {"vivants": loups.size() + _pris.size(), "nombre": _nombre, "mort_a": _mort_a}


func restaurer(donnees: Dictionary) -> void:
	_nombre = maxi(int(donnees.get("nombre", _nombre)), loups.size())
	_mort_a = float(donnees.get("mort_a", -1.0))
	var vivants := int(donnees.get("vivants", loups.size()))
	while loups.size() < mini(vivants, _nombre):
		_nouveau_loup(loups.size())
	_a_garder = vivants


## La nuit : le troupeau sans protection, assez près ? On y va.
func _sentir_le_troupeau() -> void:
	for troupeau in get_tree().get_nodes_in_group("troupeaux"):
		if troupeau.vulnerable() and _centre_meute().distance_to(troupeau.enclos()) < Reglages.val("mouton", "loup_odeur_cases") * 16:
			_proie = troupeau
			_proie.en_danger = true
			etat = Etat.CHASSE
			_minuteur = Reglages.val("mouton", "attaque_s")
			return


func _finir_chasse() -> void:
	if _proie:
		_proie.en_danger = false
	_proie = null


func _suivre() -> void:
	etat = Etat.SUIT
	_coups = 0
	_suivi_s = 0.0


func _charger(heros: Heros) -> void:
	etat = Etat.CHARGE
	_suivi_s = 0.0
	_attaquant = _plus_proche(heros.global_position)
	_depart_charge = _attaquant.global_position
	_minuteur = 2.0


func _mordre(heros: Heros) -> void:
	if not heros.est_perche() and \
			heros.recevoir_coup(Reglages.difficulte("degats_loup"), heros.global_position - _attaquant.global_position, 12.0):
		Parametres.vibrer(150)
		_morsures += 1
	_reculer(heros)


func _reculer(_heros: Heros) -> void:
	etat = Etat.RECUL
	_minuteur = 1.5
	_recharge = _r("recharge_s")


## Ils s'en vont (vers la tanière) et ne reviennent qu'au crépuscule suivant.
func _partir() -> void:
	etat = Etat.PARTIE
	_vu_le_jour = Temps.phase == "jour"
	_morsures = 0
	_coups = 0
	for loup in loups:
		loup.vie = Reglages.val("chasse", "vie_loup")   # un loup blessé qui s'en va guérit


func _cacher_a_la_taniere() -> void:
	for i in loups.size():
		loups[i].global_position = _taniere + _decalage(i)
		loups[i].modulate.a = 1.0
	_montrer(false)
	_partir()


func _retour_normal() -> void:
	etat = Etat.RODE if Temps.phase == "nuit" else (Etat.HURLE if Temps.phase == "crepuscule" else Etat.PARTIE)
	_morsures = 0
	_coups = 0


## Les loups se placent autour de ce point (en léger désordre) ; arrivés, ils s'assoient (ou l'animation donnée).
func _rester_autour(point: Vector2, delta: float, arrive: String, vitesse := 40.0) -> void:
	for i in loups.size():
		if loups[i] == _attaquant and etat in [Etat.GRONDE, Etat.CHARGE, Etat.RECUL]:
			continue
		if loups[i].aller_vers(point + _decalage(i) * 1.6, vitesse, delta, "marche"):
			loups[i].jouer(arrive if arrive != "marche" else "assis")


func _hurler(heros: Heros) -> void:
	_prochain_hurlement = randf_range(8.0, 14.0)
	for loup in loups:
		loup.jouer("hurle")
	if heros.global_position.distance_to(_taniere) < _r("hurlement_cases") * 16.0:
		_onde_age = 0.0
		_onde_sens = (_taniere - heros.global_position).normalized()
		EtatJoueur.instinct = maxf(EtatJoueur.instinct, 30.0)   # l'instinct frémit


func _animer_onde(delta: float) -> void:
	if _onde_age < 0.0:
		return
	_onde_age += delta
	if _onde_age > 2.0:
		_onde_age = -1.0
	_onde.queue_redraw()


## Trois petits arcs papier qui montent, du côté de la meute, vers le bord de l'écran.
func _dessiner_onde() -> void:
	if _onde_age < 0.0:
		return
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros == null:
		return
	var teinte := Color.WHITE
	for lumiere in get_tree().get_nodes_in_group("lumiere_monde"):
		teinte = (lumiere as CanvasModulate).color
	var papier := Color(0.976 / maxf(teinte.r, 0.05), 0.965 / maxf(teinte.g, 0.05), 0.937 / maxf(teinte.b, 0.05))
	# Du côté de la meute, mais toujours dans la vue (près du bord).
	var vue := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var base := heros.global_position + _onde_sens * 90.0 + Vector2(0, -20)
	base = base.clamp(vue.position + Vector2(16, 30), vue.end - Vector2(16, 16))
	for i in 3:
		var t := _onde_age - i * 0.3
		if t < 0.0 or t > 1.4:
			continue
		var centre := base + Vector2(0, -t * 14.0)
		var angle := _onde_sens.angle()
		_onde.draw_arc(centre, 3.0 + t * 4.0, angle - 0.7, angle + 0.7, 8, Color(papier, 1.0 - t / 1.4), 1.0)


func _montrer(oui: bool) -> void:
	for loup in loups:
		loup.visible = oui


func _a_l_abri(heros: Heros) -> bool:
	if heros.est_perche() or heros.torche_allumee() or heros.dans_cabane():
		return true
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(heros.global_position):
			return true
	return false


func _rayon_abri(heros: Heros) -> float:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(heros.global_position):
			return feu.portee()
	return 0.0


func _distance(point: Vector2) -> float:
	var plus_pres := INF
	for loup in loups:
		if loup.visible:
			plus_pres = minf(plus_pres, loup.global_position.distance_to(point))
	return plus_pres


func _plus_proche(point: Vector2) -> Loup:
	var choisi := loups[0]
	for loup in loups:
		if loup.global_position.distance_to(point) < choisi.global_position.distance_to(point):
			choisi = loup
	return choisi


func _centre_meute() -> Vector2:
	var somme := Vector2.ZERO
	for loup in loups:
		somme += loup.global_position
	return somme / loups.size()


