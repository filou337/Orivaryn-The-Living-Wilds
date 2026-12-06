class_name GroupeOiseaux
extends Node2D
## Un petit groupe d'oiseaux (2 à 4) qui se pose, picore, et s'envole quand le héros approche.
## Un nouveau groupe se pose ailleurs 30 à 60 s plus tard. Absents la nuit.
## Fiche : docs/fiches/oiseau.md — réglages : section "oiseaux" de reglages.json.

enum Etat { ABSENTS, POSES, ENVOL }

const ENCRE := Color("2A2620")
const CARAMEL := Color("C18845")
const DUREE_ENVOL := 1.6

var zone: Zone
var etat := Etat.ABSENTS

## Chaque oiseau : { "pos": Vector2 (au sol, relatif au groupe), "haut": hauteur de vol,
## "vol": vitesse, "picore": temps restant de la tête baissée, "prochain": avant le prochain coup de bec }
var _oiseaux: Array[Dictionary] = []
var _minuteur := 0.0


func _ready() -> void:
	visible = false
	_minuteur = randf_range(0.5, 3.0)


func _process(delta: float) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	_minuteur -= delta
	match etat:
		Etat.ABSENTS:
			if _minuteur <= 0.0:
				if Temps.est_nuit() or not _se_poser(heros):
					_minuteur = 5.0
		Etat.POSES:
			if Temps.est_nuit() or (heros and _entend(heros)):
				_s_envoler(heros)
			else:
				for oiseau in _oiseaux:
					oiseau.picore -= delta
					oiseau.prochain -= delta
					if oiseau.prochain <= 0.0:
						oiseau.picore = 0.15
						oiseau.prochain = randf_range(0.4, 1.8)
		Etat.ENVOL:
			for oiseau in _oiseaux:
				oiseau.pos += oiseau.vol * delta
				oiseau.haut += 45.0 * delta
			modulate.a = clampf(_minuteur / 0.5, 0.0, 1.0)
			if _minuteur <= 0.0:
				etat = Etat.ABSENTS
				visible = false
				_minuteur = randf_range(Reglages.val("oiseaux", "retour_min_s"), Reglages.val("oiseaux", "retour_max_s"))
	queue_redraw()


func _entend(heros: Heros) -> bool:
	for oiseau in _oiseaux:
		if (position + oiseau.pos).distance_to(heros.position) < heros.portee_bruit("oiseaux"):
			return true
	return false


## Choisit un endroit libre, loin du héros et des autres groupes. Renvoie false s'il n'y en a pas.
func _se_poser(heros: Heros) -> bool:
	var choix: Array[Vector2] = []
	for point in zone.points_oiseaux:
		if heros and point.distance_to(heros.position) < 8 * 16:
			continue
		var occupe := false
		for autre in get_tree().get_nodes_in_group("oiseaux_poses"):
			if autre != self and autre.position.distance_to(point) < 32:
				occupe = true
		if not occupe:
			choix.append(point)
	if choix.is_empty():
		return false
	position = choix.pick_random()
	_oiseaux.clear()
	var nombre := randi_range(int(Reglages.val("oiseaux", "taille_groupe_min")), int(Reglages.val("oiseaux", "taille_groupe_max")))
	for i in nombre:
		_oiseaux.append({"pos": Vector2(randf_range(-12, 12), randf_range(-6, 6)), "haut": 0.0,
			"vol": Vector2.ZERO, "picore": 0.0, "prochain": randf_range(0.2, 1.5)})
	etat = Etat.POSES
	visible = true
	modulate.a = 1.0
	add_to_group("oiseaux_poses")
	return true


func _s_envoler(heros: Heros) -> void:
	for oiseau in _oiseaux:
		var fuite := Vector2.from_angle(randf() * TAU)
		if heros:
			fuite = (position + oiseau.pos - heros.position).normalized()
		oiseau.vol = fuite * 90.0 + Vector2(randf_range(-20, 20), randf_range(-20, 0))
	etat = Etat.ENVOL
	_minuteur = DUREE_ENVOL
	remove_from_group("oiseaux_poses")


## Formes provisoires : ombre au sol, corps caramel, tête encre ; ailes qui battent en vol.
func _draw() -> void:
	for oiseau in _oiseaux:
		var sol: Vector2 = oiseau.pos
		draw_rect(Rect2(sol + Vector2(-1, 0), Vector2(3, 1)), Color(ENCRE, 0.3))
		var corps: Vector2 = sol - Vector2(0, 2 + oiseau.haut)
		draw_rect(Rect2(corps + Vector2(-1, -1), Vector2(3, 2)), CARAMEL)
		var tete := corps + (Vector2(2, 0) if oiseau.picore > 0.0 else Vector2(2, -2))
		draw_rect(Rect2(tete, Vector2(1, 1)), ENCRE)
		if etat == Etat.ENVOL and int(oiseau.haut / 3.0) % 2 == 0:
			draw_rect(Rect2(corps + Vector2(-2, -2), Vector2(5, 1)), ENCRE)
