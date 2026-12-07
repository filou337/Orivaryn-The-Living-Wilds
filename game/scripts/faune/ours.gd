class_name Ours
extends StaticBody2D
## Un ours brun qui défend son coin (fiche docs/fiches/ours.md). Il ne chasse pas le héros.
## Ses états :
## - VIT     (le jour) : il va et vient autour de son coin : mange à un buisson (le vide), pêche au bord de l'eau,
##           se repose ; la nuit, il rentre et dort ;
## - DORT    (la nuit) : courir à moins de 3 cases ou le frapper le réveille ;
## - DRESSE  : le héros est à 6 cases : il se dresse et le regarde ;
## - GROGNE  : le héros est à 3 cases : grognement, puis fausse charge (il s'arrête devant) ;
## - FIXE    : il fixe le héros 3 s ; s'éloigner en marchant le calme ; courir, rester, avancer, frapper : CHARGE ;
## - CHARGE  : il fonce ; un coup de patte (dégâts selon la difficulté, le héros est projeté), puis RENTRE ;
## - RENTRE  : il retourne à son coin et ignore le héros 20 s ;
## - FEU     : le héros est au feu ou tient une torche : il s'arrête à 3 cases, grogne, rentre après 10 s ;
## - SECOUE  : le héros est perché sur l'arbre-refuge : il secoue l'arbre 3 s, puis rentre ;
## - MITIS   : Mitis à 10 cases : il se dresse vers elle et grogne 2 s (il montre où elle est), puis PARTI ;
## - PARTI   : il s'en va du côté opposé, disparaît, et revient à son coin 60 s plus tard.
## - COIN    : le héros entre dans son coin (5 cases) et il le voit : il grogne (selon la difficulté, parfois pas
##             du tout) puis charge, sans fausse charge ; reculer ne suffit plus ;
## - REPRISE : après un coup de patte, le héros encore dans son coin : il recharge 2 s plus tard (2 ou 3 coups
##             au plus selon la difficulté), sinon il rentre.
## Les distances d'alerte, la durée où il fixe et son agressivité dépendent de la difficulté (difficulte.json, ours_*).
## Images : assets/sprites/faune/ours/ours_<animation>.png (cases de 40 × 28, tourné vers la droite).
## L'origine est sous ses pattes. Réglages : section « ours » de reglages.json ; degats_ours dans difficulte.json.

enum Etat { VIT, DORT, DRESSE, GROGNE, FIXE, CHARGE, RENTRE, FEU, SECOUE, MITIS, PARTI, COIN, REPRISE }
const NOMS := ["VIT", "DORT", "DRESSE", "GROGNE", "FIXE", "CHARGE", "RENTRE", "FEU", "SECOUE", "MITIS", "PARTI",
	"COIN", "REPRISE"]
const ENCRE := Color("2A2620")
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "ours"
const CASE := 16.0
const ANIMATIONS := {"marche": 0.18, "charge": 0.09, "dresse": 0.7, "grogne": 0.15, "patte": 0.1, "mange": 0.4,
	"peche": 0.5, "dort": 1.0}

var zone: Zone
var etat := Etat.VIT
var rayon_frappe := 10.0
var _sprite: AnimatedSprite2D
var _coin := Vector2.ZERO
var _vers_gauche := false
var _minuteur := 0.0
var _activite := ""                  # VIT : « aller », « mange », « peche », « repos »
var _but := Vector2.ZERO             # où il va
var _buisson: Node                   # le buisson qu'il va manger
var _distance_fixe := 0.0            # FIXE : à quelle distance était le héros au début
var _fausse_charge_faite := false
var _a_frappe := false
var _coups := 0                      # charges lancées depuis que le héros est entré dans son coin (touchées ou non)
var _ignore := 0.0                   # > 0 : il ignore le héros (après un coup)
var _mitis_vue := Vector2.ZERO
var _depuis_empreinte := 0.0
var vie := 0.0                       # fiche docs/fiches/chasse.md (30)
var retenu := false                  # pris dans un piège (fiche docs/fiches/pieges.md) : il ne bouge plus
var _retour_a := -1.0                # PARTI après une fuite (blessé) ou sa mort : Temps.total de son retour


func _ready() -> void:
	_coin = position
	vie = _vie_max()
	add_to_group("frappables")
	add_to_group("ours")
	_sprite = _creer_sprite()
	add_child(_sprite)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(20, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -2.5)
	add_child(forme)
	_griffer_les_arbres.call_deferred()
	_choisir_activite()


