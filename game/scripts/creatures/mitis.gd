class_name Mitis
extends Node2D
## Mitis, la créature cachée (version simple). Fiches : docs/fiches/mitis.md, mitis_apparence.md, mitis_chiffres.md,
## et pour les deux zones : gueule.md et passage_grotte.md.
## Réglages : sections "mitis" de reglages.json, "degats_mitis" de difficulte.json.
##
## Une seule Mitis pour la Lisière et la Gueule : chaque zone a son nœud Mitis, mais elle n'est « là » que dans une
## zone à la fois. Le jour, sa place est dans la Gueule (elle dort dans sa couche, au fond) ; la nuit, dehors (elle
## rôde autour de l'entrée de la Gueule, qui lui sert de cachette). Au crépuscule elle sort, à l'aube elle rentre :
## si le héros est là, il la voit traverser. La nuit, si elle le poursuit quand il passe l'ouverture, elle le suit.
##
## Machine à états (un seul état à la fois) :
##   CACHEE   tapie à sa place (n'est plus utilisé par le jeu lui-même ; gardé pour les outils de test)
##   DORT     le jour, dans sa couche de la Gueule ; un bruit vif (courir, dasher, frapper, récolter) la réveille
##   AILLEURS elle est dans l'autre zone : invisible ici, sans effet ; elle arrive par l'ouverture le moment venu
##   RODE     elle marche en écoutant : la nuit dehors, autour de l'entrée ; sinon, elle va à sa place
##            (sa couche le jour, l'ouverture pour changer de zone)
##   APPROCHE elle a entendu le héros : elle va en silence là où elle l'a entendu
##   CHERCHE  elle est arrivée, n'entend plus rien : elle attend un peu, puis repart rôder (perd la trace)
##   SIGNAL   le héros est tout près : 0,5 s de signal (pointes dressées, yeux), l'instinct est au maximum
##   BOND     elle bondit en ligne droite vers là où était le héros au début du signal
##   TOUCHEE  frappée pendant le signal : elle crie et recule
##   FUITE    après une attaque : elle s'enfuit très vite et s'efface
##   ABSENTE  partie ; elle réapparaît à sa cachette après un moment
##   RECULE   elle est entrée dans la lumière d'un feu : elle recule 3 à 5 s (une fois par poursuite), puis revient
## Elle contourne les obstacles (chemin calculé par la zone) et traverse l'eau.
## Le héros perché dans un arbre-refuge : elle ne peut pas l'atteindre ; elle tourne autour du pied et gratte
## le tronc, jusqu'à la fin de sa poursuite (fiche docs/fiches/arbre_refuge.md).
## Une poursuite dure au plus poursuite_s (difficulte.json : 30 / 45 / 60 s) ; ensuite elle renonce
## (elle cherche, puis repart rôder) et ignore le héros pendant renonce_s.
## Le groupe "mitis" et les variables `repere` / `en_signal` sont lus par l'instinct (instinct.gd).

enum Etat { CACHEE, RODE, APPROCHE, CHERCHE, SIGNAL, BOND, TOUCHEE, FUITE, ABSENTE, RECULE, DORT, AILLEURS }

const ENCRE := Color("2A2620")
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "mitis"
const CASE := 16.0
## Animations : nom → durée d'une image (s). "fuit" n'a pas d'images à elle : c'est "rode", joué 3 fois plus vite.
const ANIMATIONS := {"tapie": 0.5, "rode": 0.18, "signal": 0.12, "bond": 0.12, "touchee": 0.3, "dort": 0.9}
const VITESSE_ANIM_FUITE := 3.0
const RAYON_RODE := 8.0 * CASE     # elle rôde à moins de 8 cases de sa cachette
const DUREE_FUITE := 1.5
const DUREE_TOUCHEE := 0.3
const PORTEE_TOUCHE := 12.0         # pixels : distance à laquelle le bond touche le héros

