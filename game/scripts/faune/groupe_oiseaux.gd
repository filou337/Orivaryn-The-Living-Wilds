class_name GroupeOiseaux
extends Node2D
## Un petit groupe d'oiseaux (2 à 4) qui se pose, picore, et s'envole quand le héros approche.
## Un nouveau groupe se pose ailleurs 30 à 60 s plus tard. Absents la nuit.
## Indice de Mitis (fiche docs/fiches/indices_mitis.md) : ils s'envolent si elle est à moins de 6 cases,
## et ne se posent pas près d'elle.
## Fiche : docs/fiches/oiseau.md — réglages : section "oiseaux" de reglages.json.
## Images : assets/sprites/faune/oiseau/<male|femelle>/oiseau_<animation>.png (cases de 10 × 10, de profil).
## Les oiseaux sont dessinés directement par le groupe (dans _draw), sans nœud par oiseau : ils sont tout petits.

enum Etat { ABSENTS, POSES, ENVOL }

const ENCRE := Color("2A2620")
const DUREE_ENVOL := 1.6
const CASE := 10
const DUREE_IMAGE_VOL := 0.08     # battement d'ailes
const DUREE_SAUT := 0.18
## Les planches de chaque plumage : { "male": { "repos": Texture2D, ... }, "femelle": {...} }
var _planches := {}

var zone: Zone
var etat := Etat.ABSENTS

## Chaque oiseau : { "pos": Vector2 (au sol, relatif au groupe), "haut": hauteur (vol ou saut),
## "vol": vitesse, "picore": temps restant de la tête baissée, "prochain": avant le prochain geste,
## "plumage": "male" ou "femelle", "gauche": tourné vers la gauche ?, "regarde": temps restant tête levée,
## "saut": temps restant du petit saut, "pas": déplacement du saut }
var _oiseaux: Array[Dictionary] = []
var _minuteur := 0.0


func _ready() -> void:
	for plumage in ["male", "femelle"]:
		_planches[plumage] = {}
		for nom in ["repos", "picore", "sautille", "vol"]:
			_planches[plumage][nom] = load("res://assets/sprites/faune/oiseau/%s/oiseau_%s.png" % [plumage, nom])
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
			var mitis := _mitis_pres(position)
			if mitis:
				_s_envoler(mitis.global_position)   # loin d'elle
			elif Temps.est_nuit() or (heros and _entend(heros)):
				_s_envoler(heros.position if heros else position + Vector2.LEFT)
			else:
				for oiseau in _oiseaux:
					_animer_au_sol(oiseau, delta)
		Etat.ENVOL:
			for oiseau in _oiseaux:
				oiseau.pos += oiseau.vol * delta
				oiseau.haut += 45.0 * delta
				oiseau.gauche = oiseau.vol.x < 0
			modulate.a = clampf(_minuteur / 0.5, 0.0, 1.0)
			if _minuteur <= 0.0:
				etat = Etat.ABSENTS
				visible = false
				_minuteur = randf_range(Reglages.val("oiseaux", "retour_min_s"), Reglages.val("oiseaux", "retour_max_s"))
	queue_redraw()


func _entend(heros: Heros) -> bool:
	if heros == null:   # menu principal : pas de héros
		return false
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
		if _mitis_pres(point):
			continue   # pas près de Mitis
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
			"vol": Vector2.ZERO, "picore": 0.0, "prochain": randf_range(0.2, 1.5),
			"plumage": ["male", "femelle"].pick_random(), "gauche": randf() < 0.5,
			"regarde": 0.0, "saut": 0.0, "pas": Vector2.ZERO})
	etat = Etat.POSES
	visible = true
	modulate.a = 1.0
	add_to_group("oiseaux_poses")
	return true


## Mitis (visible) à moins de oiseaux_cases de ce point ? (null sinon)
func _mitis_pres(point: Vector2) -> Node2D:
	for mitis in get_tree().get_nodes_in_group("mitis"):
		if mitis.visible and mitis.global_position.distance_to(point) < Reglages.val("indices", "oiseaux_cases") * 16:
			return mitis
	return null


## Tous s'envolent, en s'éloignant de `danger` (le héros ou Mitis).
func _s_envoler(danger: Vector2) -> void:
	for oiseau in _oiseaux:
		var fuite: Vector2 = (position + oiseau.pos - danger).normalized()
		if fuite == Vector2.ZERO:
			fuite = Vector2.from_angle(randf() * TAU)
		oiseau.vol = fuite * 90.0 + Vector2(randf_range(-20, 20), randf_range(-20, 0))
	etat = Etat.ENVOL
	_minuteur = DUREE_ENVOL
	remove_from_group("oiseaux_poses")


## Au sol : de temps en temps un geste au hasard — picorer (souvent), lever la tête, sautiller, se retourner.
func _animer_au_sol(oiseau: Dictionary, delta: float) -> void:
	oiseau.picore -= delta
	oiseau.regarde -= delta
	oiseau.prochain -= delta
	if oiseau.saut > 0.0:
		oiseau.saut -= delta
		oiseau.pos += oiseau.pas * delta / DUREE_SAUT
		oiseau.haut = sin(PI * clampf(1.0 - oiseau.saut / DUREE_SAUT, 0.0, 1.0)) * 2.5
		if oiseau.saut <= 0.0:
			oiseau.haut = 0.0
	if oiseau.prochain > 0.0:
		return
	oiseau.prochain = randf_range(0.4, 1.8)
	var tirage := randf()
	if tirage < 0.55:
		oiseau.picore = 0.15
	elif tirage < 0.75:
		oiseau.regarde = randf_range(0.4, 1.0)
	elif tirage < 0.92:
		oiseau.pas = Vector2(randf_range(2, 4) * (-1 if oiseau.gauche else 1), randf_range(-1.5, 1.5))
		oiseau.saut = DUREE_SAUT
	else:
		oiseau.gauche = not oiseau.gauche


## Ombre au sol, puis l'oiseau (retourné s'il regarde à gauche).
func _draw() -> void:
	for oiseau in _oiseaux:
		var sol: Vector2 = oiseau.pos
		draw_rect(Rect2(sol + Vector2(-1, 0), Vector2(3, 1)), Color(ENCRE, 0.3))
		var nom := "repos"
		var image := 0
		if etat == Etat.ENVOL:
			nom = "vol"
			image = int(Time.get_ticks_msec() / (DUREE_IMAGE_VOL * 1000.0)) % 2
		elif oiseau.saut > 0.0:
			nom = "sautille"
		elif oiseau.picore > 0.0:
			nom = "picore"
			image = 1
		elif oiseau.regarde > 0.0:
			image = 1
		var planche: Texture2D = _planches[oiseau.plumage][nom]
		var coin := (sol - Vector2(CASE / 2.0, CASE - 1 + oiseau.haut)).round()
		var largeur := -CASE if oiseau.gauche else CASE   # largeur négative : image retournée
		var cadre := Rect2(coin + (Vector2(CASE, 0) if oiseau.gauche else Vector2.ZERO), Vector2(largeur, CASE))
		draw_texture_rect_region(planche, cadre, Rect2(image * CASE, 0, CASE, CASE))