func _r(cle: String) -> float:
	return Reglages.val("ours", cle)


func _process(delta: float) -> void:
	_minuteur -= delta
	_ignore -= delta
	_sprite.flip_h = _vers_gauche
	# Pendant la charge, il ne bloque pas : sinon son corps pousserait le héros devant lui avant le coup.
	if visible:
		collision_layer = 0 if etat == Etat.CHARGE else 1
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	if heros == null:
		return
	var vers_heros := heros.global_position - global_position
	var d := vers_heros.length()
	if not etat in [Etat.MITIS, Etat.PARTI] and _mitis_proche():
		etat = Etat.MITIS
		_minuteur = 2.0
		return
	# Le héros entre dans son coin et il le voit : il va charger (sans fausse charge).
	if etat in [Etat.VIT, Etat.DRESSE, Etat.GROGNE, Etat.FIXE] and _ignore <= 0.0 and Temps.phase != "nuit" \
			and _dans_le_coin(heros) and d < _r("voit_cases") * CASE and not heros.dans_cabane():
		_coups = 0
		etat = Etat.COIN
		_minuteur = Reglages.difficulte("ours_coin_grogne_s")
	# Torche, feu, arbre-refuge : seulement quand il s'occupe du héros.
	if etat in [Etat.DRESSE, Etat.GROGNE, Etat.FIXE, Etat.CHARGE, Etat.COIN, Etat.REPRISE]:
		if heros.est_perche():
			etat = Etat.SECOUE
			_minuteur = _r("secoue_s")
		elif _a_la_lumiere(heros) or heros.dans_cabane():
			etat = Etat.FEU   # (la cabane : il attend devant en grognant, puis il rentre)
			_minuteur = _r("attente_feu_s")
	match etat:
		Etat.VIT:
			var appat := Piege.appat_proche(self)
			if appat:
				_aller(appat.global_position, _r("vitesse_marche"), delta)   # la viande d'un piège, la nuit
				return
			if Temps.phase == "nuit":
				if _aller(_coin, _r("vitesse_marche"), delta):
					etat = Etat.DORT
				return
			_vivre(delta)
			if _ignore <= 0.0 and d < Reglages.difficulte("ours_dresse_cases") * CASE:
				etat = Etat.DRESSE
				_minuteur = 2.0
		Etat.DORT:
			_jouer("dort")
			if Piege.appat_proche(self):
				etat = Etat.VIT   # il sent l'appât
			elif Temps.phase != "nuit":
				etat = Etat.VIT
				_choisir_activite()
			elif d < _r("reveil_cases") * CASE and heros.bruit == Heros.Bruit.COURSE:
				etat = Etat.DRESSE
				_minuteur = 2.0
		Etat.DRESSE:
			_jouer("dresse")
			_regarder(heros.global_position.x)
			if d < Reglages.difficulte("ours_grogne_cases") * CASE:
				_commencer_grognement()
			elif d > Reglages.difficulte("ours_dresse_cases") * CASE and _minuteur <= 0.0:
				etat = Etat.VIT
				_choisir_activite()
		Etat.GROGNE:
			# 1 s de grognement sur place, puis la fausse charge : 2 cases, il s'arrête devant le héros.
			_regarder(heros.global_position.x)
			if _minuteur > 0.0:
				_jouer("grogne")
			elif not _fausse_charge_faite:
				if d < 1.6 * CASE or _aller(_but, _r("vitesse_charge"), delta, "charge"):
					_fausse_charge_faite = true
					etat = Etat.FIXE
					_minuteur = Reglages.difficulte("ours_fixe_s")
					_distance_fixe = d
		Etat.FIXE:
			_jouer("grogne")
			_regarder(heros.global_position.x)
			if heros.bruit == Heros.Bruit.COURSE or d < _distance_fixe - 6.0:
				_charger()   # il court ou il avance
			elif d > _r("calme_cases") * CASE:
				etat = Etat.RENTRE   # il s'est éloigné en marchant : l'ours retourne à ses affaires
				_ignore = 4.0
			elif _minuteur <= 0.0:
				if d > _distance_fixe + CASE:
					_minuteur = 1.0   # il s'éloigne encore : on lui laisse le temps
					_distance_fixe = d
				else:
					_charger()   # il est resté
		Etat.CHARGE:
			if _a_frappe:
				_jouer("patte")
				if _minuteur <= 0.0:
					_apres_charge(heros)
				return
			_aller(heros.global_position, _r("vitesse_charge"), delta, "charge")
			if d < 14.0:
				_coup_de_patte(heros)
			elif _minuteur <= 0.0:
				_apres_charge(heros)   # manqué (roulade, course)
		Etat.COIN:
			# Il grogne un instant (pas du tout en difficile), puis charge.
			_jouer("grogne")
			_regarder(heros.global_position.x)
			if _minuteur <= 0.0:
				_charger()
		Etat.REPRISE:
			_jouer("grogne")
			_regarder(heros.global_position.x)
			if not _dans_le_coin(heros):
				_rentrer()   # il est sorti de son coin : l'ours le laisse
			elif _minuteur <= 0.0:
				_charger()
		Etat.RENTRE:
			if _aller(_coin, _r("vitesse_marche") * 1.5, delta):
				etat = Etat.VIT
				_choisir_activite()
		Etat.FEU:
			# Il reste hors de la lumière, face au héros, et grogne ; puis il rentre.
			var loin := _r("distance_feu_cases") * CASE + _rayon_feu(heros)
			var point := heros.global_position - vers_heros.normalized() * loin
			if _aller(point, _r("vitesse_marche") * 2.0, delta):
				_jouer("grogne")
			_regarder(heros.global_position.x)
			if _minuteur <= 0.0:
				_rentrer()
		Etat.SECOUE:
			var refuge := heros._refuge as Node2D
			if refuge == null:
				_rentrer()
				return
			if _aller(refuge.global_position + Vector2(-14 if global_position.x < refuge.global_position.x else 14, 2), _r("vitesse_marche") * 2.0, delta):
				_jouer("dresse")
				_regarder(refuge.global_position.x)
				refuge._secousse = 0.2   # l'arbre tremble
			if _minuteur <= 0.0:
				_rentrer()
		Etat.MITIS:
			var mitis := _mitis_la_plus_proche()
			if mitis:
				_mitis_vue = mitis.global_position
			_regarder(_mitis_vue.x)
			_jouer("dresse" if fmod(_minuteur, 1.0) > 0.5 else "grogne")
			if _minuteur <= 0.0:
				etat = Etat.PARTI
				_minuteur = 3.0
				_but = global_position + (global_position - _mitis_vue).normalized() * 6.0 * CASE
		Etat.PARTI:
			if visible:
				_aller(_but, _r("vitesse_marche") * 3.0, delta)
				modulate.a = clampf(_minuteur / 1.0, 0.0, 1.0)
				if _minuteur <= 0.0:
					_montrer(false)
					_minuteur = _r("retour_mitis_s")
			elif _retour_a >= 0.0:
				if Temps.total >= _retour_a:   # guéri (2 jours), ou un nouvel ours (5 jours après sa mort)
					_retour_a = -1.0
					vie = _vie_max()
					_minuteur = 0.0
			elif _minuteur <= 0.0 and not _mitis_proche_du_coin():
				position = _coin
				modulate.a = 1.0
				_montrer(true)
				etat = Etat.VIT
				_choisir_activite()