var zone: Zone
var etat := Etat.CACHEE
var repere := false       # elle sait où est le héros (elle l'entend en ce moment)
var en_signal := false    # elle va bondir
var cachette := Vector2.ZERO     # dehors : devant l'entrée de la Gueule ; dans la Gueule : sa couche
var test_reste := 0.0     # > 0 : outil de test F8, elle se comporte comme la nuit pendant ce temps

var _minuteur := 0.0
var _cible := Vector2.ZERO        # là où elle va
var _direction := Vector2.RIGHT   # sens du mouvement (pour choisir l'animation)
var _depart_bond := Vector2.ZERO
var _a_touche := false            # le bond en cours a déjà touché (ou été esquivé)
var _retour_frappee := false
var _appel_reste := 0.0           # > 0 : elle a entendu un coup sur un arbre et ira voir dans ce temps-là
var _appel_point := Vector2.ZERO  # où était ce coup
var _chemin := PackedVector2Array()   # les points à suivre jusqu'à _cible (calculés par la zone)
var _chemin_vers := Vector2.INF       # la cible pour laquelle ce chemin a été calculé
var _poursuite_reste := 0.0       # > 0 : une poursuite est en cours ; à 0, elle renonce
var _renonce_reste := 0.0         # > 0 : elle vient de renoncer et ignore le héros
var _repoussee := false           # le feu l'a déjà fait reculer pendant cette poursuite
var _feu_point := Vector2.ZERO    # le feu qui l'a fait reculer
var _feu_portee := 0.0            # la portée de sa lumière à ce moment-là
var _angle_tour := 0.0            # au pied d'un arbre-refuge : où elle en est de son tour
var _gratte := false              # au pied d'un arbre-refuge : elle gratte le tronc (sinon elle tourne)
var _tour_minuteur := 0.0
var _nuit_cabane := false        # cette nuit, la visite à la cabane a déjà été tirée au sort
var _visite_reste := 0.0         # > 0 : elle va gratter aux murs de la cabane (secondes qui restent)
# Indices (fiche docs/fiches/indices_mitis.md)
var _derniere_pos := Vector2.INF  # pour mesurer la distance parcourue (empreintes)
var _distance_trace := 0.0
var _cote_trace := 1.0            # patte gauche / patte droite : les empreintes alternent de côté
var _prochain_frisson := 0.0
# Ses sons (fiche docs/fiches/sons.md) : souffle, cri, fuite, frôlement ; et sa respiration quand elle dort.
var _voix: AudioStreamPlayer2D
var _sommeil: AudioStreamPlayer2D
var _prochain_frolement := 0.0
var _pos_bruits := Vector2.INF   # sa place à l'image d'avant (bouge-t-elle ?)
var _prochain_clin := 3.0
var _clin_reste := 0.0            # > 0 : yeux fermés (clignement)
var _regard := "cote"
var _corps: AnimatedSprite2D
var _yeux: AnimatedSprite2D       # les yeux, à part : ils brillent la nuit (voir _process)
var _oiseau: OiseauMitis          # perché sur son dos (son rôle dépend de la difficulté)
var rayon_frappe := 14.0           # son corps est large : le coup l'atteint un peu plus loin
var _arrivee_reste := 0.0          # > 0 : elle a suivi le héros, elle arrive par l'ouverture dans ce temps-là
var _a_placer := false             # créée la nuit dehors : on la met loin du héros dès qu'il est là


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
	_voix = Sons.lecteur_2d(Reglages.val("sons", "mitis_portee_cases"))
	add_child(_voix)
	_sommeil = Sons.lecteur_2d(Reglages.val("sons", "mitis_sommeil_cases"), "mitis/sommeil")
	add_child(_sommeil)
	_reprendre()


func _r(cle: String) -> float:
	return Reglages.val("mitis", cle)


func _est_nuit() -> bool:
	return Temps.facteur_nuit > 0.5 or test_reste > 0.0


## Sa place est-elle dans cette zone, à cette heure ? Le jour dans la Gueule, la nuit dehors.
func _sa_place_est_ici() -> bool:
	return zone.sous_terre() != _est_nuit()


