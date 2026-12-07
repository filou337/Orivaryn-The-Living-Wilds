class_name Mitis
extends Node2D
## Mitis, la créature cachée (version simple). Fiches : docs/fiches/mitis.md, mitis_apparence.md, mitis_chiffres.md
## Réglages : sections "mitis" de reglages.json, "degats_mitis" de difficulte.json.
##
## Machine à états (un seul état à la fois) :
##   CACHEE   le jour : tapie dans sa cachette ; elle peut quand même bondir si on s'approche en faisant du bruit
##   RODE     la nuit : marche lentement autour de sa cachette, en écoutant
##   APPROCHE elle a entendu le héros : elle va en silence là où elle l'a entendu
##   CHERCHE  elle est arrivée, n'entend plus rien : elle attend un peu, puis repart rôder (perd la trace)
##   SIGNAL   le héros est tout près : 0,5 s de signal (pointes dressées, yeux), l'instinct est au maximum
##   BOND     elle bondit en ligne droite vers là où était le héros au début du signal
##   TOUCHEE  frappée pendant le signal (la frappe viendra plus tard) : elle crie et recule
##   FUITE    après une attaque : elle s'enfuit très vite et s'efface
##   ABSENTE  partie ; elle réapparaît à sa cachette après un moment
## Elle n'entre jamais dans le cercle de lumière d'un feu allumé.
## Le groupe "mitis" et les variables `repere` / `en_signal` sont lus par l'instinct (instinct.gd).

enum Etat { CACHEE, RODE, APPROCHE, CHERCHE, SIGNAL, BOND, TOUCHEE, FUITE, ABSENTE }

const ENCRE := Color("2A2620")
const CASE := 16.0
## Animations : nom → durée d'une image (s). "fuit" n'a pas d'images à elle : c'est "rode", joué 3 fois plus vite.
const ANIMATIONS := {"tapie": 0.5, "rode": 0.18, "signal": 0.12, "bond": 0.12, "touchee": 0.3}
const VITESSE_ANIM_FUITE := 3.0
const RAYON_RODE := 8.0 * CASE     # elle rôde à moins de 8 cases de sa cachette
const DUREE_FUITE := 1.5
const DUREE_TOUCHEE := 0.3
const DUREE_APPROCHE_MAX := 15.0  # au-delà, elle renonce à atteindre l'endroit du bruit
const PORTEE_TOUCHE := 12.0         # pixels : distance à laquelle le bond touche le héros

var zone: Zone
var etat := Etat.CACHEE
var repere := false       # elle sait où est le héros (elle l'entend en ce moment)
var en_signal := false    # elle va bondir
var cachette := Vector2.ZERO
var test_reste := 0.0     # > 0 : outil de test F8, elle se comporte comme la nuit pendant ce temps

var _minuteur := 0.0
var _cible := Vector2.ZERO        # là où elle va
var _direction := Vector2.RIGHT   # sens du mouvement (pour choisir l'animation)
var _depart_bond := Vector2.ZERO
var _a_touche := false            # le bond en cours a déjà touché (ou été esquivé)
var _retour_frappee := false
var _appel_reste := 0.0           # > 0 : elle a entendu un coup sur un arbre et ira voir dans ce temps-là
var _appel_point := Vector2.ZERO  # où était ce coup
var _regard := "cote"
var _corps: AnimatedSprite2D
var _yeux: AnimatedSprite2D       # les yeux, à part : ils brillent la nuit (voir _process)
var _oiseau: OiseauMitis          # perché sur son dos (son rôle dépend de la difficulté)
var rayon_frappe := 14.0           # son corps est large : le coup l'atteint un peu plus loin


func _ready() -> void:
	add_to_group("frappables")
	add_to_group("mitis")
	cachette = position
	_corps = _creer_sprite("mitis_%s_%s")
	_yeux = _creer_sprite("mitis_yeux_%s_%s")
	add_child(_corps)
	add_child(_yeux)
	_oiseau = OiseauMitis.new()
	_oiseau.mitis = self
	add_child(_oiseau)   # ajouté après : dessiné par-dessus elle
	_aller(Etat.CACHEE)