## Le jour : il va d'une occupation à l'autre (manger, pêcher, se reposer) autour de son coin.
func _vivre(delta: float) -> void:
	match _activite:
		"aller":
			if _aller(_but, _r("vitesse_marche"), delta):
				if _buisson != null and _buisson.disponible:
					_activite = "mange"
					_minuteur = _r("mange_s")
				elif zone.eau_proche(zone.case_de(global_position), 1):
					_activite = "peche"
					_minuteur = _r("peche_s")
				else:
					_activite = "repos"
					_minuteur = randf_range(4.0, 8.0)
		"mange":
			_jouer("mange")
			if _minuteur <= 0.0:
				if _buisson != null and _buisson.disponible:
					_buisson.vider()   # il a mangé les baies
				_choisir_activite()
		"peche":
			_jouer("peche")
			if _minuteur <= 0.0:
				_choisir_activite()
		_:
			_jouer("dort")
			if _minuteur <= 0.0:
				_choisir_activite()


func _choisir_activite() -> void:
	_buisson = null
	var tirage := randf()
	if tirage < 0.4:
		_buisson = _buisson_plein()
		if _buisson != null:
			var cote := -1.0 if _buisson.global_position.x > _coin.x else 1.0
			_but = _buisson.global_position + Vector2(cote * 16.0, 4.0)
			_activite = "aller"
			return
	if tirage < 0.75:
		var bord := _bord_de_l_eau()
		if bord != Vector2.INF:
			_but = bord
			_activite = "aller"
			return
	var essai := _coin + Vector2.from_angle(randf() * TAU) * randf_range(1.0, 3.0) * CASE
	_but = essai if zone.est_praticable(essai) else _coin
	_activite = "aller"


