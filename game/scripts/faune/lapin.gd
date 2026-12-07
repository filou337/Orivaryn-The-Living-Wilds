class_name Lapin
extends Node2D
## Lapin craintif : broute, fait de petits bonds ; détale quand le héros approche, disparaît,
## puis revient 20 à 40 s plus tard. Absent la nuit (il rentre au terrier).
## Frappé (fiche docs/fiches/frappe.md) : il meurt, donne 1 viande crue, et un autre revient au terrier plus tard.
## Fiche : docs/fiches/lapin.md — réglages : section "lapin" de reglages.json.
## Images : assets/sprites/faune/lapin/<pelage>/lapin_<animation>.png (de profil, tourné vers la droite).

enum Etat { CALME, ALERTE, FUITE, CACHE }

const ENCRE := Color("2A2620")
const PELAGES := ["taupe", "caramel"]
## Animations : nom → durée d'une image en secondes.
const ANIMATIONS := {"repos": 0.4, "broute": 0.25, "alerte": 1.0, "bond": 0.07}
const VITESSE_ANIM_FUITE := 1.5
const DUREE_ALERTE := 0.25  # le temps de dresser les oreilles
const DUREE_FUITE := 1.4

var zone: Zone
var etat := Etat.CALME

var _maison := Vector2.ZERO  # là où il revient après s'être caché
var _minuteur := 0.0
var _direction := Vector2.RIGHT
var _vers_gauche := false
var _hauteur_saut := 0.0
var _bond: Tween
var _sprite: AnimatedSprite2D


func _ready() -> void:
	_maison = position
	add_to_group("frappables")
	_minuteur = randf_range(1.0, 3.0)
	_sprite = _creer_sprite(PELAGES.pick_random())  # chaque lapin a son pelage, tiré au hasard
	add_child(_sprite)


func _process(delta: float) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	_minuteur -= delta
	match etat:
		Etat.CALME:
			if Temps.est_nuit():
				_fuir_loin_de(heros.position if heros else position + Vector2.LEFT)
			elif heros and position.distance_to(heros.position) < heros.portee_bruit("lapin"):
				etat = Etat.ALERTE
				_minuteur = DUREE_ALERTE
				_jouer("alerte")
			elif _minuteur <= 0.0:
				# Au calme : un petit bond, ou il broute, ou il reste assis à renifler.
				var tirage := randf()
				if tirage < 0.4:
					_petit_bond()
				elif tirage < 0.75:
					_jouer("broute")
				else:
					_jouer("repos")
				_minuteur = randf_range(1.5, 4.0)
		Etat.ALERTE:
			if _minuteur <= 0.0:
				_fuir_loin_de(heros.position if heros else position + Vector2.LEFT)
		Etat.FUITE:
			var pas := _direction * Reglages.val("lapin", "vitesse_fuite") * delta
			if zone.est_praticable(position + _direction * 8.0):
				position += pas
			else:
				_direction = _direction.rotated(PI / 2.0 * (1 if randf() < 0.5 else -1))
			_vers_gauche = _direction.x < 0
			_hauteur_saut = absf(sin(_minuteur * 18.0)) * 2.0
			modulate.a = clampf(_minuteur / 0.4, 0.0, 1.0)  # s'efface à la fin : il est rentré
			if _minuteur <= 0.0:
				etat = Etat.CACHE
				visible = false
				_minuteur = randf_range(Reglages.val("lapin", "retour_min_s"), Reglages.val("lapin", "retour_max_s"))
		Etat.CACHE:
			if _minuteur <= 0.0:
				var heros_loin := heros == null or heros.position.distance_to(_maison) > 8 * 16
				if not Temps.est_nuit() and heros_loin:
					position = _maison
					visible = true
					modulate.a = 1.0
					_hauteur_saut = 0.0
					etat = Etat.CALME
					_minuteur = 2.0
					_jouer("repos")
				else:
					_minuteur = 3.0  # on réessaie un peu plus tard
	_sprite.flip_h = _vers_gauche
	_sprite.position.y = -_hauteur_saut
	_sprite.speed_scale = VITESSE_ANIM_FUITE if etat == Etat.FUITE else 1.0


## Le héros le frappe : il meurt et donne 1 viande crue ; il « revient » (un autre lapin) comme après une fuite.
## Là où il vit (un coin à lapins) : les collets posés près de là peuvent le prendre (fiche docs/fiches/pieges.md).
func maison() -> Vector2:
	return _maison


## Pris dans les mâchoires : il disparaît (le piège garde la prise), un autre reviendra plus tard.
func etre_pris() -> void:
	if _bond:
		_bond.kill()
	etat = Etat.CACHE
	visible = false
	_minuteur = randf_range(Reglages.val("lapin", "retour_min_s"), Reglages.val("lapin", "retour_max_s"))


func recevoir_frappe() -> bool:
	if not visible or etat == Etat.CACHE:
		return false
	if EtatJoueur.ajouter_objet("viande_crue"):
		EtatJoueur.message.emit("+1 viande crue", Color("F9F6EF"))
	else:
		EtatJoueur.message.emit("Sac plein", Color("F0BE86"))
	if _bond:
		_bond.kill()
	etat = Etat.CACHE
	visible = false
	_minuteur = randf_range(Reglages.val("lapin", "retour_min_s"), Reglages.val("lapin", "retour_max_s"))
	return true


func _fuir_loin_de(point: Vector2) -> void:
	if _bond:
		_bond.kill()
	_direction = (position - point).normalized()
	if _direction == Vector2.ZERO:
		_direction = Vector2.RIGHT
	etat = Etat.FUITE
	_minuteur = DUREE_FUITE
	_jouer("bond")


func _petit_bond() -> void:
	var cible := position + Vector2.from_angle(randf() * TAU) * 8.0
	if position.distance_to(_maison) > 48.0:  # ne s'éloigne pas trop de chez lui
		cible = position + (_maison - position).normalized() * 8.0
	if not zone.est_praticable(cible):
		return
	_vers_gauche = cible.x < position.x
	_jouer("bond")
	_bond = create_tween()
	_bond.tween_property(self, "position", cible, 0.2)
	_bond.parallel().tween_method(func(t: float): _hauteur_saut = sin(t * PI) * 3.0, 0.0, 1.0, 0.2)
	_bond.tween_callback(_jouer.bind("repos"))  # retombé : il se rassoit


func _jouer(nom: String) -> void:
	if _sprite.animation != nom:
		_sprite.play(nom)


## Ombre au sol (le sprite, lui, est un enfant : il est dessiné par-dessus).
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 5, 1.5), Color(ENCRE, 0.3))


func _creer_sprite(pelage: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/faune/lapin/%s/lapin_%s.png" % [pelage, nom])
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		images.set_animation_loop(nom, nom != "alerte")
		for i in planche.get_width() / 16:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 16, 0, 16, 16)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -8)  # les pattes (bas de l'image) sur l'origine
	sprite.play("repos")
	return sprite