func _r(cle: String) -> float:
	return Reglages.val("mitis", cle)


func _est_nuit() -> bool:
	return Temps.facteur_nuit > 0.5 or test_reste > 0.0


func _process(delta: float) -> void:
	_minuteur -= delta
	test_reste = maxf(test_reste - delta, 0.0)
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	var vivant := heros != null and EtatJoueur.en_vie
	# Elle repère le héros si elle l'entend, ou si son oiseau le voit (facile, difficile).
	repere = vivant and (_entend(heros) or _oiseau.voit_heros)
	# Un coup sur un arbre entendu le soir : le moment venu, si elle n'est pas déjà occupée, elle va voir.
	if _appel_reste > 0.0:
		_appel_reste -= delta
		if _appel_reste <= 0.0 and visible and etat in [Etat.CACHEE, Etat.RODE, Etat.CHERCHE]:
			_cible = _appel_point
			_aller(Etat.APPROCHE)
	match etat:
		Etat.CACHEE:
			_jouer("tapie")
			if _est_nuit():
				_aller(Etat.RODE)
			elif repere and _peut_attaquer(heros):
				_commencer_signal(heros)
		Etat.RODE:
			if not _est_nuit():
				_cible = cachette
				if _marcher(_r("vitesse_rode"), delta):
					_aller(Etat.CACHEE)
			elif repere:
				_cible = heros.global_position
				_aller(Etat.APPROCHE)
			elif _marcher(_r("vitesse_rode"), delta) or _minuteur <= 0.0:
				_choisir_promenade()
		Etat.APPROCHE:
			if repere:
				_cible = heros.global_position   # elle suit le bruit
				if _peut_attaquer(heros):
					_commencer_signal(heros)
					return
			# Arrivée, bloquée, ou trop longue à arriver (de l'autre côté de l'eau…) : elle cherche sur place.
			if _marcher(_r("vitesse_approche"), delta) or _minuteur <= 0.0:
				_aller(Etat.CHERCHE)
		Etat.CHERCHE:
			_jouer("tapie")
			if repere:
				_cible = heros.global_position
				_aller(Etat.APPROCHE)
			elif _minuteur <= 0.0:
				_aller(Etat.RODE)
		Etat.SIGNAL:
			_jouer("signal")
			if _minuteur <= 0.0:
				_aller(Etat.BOND)
		Etat.BOND:
			_bondir(heros, delta)
		Etat.TOUCHEE:
			_jouer("touchee")
			if _minuteur <= 0.0:
				_fuir(heros, true)
		Etat.FUITE:
			_jouer("rode")   # (joué 3 fois plus vite : voir VITESSE_ANIM_FUITE)
			global_position += _direction * _r("vitesse_fuite") * delta
			modulate.a = clampf(_minuteur / 0.5, 0.0, 1.0)   # elle s'efface à la fin
			if _minuteur <= 0.0:
				_aller(Etat.ABSENTE)
		Etat.ABSENTE:
			if _minuteur <= 0.0:
				var loin := heros == null or heros.global_position.distance_to(cachette) > 6 * CASE
				if loin:
					global_position = cachette
					visible = true
					modulate.a = 1.0
					_aller(Etat.CACHEE)
				else:
					_minuteur = 5.0   # le héros est près de sa cachette : elle attend encore
	en_signal = etat == Etat.SIGNAL
	_mettre_a_jour_sprites()


## Un coup sur un arbre (appelé par l'arbre). Le jour, ce bruit compte seulement comme une course (voir _entend).
## Le soir et la nuit, elle l'entend jusqu'à appel_cases, et viendra voir 10 à 20 s plus tard (pas tout de suite).
func entendre_coup(point: Vector2) -> void:
	if Temps.facteur_nuit <= 0.0 and test_reste <= 0.0:
		return
	if global_position.distance_to(point) > _r("appel_cases") * CASE or _appel_reste > 0.0:
		return
	_appel_point = point
	_appel_reste = randf_range(_r("appel_delai_min_s"), _r("appel_delai_max_s"))