func _buisson_plein() -> Node:
	var choix: Node = null
	for cible in get_tree().get_nodes_in_group("frappables"):
		if cible is Buisson and cible.global_position.distance_to(_coin) < _r("cercle_cases") * CASE:
			var recolte := cible.get_node_or_null("Recoltable")
			for enfant in cible.get_children():
				if enfant is Recoltable:
					recolte = enfant
			if recolte != null and recolte.disponible:
				choix = recolte
	return choix


func _bord_de_l_eau() -> Vector2:
	var depart := zone.case_de(_coin)
	var rayon := int(_r("cercle_cases"))
	for k in 30:
		var c := depart + Vector2i(randi_range(-rayon, rayon), randi_range(-rayon, rayon))
		if zone.case_libre(c) and zone.eau_proche(c, 1) and zone.est_praticable(zone.pied_de(c)):
			return zone.pied_de(c)
	return Vector2.INF


## Va vers ce point ; true quand il y est. Il ne passe que là où c'est praticable (il essaie de côté).
## Sur les chemins, il laisse ses empreintes.
func _aller(point: Vector2, vitesse: float, delta: float, animation := "marche") -> bool:
	if retenu:
		_jouer("grogne")
		return false
	var ecart := point - global_position
	if ecart.length() < 3.0:
		return true
	var direction := ecart.normalized()
	var pas := minf(vitesse * delta, ecart.length())
	for essai in [direction, direction.rotated(0.7), direction.rotated(-0.7), direction.rotated(1.4), direction.rotated(-1.4)]:
		if zone.est_praticable(global_position + essai * (pas + 10.0)):
			global_position += essai * pas
			_depuis_empreinte += pas
			if _depuis_empreinte >= _r("empreinte_tous_les_cases") * CASE and zone.lettre(global_position) == ":":
				_depuis_empreinte = 0.0
				var traces := get_tree().get_first_node_in_group("traces")
				if traces:
					traces.ajouter(global_position, essai, "ours")
			break
	_regarder(point.x)
	_jouer(animation)
	return false


func _commencer_grognement() -> void:
	etat = Etat.GROGNE
	_minuteur = 1.0
	_fausse_charge_faite = false
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	_but = global_position + (heros.global_position - global_position).normalized() * 2.0 * CASE


func _charger() -> void:
	_coups += 1
	etat = Etat.CHARGE
	_a_frappe = false
	_minuteur = _r("charge_max_s")


func _coup_de_patte(heros: Heros) -> void:
	_a_frappe = true
	_minuteur = 0.4   # le temps du coup de patte
	if not heros.est_perche() and heros.recevoir_coup(Reglages.difficulte("degats_ours"),
			heros.global_position - global_position, _r("projection_cases") * CASE, true):
		Parametres.vibrer(250)   # il tombe


## Après une charge (touché ou manqué) : le héros encore dans son coin et des coups en réserve : il recharge
## bientôt ; sinon il rentre.
func _apres_charge(heros: Heros) -> void:
	if _dans_le_coin(heros) and _coups < int(Reglages.difficulte("ours_coups_max")):
		etat = Etat.REPRISE
		_minuteur = _r("recharge_s")
	else:
		_rentrer()


func _dans_le_coin(heros: Node2D) -> bool:
	return heros.global_position.distance_to(_coin) < _r("cercle_cases") * CASE


func _rentrer() -> void:
	etat = Etat.RENTRE
	_ignore = _r("ignore_apres_coup_s")


## Le héros le frappe : il ne fuit pas, il s'énerve et charge (même endormi).
func recevoir_frappe() -> bool:
	if not visible or etat in [Etat.PARTI, Etat.MITIS]:
		return false
	# La chasse (fiche docs/fiches/chasse.md) : double dégâts s'il ne s'occupait pas du héros (il mange, pêche,
	# se repose, dort). Mort : son corps reste. Très blessé (1/3) : il s'enfuit et revient guéri 2 jours après.
	var surprise := etat in [Etat.VIT, Etat.DORT] and not retenu
	vie -= EtatJoueur.degats_frappe() * (Reglages.val("chasse", "surprise") if surprise else 1.0)
	if vie <= 0.0:
		_mourir()
	elif vie <= _vie_max() * Reglages.val("chasse", "ours_fuite"):
		var heros := get_tree().get_first_node_in_group("heros") as Node2D
		_partir_loin(heros.global_position if heros else global_position + Vector2.LEFT,
			Reglages.val("chasse", "ours_guerison_jours"))
		EtatJoueur.message.emit("L'ours s'enfuit, blessé", Color("E3CD8B"))
	elif etat != Etat.CHARGE and not retenu:
		_charger()
	return true