## L'ouverture de la Gueule (dans cette zone) : c'est par là qu'elle arrive et qu'elle s'en va.
func _entree() -> Vector2:
	return zone.pied_de(zone._case_entree) if zone._case_entree.x >= 0 else cachette


## Est-elle en route vers sa couche (le jour, dans la Gueule) ou vers l'ouverture (pour changer de zone) ?
func _rentre() -> bool:
	return etat == Etat.RODE and (not _sa_place_est_ici() or zone.sous_terre())


## Est-elle vraiment là, dans cette zone ? (Pas partie après une attaque, pas dans l'autre zone.)
## Les bêtes qui la sentent s'en servent.
func presente() -> bool:
	return not etat in [Etat.ABSENTE, Etat.AILLEURS]


## Elle reprend sa place selon l'heure : dans l'autre zone, dans sa couche (endormie), ou dehors à rôder.
func _reprendre() -> void:
	visible = true
	modulate.a = 1.0
	_chemin = PackedVector2Array()
	if not _sa_place_est_ici():
		_aller(Etat.AILLEURS)
	elif zone.sous_terre():
		global_position = cachette
		_aller(Etat.DORT)
	else:
		global_position = cachette
		_a_placer = true   # (la nuit dehors : on la placera loin du héros, au premier instant)
		_aller(Etat.RODE)


## Elle arrive dans cette zone par l'ouverture.
func _apparaitre() -> void:
	global_position = _entree()
	visible = true
	modulate.a = 1.0
	_chemin = PackedVector2Array()


## Le héros passe l'ouverture (appelé par main.gd juste avant le changement de zone) : le suit-elle ?
## La nuit seulement, si elle le poursuit et qu'elle est à moins de suivre_cases de l'ouverture.
func suit_le_heros() -> bool:
	return _est_nuit() and visible and _poursuite_reste > 0.0 \
		and etat in [Etat.APPROCHE, Etat.CHERCHE, Etat.RECULE] \
		and global_position.distance_to(_entree()) < _r("suivre_cases") * CASE


## Dans la nouvelle zone : elle arrive par l'ouverture, 2 à 3 s après le héros, et reprend la poursuite.
func arriver_derriere() -> void:
	_a_placer = false
	_aller(Etat.AILLEURS)
	_arrivee_reste = randf_range(_r("suivre_delai_min_s"), _r("suivre_delai_max_s"))


## Endormie : un bruit vif qu'elle entend la réveille (courir, dasher, frapper, casser, récolter) ; marcher
## doucement permet de passer. Son oiseau dort aussi : seul le bruit compte.
func _reveillee_par(heros: Heros) -> bool:
	return (heros.geste_vif() or heros.ramasse_en_cours()) and _entend(heros)