## Elle entend le héros ? Ça dépend de ce qu'il fait (immobile, marche, course / dash, récolte).
func _entend(heros: Heros) -> bool:
	var cle: String = "alerte_recolte" if heros.ramasse_en_cours() else \
		["alerte_immobile", "alerte_marche", "alerte_course"][heros.bruit]
	return global_position.distance_to(heros.global_position) < _r(cle) * CASE


## Le héros est assez près pour le signal, et pas à l'abri d'un feu.
func _peut_attaquer(heros: Heros) -> bool:
	return global_position.distance_to(heros.global_position) <= _r("signal_cases") * CASE \
		and not _dans_la_lumiere(heros.global_position)


func _dans_la_lumiere(point: Vector2) -> bool:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(point):
			return true
	return false


## Avance vers _cible ; renvoie vrai une fois arrivée (ou bloquée : eau, arbre, lumière d'un feu).
## Devant un obstacle, elle essaie de le longer (seulement à l'horizontale, ou seulement à la verticale).
func _marcher(vitesse: float, delta: float) -> bool:
	var reste := _cible - global_position
	if reste.length() < 2.0:
		return true
	_direction = reste.normalized()
	var pas := _direction * minf(vitesse * delta, reste.length())
	var trouve := false
	for essai in [pas, Vector2(signf(pas.x) * pas.length(), 0), Vector2(0, signf(pas.y) * pas.length())]:
		var suivant: Vector2 = global_position + essai
		if essai != Vector2.ZERO and zone.est_praticable(suivant) and not _dans_la_lumiere(suivant):
			global_position = suivant
			_direction = essai.normalized()
			trouve = true
			break
	if not trouve:
		return true   # bloquée de tous les côtés : elle s'arrête là
	_jouer("rode")
	return false


func _choisir_promenade() -> void:
	for essai in 8:
		var point := cachette + Vector2.from_angle(randf() * TAU) * randf_range(2.0, RAYON_RODE / CASE) * CASE
		if zone.est_praticable(point) and not _dans_la_lumiere(point):
			_cible = point
			break
	_minuteur = 12.0   # si elle n'arrive pas, elle choisit un autre endroit


func _commencer_signal(heros: Heros) -> void:
	_depart_bond = global_position
	_cible = heros.global_position   # elle bondira là où il est maintenant
	_direction = (_cible - global_position).normalized()
	_aller(Etat.SIGNAL)


## Le bond : en ligne droite, bond_cases en bond_s. S'il touche le héros : dégâts et recul, sauf pendant
## une roulade (invulnérable : esquivée). Dans les deux cas, elle s'enfuit ensuite.
func _bondir(heros: Heros, delta: float) -> void:
	_jouer("bond")
	var vitesse := _r("bond_cases") * CASE / _r("bond_s")
	var suivant := global_position + _direction * vitesse * delta
	if zone.est_praticable(suivant) and not _dans_la_lumiere(suivant):
		global_position = suivant
	if heros and EtatJoueur.en_vie and not _a_touche \
			and global_position.distance_to(heros.global_position) < PORTEE_TOUCHE:
		_a_touche = true
		if not EtatJoueur.invulnerable:
			EtatJoueur.modifier_jauges(-Reglages.difficulte("degats_mitis"))
			heros.projeter(_direction, _r("projection_cases") * CASE)
			Parametres.vibrer(200)
	if _minuteur <= 0.0:
		_fuir(heros, false)


## Appelée par la frappe du héros (à venir) : pendant le signal, elle est touchée et s'enfuit longtemps.
## Renvoie vrai si la frappe a compté.
## Le héros la frappe (groupe « frappables ») : seulement pendant son signal (voir frapper).
func recevoir_frappe() -> bool:
	return frapper()


func frapper() -> bool:
	if etat != Etat.SIGNAL:
		return false
	_aller(Etat.TOUCHEE)
	return true