## Pris dans un piège (fiche docs/fiches/pieges.md) ; libéré, il charge.
func etre_pris() -> void:
	_jouer("grogne")


func etre_libere() -> void:
	if visible and not etat in [Etat.PARTI, Etat.MITIS]:
		_charger()


func _vie_max() -> float:
	return Reglages.val("chasse", "vie_ours")


## Il s'en va à l'opposé de ce point, disparaît, et revient à son coin dans `jours` jours.
func _partir_loin(depuis: Vector2, jours: float) -> void:
	etat = Etat.PARTI
	_minuteur = 3.0
	_but = global_position + (global_position - depuis).normalized() * 6.0 * CASE
	_retour_a = Temps.total + jours * Temps.duree_jour()


## Tué : son corps reste là ; un nouvel ours arrive dans son coin 5 jours plus tard.
func _mourir() -> void:
	Corps.poser(get_parent(), global_position, "ours", "res://assets/sprites/faune/ours/ours_mort.png",
		Corps.butin_de("ours"), _vers_gauche)
	_montrer(false)
	etat = Etat.PARTI
	_minuteur = 0.0
	_retour_a = Temps.total + Reglages.val("chasse", "retour_jours") * Temps.duree_jour()
	position = _coin


## Pour la sauvegarde : sa vie, et s'il est parti (blessé ou mort), quand il revient.
func etat_sauve() -> Dictionary:
	return {"vie": vie, "retour_a": _retour_a}


func restaurer(donnees: Dictionary) -> void:
	vie = float(donnees.get("vie", _vie_max()))
	_retour_a = float(donnees.get("retour_a", -1.0))
	if _retour_a >= 0.0:
		etat = Etat.PARTI
		_minuteur = 0.0
		_montrer.call_deferred(false)


func _a_la_lumiere(heros: Heros) -> bool:
	if heros.torche_allumee():
		return true
	return _rayon_feu(heros) > 0.0


func _rayon_feu(heros: Heros) -> float:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(heros.global_position):
			return feu.portee()
	return 0.0


func _mitis_la_plus_proche() -> Node2D:
	for mitis in get_tree().get_nodes_in_group("mitis"):
		if mitis.etat != Mitis.Etat.ABSENTE and mitis.global_position.distance_to(global_position) < _r("mitis_cases") * CASE:
			return mitis
	return null


func _mitis_proche() -> bool:
	return visible and _mitis_la_plus_proche() != null


func _mitis_proche_du_coin() -> bool:
	for mitis in get_tree().get_nodes_in_group("mitis"):
		if mitis.etat != Mitis.Etat.ABSENTE and mitis.global_position.distance_to(_coin) < _r("mitis_cases") * CASE:
			return true
	return false


## Au début : il griffe 2 ou 3 troncs autour de son coin (les plus proches).
func _griffer_les_arbres() -> void:
	var arbres := []
	for cible in get_tree().get_nodes_in_group("frappables"):
		if cible is Arbre and not cible is ArbreRefuge and cible.etat == "arbre" \
				and cible.global_position.distance_to(_coin) < _r("cercle_cases") * CASE:
			arbres.append(cible)
	arbres.sort_custom(func(a, b): return a.global_position.distance_to(_coin) < b.global_position.distance_to(_coin))
	for i in mini(int(_r("arbres_griffes")), arbres.size()):
		arbres[i].griffer()


func _montrer(oui: bool) -> void:
	visible = oui
	collision_layer = 1 if oui else 0


func _jouer(nom: String) -> void:
	if _sprite.animation != nom:
		_sprite.play(nom)


func _regarder(x: float) -> void:
	if absf(x - global_position.x) > 2.0:
		_vers_gauche = x < global_position.x


func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 11, 2.5), Color(ENCRE, 0.3))


func _creer_sprite() -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/faune/ours/ours_%s.png" % nom)
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		images.set_animation_loop(nom, nom != "dort")
		for i in planche.get_width() / 40:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 40, 0, 40, 28)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -13)   # les pattes (ligne 27 de la case) sur l'origine
	sprite.play("marche")
	return sprite