func _process(delta: float) -> void:
	_minuteur -= delta
	test_reste = maxf(test_reste - delta, 0.0)
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	var vivant := heros != null and EtatJoueur.en_vie
	# Elle repère le héros si elle l'entend, ou si son oiseau le voit (facile, difficile).
	repere = vivant and (_entend(heros) or _oiseau.voit_heros) and not etat in [Etat.DORT, Etat.AILLEURS]
	if _a_placer and heros:
		_a_placer = false
		_placer_loin_de(heros)
	_renonce_reste = maxf(_renonce_reste - delta, 0.0)
	# Un coup sur un arbre entendu le soir : le moment venu, si elle n'est pas déjà occupée, elle va voir.
	if _appel_reste > 0.0:
		_appel_reste -= delta
		if _appel_reste <= 0.0 and visible and etat in [Etat.CACHEE, Etat.RODE, Etat.CHERCHE]:
			_poursuivre(_appel_point)
	# La poursuite a une durée limitée (selon la difficulté) : ensuite, elle renonce.
	if _poursuite_reste > 0.0:
		_poursuite_reste -= delta
		if _poursuite_reste <= 0.0 and etat in [Etat.APPROCHE, Etat.CHERCHE, Etat.RECULE]:
			_renoncer()
	# Elle entre dans la lumière d'un feu : elle recule quelques secondes (une seule fois par poursuite).
	# Sauf quand elle rentre à sa couche ou change de zone : le feu protège le héros, pas la porte (gueule.md).
	if etat in [Etat.RODE, Etat.APPROCHE, Etat.CHERCHE] and not _repoussee and not _rentre():
		var feu := _feu_qui_eclaire(global_position)
		if feu:
			_feu_point = feu.global_position
			_feu_portee = feu.portee()
			_repoussee = true
			_aller(Etat.RECULE)
	_laisser_indices(heros, delta)
	_bruits(heros, delta)
	if _visiter_cabane(heros, delta):
		en_signal = false
		_mettre_a_jour_sprites()
		return
	# Le héros est perché tout près : elle tourne au pied de l'arbre, tant que dure sa poursuite.
	if heros and heros.est_perche() and _poursuite_reste > 0.0 and etat in [Etat.APPROCHE, Etat.CHERCHE] \
			and global_position.distance_to(heros.global_position) < 4 * CASE:
		etat = Etat.APPROCHE
		_tourner_au_pied(heros, delta)
		en_signal = false
		_mettre_a_jour_sprites()
		return
	# Le héros tient une torche allumée : elle reste à distance et tourne autour de lui, tant que dure sa poursuite.
	if heros and heros.torche_allumee() and _poursuite_reste > 0.0 and etat in [Etat.APPROCHE, Etat.CHERCHE] \
			and global_position.distance_to(heros.global_position) < (_r("distance_torche_cases") + 2) * CASE:
		etat = Etat.APPROCHE
		_tourner_autour_torche(heros, delta)
		en_signal = false
		_mettre_a_jour_sprites()
		return
	_corps.position.x = 0.0
	_yeux.position.x = 0.0
	match etat:
		Etat.CACHEE:
			_jouer("tapie")
			if _est_nuit():
				_aller(Etat.RODE)
			elif repere and _peut_attaquer(heros):
				_commencer_signal(heros)
		Etat.DORT:
			_jouer("dort")
			if not _sa_place_est_ici():
				_aller(Etat.RODE)   # le soir : elle se lève et va à l'ouverture
			elif vivant and _reveillee_par(heros):
				_poursuivre(heros.global_position)
		Etat.AILLEURS:
			if _arrivee_reste > 0.0:
				_arrivee_reste -= delta   # elle suit le héros : elle arrive dans un instant
				if _arrivee_reste <= 0.0:
					_apparaitre()
					_renonce_reste = 0.0
					_aller(Etat.RODE)
					if heros:
						_poursuivre(heros.global_position)
			elif _sa_place_est_ici():
				_apparaitre()   # crépuscule (dehors) ou aube (dans la Gueule) : elle arrive par l'ouverture
				_aller(Etat.RODE)
		Etat.RODE:
			if repere and _renonce_reste <= 0.0:
				_poursuivre(heros.global_position)
			elif not _sa_place_est_ici():
				_cible = _entree()   # elle va à l'ouverture, et passe dans l'autre zone
				if _marcher(_r("vitesse_rode"), delta):
					_aller(Etat.AILLEURS)
			elif zone.sous_terre():
				_cible = cachette   # le jour, dans la Gueule : elle retourne dormir dans sa couche
				if _marcher(_r("vitesse_rode"), delta):
					_aller(Etat.DORT)
			elif _marcher(_r("vitesse_rode"), delta) or _minuteur <= 0.0:
				_choisir_promenade()   # la nuit dehors : elle rôde autour de l'entrée
		Etat.APPROCHE:
			if repere:
				_cible = heros.global_position   # elle suit le bruit
				if _peut_attaquer(heros):
					_commencer_signal(heros)
					return
			if _marcher(_r("vitesse_approche"), delta):
				_aller(Etat.CHERCHE)   # arrivée (ou aucun chemin) : elle cherche sur place
		Etat.CHERCHE:
			_jouer("tapie")
			if repere and _renonce_reste <= 0.0:
				_poursuivre(heros.global_position)
			elif _minuteur <= 0.0:
				_poursuite_reste = 0.0   # elle a perdu la trace : la poursuite est finie
				_repoussee = false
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
		Etat.RECULE:
			# Elle sort de la lumière (jusqu'à une case au-delà), puis attend tapie, le regard vers le feu.
			# Le temps écoulé, elle revient : vers le héros si elle l'entend, sinon là où elle l'a entendu en dernier.
			var portee: float = _feu_portee + CASE
			if global_position.distance_to(_feu_point) < portee:
				_direction = (global_position - _feu_point).normalized()
				var suivant := global_position + _direction * _r("vitesse_approche") * delta
				if zone.praticable_mitis(suivant):
					global_position = suivant
				_jouer("rode")
			else:
				_direction = (_feu_point - global_position).normalized()
				_jouer("tapie")
			if _minuteur <= 0.0:
				if repere and heros:
					_cible = heros.global_position
				_aller(Etat.APPROCHE)
		Etat.ABSENTE:
			if _minuteur <= 0.0:
				var loin := heros == null or heros.global_position.distance_to(cachette) > 6 * CASE
				if loin:
					_reprendre()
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