func _fuir(heros: Heros, frappee: bool) -> void:
	_retour_frappee = frappee
	var loin_de := heros.global_position if heros else global_position + Vector2.LEFT
	_direction = (global_position - loin_de).normalized()
	if _direction == Vector2.ZERO:
		_direction = Vector2.RIGHT
	_aller(Etat.FUITE)


func _aller(nouvel_etat: Etat) -> void:
	etat = nouvel_etat
	match etat:
		Etat.CACHEE:
			_minuteur = 0.0
		Etat.RODE:
			_choisir_promenade()
		Etat.APPROCHE:
			_minuteur = DUREE_APPROCHE_MAX
		Etat.CHERCHE:
			_minuteur = _r("recherche_s")
		Etat.SIGNAL:
			_minuteur = _r("signal_s")
		Etat.BOND:
			_minuteur = _r("bond_s")
			_a_touche = false
		Etat.TOUCHEE:
			_minuteur = DUREE_TOUCHEE
		Etat.FUITE:
			_minuteur = DUREE_FUITE
		Etat.ABSENTE:
			visible = false
			_oiseau.etat = OiseauMitis.Etat.PERCHE   # il revient avec elle
			if _retour_frappee:
				_minuteur = randf_range(_r("retour_frappee_min_s"), _r("retour_frappee_max_s"))
			else:
				_minuteur = randf_range(_r("retour_min_s"), _r("retour_max_s"))


## Choisit la direction de l'animation (profil, face, dos) et fait briller les yeux la nuit.
func _mettre_a_jour_sprites() -> void:
	if absf(_direction.x) >= absf(_direction.y):
		_regard = "cote"
	else:
		_regard = "bas" if _direction.y > 0 else "haut"
	var nom := _corps.animation.get_slice("_", 0)
	var complet := "%s_%s" % [nom, _regard]
	for sprite in [_corps, _yeux]:
		sprite.flip_h = _regard == "cote" and _direction.x < 0
		if sprite.animation != complet:
			sprite.play(complet)
		sprite.speed_scale = VITESSE_ANIM_FUITE if etat == Etat.FUITE else 1.0
	_yeux.modulate = modulation_yeux()


## Les yeux ne doivent pas être assombris par la nuit : on annule la teinte du CanvasModulate.
## (Utilisée aussi par l'oiseau.)
func modulation_yeux() -> Color:
	var teinte := Color.WHITE
	for lumiere in get_tree().get_nodes_in_group("lumiere_monde"):
		teinte = (lumiere as CanvasModulate).color
	return Color(1.0 / maxf(teinte.r, 0.05), 1.0 / maxf(teinte.g, 0.05), 1.0 / maxf(teinte.b, 0.05))


## Pour l'oiseau : de quel côté elle regarde.
func regard() -> String:
	return _regard


func vers_la_gauche() -> bool:
	return _corps.flip_h


func _jouer(nom: String) -> void:
	var complet := "%s_%s" % [nom, _regard]
	for sprite in [_corps, _yeux]:
		if sprite.animation != complet:
			sprite.play(complet)


## Ombre au sol (les sprites, enfants, sont dessinés par-dessus).
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 12, 3), Color(ENCRE, 0.3))


## Les planches : assets/sprites/mitis/<modele % [animation, direction]>.png, cases de 32 × 24.
func _creer_sprite(modele: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	images.remove_animation("default")
	for nom in ANIMATIONS:
		for direction in ["cote", "bas", "haut"]:
			var complet := "%s_%s" % [nom, direction]
			var planche: Texture2D = load("res://assets/sprites/mitis/" + (modele % [nom, direction]) + ".png")
			images.add_animation(complet)
			images.set_animation_speed(complet, 1.0 / ANIMATIONS[nom])
			images.set_animation_loop(complet, nom != "touchee")
			for i in planche.get_width() / 32:
				var case := AtlasTexture.new()
				case.atlas = planche
				case.region = Rect2(i * 32, 0, 32, 24)
				images.add_frame(complet, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -10)  # les pattes (rangée 22 de l'image) sur l'origine
	sprite.play("tapie_cote")
	return sprite
