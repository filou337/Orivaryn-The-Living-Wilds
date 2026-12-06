class_name Lapin
extends Node2D
## Lapin craintif : broute, fait de petits bonds ; détale quand le héros approche, disparaît,
## puis revient 20 à 40 s plus tard. Absent la nuit (il rentre au terrier).
## Fiche : docs/fiches/lapin.md — réglages : section "lapin" de reglages.json.

enum Etat { CALME, ALERTE, FUITE, CACHE }

const ENCRE := Color("2A2620")
const TAUPE := Color("6A645A")
const SABLE := Color("E3CD8B")
const PAPIER := Color("F9F6EF")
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


func _ready() -> void:
	_maison = position
	_minuteur = randf_range(1.0, 3.0)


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
			elif _minuteur <= 0.0:
				_petit_bond()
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
				else:
					_minuteur = 3.0  # on réessaie un peu plus tard
	queue_redraw()


func _fuir_loin_de(point: Vector2) -> void:
	if _bond:
		_bond.kill()
	_direction = (position - point).normalized()
	if _direction == Vector2.ZERO:
		_direction = Vector2.RIGHT
	etat = Etat.FUITE
	_minuteur = DUREE_FUITE


func _petit_bond() -> void:
	var cible := position + Vector2.from_angle(randf() * TAU) * 8.0
	if position.distance_to(_maison) > 48.0:  # ne s'éloigne pas trop de chez lui
		cible = position + (_maison - position).normalized() * 8.0
	if not zone.est_praticable(cible):
		return
	_vers_gauche = cible.x < position.x
	_bond = create_tween()
	_bond.tween_property(self, "position", cible, 0.2)
	_bond.parallel().tween_method(func(t: float): _hauteur_saut = sin(t * PI) * 3.0, 0.0, 1.0, 0.2)


## Forme provisoire, de profil (retournée pour aller à gauche).
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 5, 1.5), Color(ENCRE, 0.3))
	draw_set_transform(Vector2(0, -_hauteur_saut), 0.0, Vector2(-1 if _vers_gauche else 1, 1))
	var oreilles := 4 if etat == Etat.ALERTE else 3
	draw_rect(Rect2(-5, -6, 9, 6), ENCRE)               # contour du corps
	draw_rect(Rect2(-4, -5, 7, 4), TAUPE)               # corps
	draw_rect(Rect2(1, -9, 5, 5), ENCRE)                # contour de la tête
	draw_rect(Rect2(2, -8, 3, 3), TAUPE)                # tête
	draw_rect(Rect2(2, -8 - oreilles, 1, oreilles), ENCRE)  # oreilles
	draw_rect(Rect2(4, -8 - oreilles, 1, oreilles), ENCRE)
	draw_rect(Rect2(-3, -2, 5, 1), SABLE)               # ventre
	draw_rect(Rect2(-6, -5, 2, 2), PAPIER)              # queue
	draw_rect(Rect2(4, -7, 1, 1), ENCRE)                # œil
	draw_set_transform(Vector2.ZERO)