## Une flèche qui tombe (fiche docs/fiches/arc.md) : elle l'entend comme une marche, à cet endroit, et va voir.
func entendre_fleche(point: Vector2) -> void:
	if global_position.distance_to(point) > _r("alerte_marche") * CASE or _appel_reste > 0.0:
		return
	_appel_point = point
	_appel_reste = 0.5


## Elle entend le héros ? Ça dépend de ce qu'il fait (immobile, marche, course / dash, récolte).
func _entend(heros: Heros) -> bool:
	if heros.dans_cabane():
		return false   # fiche docs/fiches/cabane.md
	var cle: String = "alerte_recolte" if heros.ramasse_en_cours() else \
		["alerte_immobile", "alerte_marche", "alerte_course"][heros.bruit]
	return global_position.distance_to(heros.global_position) < _r(cle) * CASE


## Le héros est assez près pour le signal. Près d'un feu, seulement si le feu l'a déjà fait reculer une fois
## (ensuite il ne l'arrête plus : il lui a seulement fait perdre quelques secondes).
func _peut_attaquer(heros: Heros) -> bool:
	return global_position.distance_to(heros.global_position) <= _r("signal_cases") * CASE \
		and not heros.est_perche() and not heros.torche_allumee() and not heros.dans_cabane() \
		and (_repoussee or not _dans_la_lumiere(heros.global_position))


func _dans_la_lumiere(point: Vector2) -> bool:
	return _feu_qui_eclaire(point) != null


func _feu_qui_eclaire(point: Vector2) -> Node2D:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(point):
			return feu
	return null


## Ses bruits de fond : la respiration lente quand elle dort ; un frôlement très faible quand elle bouge dans un
## buisson ou des herbes hautes, le héros à mitis_frolement_cases ou moins (jour et nuit).
func _bruits(heros: Heros, delta: float) -> void:
	var dort := etat == Etat.DORT and visible
	if dort and not _sommeil.playing:
		_sommeil.volume_db = Reglages.val("sons", "mitis_sommeil_db")
		_sommeil.play(randf() * 9.0)
	elif not dort and _sommeil.playing:
		_sommeil.stop()
	var bouge := _pos_bruits != Vector2.INF and global_position.distance_to(_pos_bruits) > 0.01
	_pos_bruits = global_position
	_prochain_frolement -= delta
	# Seulement avant son signal (elle rôde, approche, cherche, recule) ; jamais par-dessus son souffle, son cri
	# ou sa fuite (ils passent par le même lecteur).
	if not bouge or _prochain_frolement > 0.0 or not visible or heros == null or _voix.playing \
			or not etat in [Etat.RODE, Etat.APPROCHE, Etat.CHERCHE, Etat.RECULE]:
		return
	if global_position.distance_to(heros.global_position) > Reglages.val("sons", "mitis_frolement_cases") * CASE:
		return
	for plante in get_tree().get_nodes_in_group("frissonnants"):
		if plante.global_position.distance_to(global_position) < 10.0:
			Sons.jouer_ici(_voix, "mitis_frolement")
			_prochain_frolement = randf_range(Reglages.val("sons", "mitis_frolement_pause_min_s"), Reglages.val("sons", "mitis_frolement_pause_max_s"))
			return


## Les indices de sa présence : empreintes sur les chemins, buissons qui tremblent la nuit, yeux qui clignent.
func _laisser_indices(heros: Heros, delta: float) -> void:
	# Empreintes : une tous les trace_tous_les_cases, sur la terre des chemins seulement.
	var pas := 0.0 if _derniere_pos == Vector2.INF else global_position.distance_to(_derniere_pos)
	_derniere_pos = global_position
	if visible and pas > 0.0 and pas < CASE:   # (un grand saut = elle réapparaît ailleurs : pas une marche)
		_distance_trace += pas
		if _distance_trace >= Reglages.val("indices", "trace_tous_les_cases") * CASE:
			_distance_trace = 0.0
			if zone.lettre(global_position) == ":":
				var cote := Vector2(-_direction.y, _direction.x) * 2.0 * _cote_trace
				_cote_trace = -_cote_trace
				get_tree().call_group("traces", "ajouter", global_position + cote, _direction)
	# Buissons et herbes hautes tout près, la nuit.
	_prochain_frisson -= delta
	if _prochain_frisson <= 0.0 and visible and _est_nuit():
		_prochain_frisson = 0.2
		for plante in get_tree().get_nodes_in_group("frissonnants"):
			if plante.global_position.distance_to(global_position) < Reglages.val("indices", "buissons_cases") * CASE + 8.0:
				plante.frissonner()
	# Yeux qui clignent : tapie ou cherche, le héros à yeux_cases ou moins.
	_clin_reste = maxf(_clin_reste - delta, 0.0)
	var proche := heros != null and global_position.distance_to(heros.global_position) <= Reglages.val("indices", "yeux_cases") * CASE
	if proche and etat in [Etat.CACHEE, Etat.CHERCHE]:
		_prochain_clin -= delta
		if _prochain_clin <= 0.0:
			_clin_reste = 0.2
			_prochain_clin = randf_range(2.0, 5.0)
	_yeux.visible = _clin_reste <= 0.0


## Face à la torche : elle tourne autour du héros à distance_torche_cases, sans signal ni bond, et attend.
func _tourner_autour_torche(heros: Heros, delta: float) -> void:
	_corps.position.x = 0.0
	_yeux.position.x = 0.0
	var rayon := _r("distance_torche_cases") * CASE
	var depuis := global_position - heros.global_position
	var angle := depuis.angle() + 0.6 * delta * 3.0   # elle avance sur le cercle
	var point := heros.global_position + Vector2.from_angle(angle) * rayon
	var pas := (point - global_position).limit_length(_r("vitesse_rode") * 1.5 * delta)
	if pas.length() > 0.01 and zone.praticable_mitis(global_position + pas):
		global_position += pas
		_direction = pas.normalized()
	_jouer("rode")


## Au pied de l'arbre-refuge : 3 s à tourner autour (une ellipse autour du tronc), puis 1 s à gratter le tronc
## (elle s'arrête face à lui et tremble), et ainsi de suite.
func _tourner_au_pied(heros: Heros, delta: float) -> void:
	var tronc := heros.global_position - Vector2(0, 6)   # le héros grimpé a sa position juste devant le tronc
	_tour_minuteur -= delta
	if _tour_minuteur <= 0.0:
		_gratte = not _gratte
		_tour_minuteur = 1.0 if _gratte else 3.0
	if _gratte:
		_direction = (tronc - global_position).normalized()
		_jouer("rode")
		var tremble := roundf(sin(Time.get_ticks_msec() / 25.0))
		_corps.position.x = tremble
		_yeux.position.x = tremble
		return
	_corps.position.x = 0.0
	_yeux.position.x = 0.0
	_angle_tour += 0.9 * delta
	var point := tronc + Vector2(cos(_angle_tour) * 26.0, sin(_angle_tour) * 14.0)
	var pas := (point - global_position).limit_length(_r("vitesse_rode") * 1.5 * delta)
	if pas.length() > 0.01 and zone.praticable_mitis(global_position + pas):
		global_position += pas
		_direction = pas.normalized()
	_jouer("rode")


## Le héros est dans la cabane, la nuit (fiche docs/fiches/cabane.md) : une fois par nuit, une chance qu'elle vienne
## tourner autour et gratter aux murs pendant mitis_visite_s ; jamais si le feu de la cheminée brûle.
## Renvoie true tant qu'elle s'en occupe (le reste de son comportement attend).
func _visiter_cabane(heros: Heros, delta: float) -> bool:
	if not _est_nuit():
		_nuit_cabane = false
		_visite_reste = 0.0
		return false
	var cabane := zone.cabane
	if heros == null or not heros.dans_cabane() or not is_instance_valid(cabane) or cabane.feu_allume:
		_visite_reste = 0.0   # il est sorti (elle est tout près : la suite est son comportement habituel)
		return false
	if not _nuit_cabane:
		_nuit_cabane = true
		if randf() < Reglages.val("cabane", "mitis_chance"):
			_visite_reste = Reglages.val("cabane", "mitis_visite_s")
	if _visite_reste <= 0.0 or not visible or not etat in [Etat.CACHEE, Etat.RODE, Etat.APPROCHE, Etat.CHERCHE]:
		return false
	_visite_reste -= delta
	if _visite_reste <= 0.0:
		_aller(Etat.RODE)   # elle repart rôder ailleurs
		return false
	etat = Etat.APPROCHE
	if global_position.distance_to(cabane.centre()) > 3.5 * CASE:
		_cible = cabane.porte() + Vector2(0, 8)   # elle vient jusque devant la porte
		_marcher(_r("vitesse_approche"), delta)
		_angle_tour = (global_position - cabane.centre()).angle()   # elle commencera son tour de là
		return true
	_gratter_cabane(cabane, delta)
	return true


## Autour de la cabane : 3 s à tourner (une ellipse autour des murs), puis 1 s à gratter le mur (elle tremble ;
## on l'entend, l'écran tremble un peu), et ainsi de suite.
func _gratter_cabane(cabane: Cabane, delta: float) -> void:
	var centre := cabane.centre()
	_tour_minuteur -= delta
	if _tour_minuteur <= 0.0:
		_gratte = not _gratte
		_tour_minuteur = 1.0 if _gratte else 3.0
		if _gratte:
			Sons.jouer("bois_leger")
			Impact.trembler(1.0, 0.3)
	if _gratte:
		_direction = (centre - global_position).normalized()
		_jouer("rode")
		var tremble := roundf(sin(Time.get_ticks_msec() / 25.0))
		_corps.position.x = tremble
		_yeux.position.x = tremble
		return
	_corps.position.x = 0.0
	_yeux.position.x = 0.0
	_angle_tour += 0.6 * delta
	var point := centre + Vector2(cos(_angle_tour) * 38.0, sin(_angle_tour) * 34.0)
	var pas := (point - global_position).limit_length(_r("vitesse_rode") * 1.5 * delta)
	if pas.length() > 0.01 and zone.praticable_mitis(global_position + pas):
		global_position += pas
		_direction = pas.normalized()
	_jouer("rode")


## Commence (ou continue) une poursuite vers `point`. Le temps de poursuite ne repart pas à zéro tant
## qu'elle n'a pas fini (renoncé, perdu la trace, ou attaqué).
func _poursuivre(point: Vector2) -> void:
	if _renonce_reste > 0.0:
		return
	if _poursuite_reste <= 0.0:
		_poursuite_reste = Reglages.difficulte("poursuite_s")
	_cible = point
	_aller(Etat.APPROCHE)


## Le temps de poursuite est écoulé : elle renonce (elle cherche sur place, puis repart rôder) et ignore
## le héros pendant renonce_s, même s'il fait encore du bruit.
func _renoncer() -> void:
	_poursuite_reste = 0.0
	_renonce_reste = _r("renonce_s")
	_repoussee = false
	_aller(Etat.CHERCHE)


## Avance vers _cible en suivant un chemin qui contourne les obstacles (calculé par la zone, recalculé
## quand la cible bouge de plus d'une case). Renvoie vrai une fois arrivée, ou s'il n'y a aucun chemin.
func _marcher(vitesse: float, delta: float) -> bool:
	if global_position.distance_to(_cible) < 2.0:
		return true
	if _chemin.is_empty() or _chemin_vers.distance_to(_cible) > CASE:
		_chemin = zone.chemin_mitis(global_position, _cible)
		_chemin_vers = _cible
		if _chemin.is_empty():
			return true   # aucun chemin
		_chemin.remove_at(0)   # sa propre case
		_chemin.append(_cible)   # le dernier pas : jusqu'au point exact
	var prochain := _chemin[0]
	var reste := prochain - global_position
	if reste.length() > 0.01:
		_direction = reste.normalized()
		global_position += _direction * minf(vitesse * delta, reste.length())
	if global_position.distance_to(prochain) < 0.5:
		_chemin.remove_at(0)
		if _chemin.is_empty():
			return true
	_jouer("rode")
	return false


## Créée la nuit dehors (le héros arrive ou relance la partie) : elle est déjà quelque part en train de rôder,
## pas sur lui. On prend un point à moins de 12 cases de l'entrée et à plus de 8 cases du héros (le héros qui sort
## de la Gueule est juste devant l'entrée) ; de là, elle revient rôder autour de l'entrée.
func _placer_loin_de(heros: Heros) -> void:
	for essai in 40:
		var point := cachette + Vector2.from_angle(randf() * TAU) * randf_range(8.5, 12.0) * CASE
		if zone.est_praticable(point) and point.distance_to(heros.global_position) > 8 * CASE:
			global_position = point
			_chemin = PackedVector2Array()
			break
	_choisir_promenade()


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
	if zone.praticable_mitis(suivant):
		global_position = suivant
	if heros and EtatJoueur.en_vie and not _a_touche and not heros.est_perche() and not heros.dans_cabane() \
			and global_position.distance_to(heros.global_position) < PORTEE_TOUCHE:
		_a_touche = true
		if heros.recevoir_coup(Reglages.difficulte("degats_mitis"), _direction, _r("projection_cases") * CASE):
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
		Etat.CHERCHE:
			_minuteur = _r("recherche_s")
		Etat.SIGNAL:
			_minuteur = _r("signal_s")
			Sons.jouer_ici(_voix, "mitis_souffle")
		Etat.BOND:
			_minuteur = _r("bond_s")
			_a_touche = false
			Sons.jouer_ici(_voix, "mitis_cri")
		Etat.TOUCHEE:
			_minuteur = DUREE_TOUCHEE
		Etat.FUITE:
			_minuteur = DUREE_FUITE
			Sons.jouer_ici(_voix, "mitis_fuite")
		Etat.RECULE:
			_minuteur = randf_range(_r("recul_min_s"), _r("recul_max_s"))
		Etat.AILLEURS:
			visible = false
			_poursuite_reste = 0.0
			_repoussee = false
			_oiseau.etat = OiseauMitis.Etat.PERCHE
		Etat.ABSENTE:
			visible = false
			_poursuite_reste = 0.0   # l'attaque a mis fin à la poursuite
			_repoussee = false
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
