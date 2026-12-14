class_name OiseauMitis
extends Node2D
## L'oiseau perché sur le dos de Mitis. Fiches : docs/fiches/mitis_apparence.md, mitis_chiffres.md
## Réglages : section "oiseau_mitis" de reglages.json ; son rôle dépend de la difficulté (difficulte.json) :
##   oiseau_voit  (facile, difficile) : il voit le héros à 5 cases (sauf caché dans les herbes hautes ou dans la
##                lumière d'un feu) ; il crie (il bat des ailes sur place) et Mitis sait où est le héros.
##   oiseau_pique (moyen, difficile) : quand Mitis s'approche du héros, il s'envole et pique sur lui (− 10 vie),
##                au plus une fois toutes les 20 s ; une roulade l'évite ; frappé, il repart sur Mitis.
## C'est un enfant de Mitis : il disparaît et s'efface avec elle. Il fuit la lumière comme elle.

enum Etat { PERCHE, CRIE, PIQUE, RETOUR }

const CASE := 16.0
const VITESSE_VOL := 120.0     # px/s (piqué et retour)
const DUREE_CRI := 0.6
const ANIMATIONS := {"perche": 0.6, "vol": 0.1, "pique": 1.0}

var mitis: Mitis
var etat := Etat.PERCHE
var voit_heros := false        # lu par Mitis (rôle « yeux »)

var _minuteur := 0.0
var _recharge := 0.0           # temps avant de pouvoir piquer à nouveau
var _corps: AnimatedSprite2D
var _yeux: AnimatedSprite2D


func _ready() -> void:
	add_to_group("frappables")
	_corps = _creer_sprite("oiseau_%s")
	_yeux = _creer_sprite("oiseau_yeux_%s")
	add_child(_corps)
	add_child(_yeux)


func _process(delta: float) -> void:
	_minuteur -= delta
	_recharge = maxf(_recharge - delta, 0.0)
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	var vivant := heros != null and EtatJoueur.en_vie and mitis.visible and mitis.etat != Mitis.Etat.DORT   # il dort avec elle
	_yeux.visible = mitis.etat != Mitis.Etat.DORT
	voit_heros = vivant and Reglages.difficulte("oiseau_voit") > 0.0 and _voit(heros)
	match etat:
		Etat.PERCHE:
			_se_percher()
			_jouer("perche")
			if voit_heros and _minuteur <= 0.0:
				etat = Etat.CRIE   # il vient de le voir : il crie
				_minuteur = DUREE_CRI
			elif vivant and _peut_piquer(heros):
				etat = Etat.PIQUE
				_minuteur = 2.0   # s'il n'arrive pas à l'atteindre, il abandonne
		Etat.CRIE:
			_se_percher()
			_jouer("vol")   # il bat des ailes sur place
			if _minuteur <= 0.0:
				etat = Etat.PERCHE
				_minuteur = 4.0   # il ne recrie pas tout de suite
		Etat.PIQUE:
			_jouer("pique")
			z_index = 50   # en vol : au-dessus des arbres
			if not vivant or _minuteur <= 0.0 or _dans_la_lumiere(heros.global_position):
				etat = Etat.RETOUR
				return
			var cible := heros.point_vise()   # sa tête, au sol ou en haut de l'arbre-refuge
			global_position = global_position.move_toward(cible, VITESSE_VOL * 1.4 * delta)
			_corps.flip_h = cible.x < global_position.x
			_yeux.flip_h = _corps.flip_h
			if global_position.distance_to(cible) < 4.0:
				if heros.recevoir_coup(Reglages.val("oiseau_mitis", "pique_degats"), Vector2.ZERO, 0.0):
					Parametres.vibrer(80)
				_recharge = Reglages.val("oiseau_mitis", "pique_recharge_s")
				etat = Etat.RETOUR
		Etat.RETOUR:
			_jouer("vol")
			var perchoir := _perchoir()
			global_position = global_position.move_toward(perchoir, VITESSE_VOL * delta)
			_corps.flip_h = perchoir.x < global_position.x
			_yeux.flip_h = _corps.flip_h
			if global_position.distance_to(perchoir) < 2.0:
				etat = Etat.PERCHE
				z_index = 0
	# Ses yeux brillent la nuit, comme ceux de Mitis.
	_yeux.modulate = mitis.modulation_yeux()


## Frappé pendant son piqué : pas de dégâts, il repart sur le dos de Mitis et ne repique pas tout de suite.
func recevoir_frappe() -> bool:
	if etat != Etat.PIQUE:
		return false
	etat = Etat.RETOUR
	_recharge = Reglages.val("oiseau_mitis", "pique_recharge_s")
	return true


## Il voit le héros : assez près, pas caché dans les herbes hautes, pas dans la lumière d'un feu.
func _voit(heros: Heros) -> bool:
	if heros.est_perche() or heros.dans_cabane():
		return false   # caché dans le feuillage de l'arbre-refuge, ou dans la cabane
	if global_position.distance_to(heros.global_position) > Reglages.val("oiseau_mitis", "vue_cases") * CASE:
		return false
	for herbes in get_tree().get_nodes_in_group("herbes_hautes"):
		if herbes.has_method("contient") and herbes.contient(heros.global_position):
			return false
	return not _dans_la_lumiere(heros.global_position)


## Il pique quand Mitis s'approche du héros, s'il est à portée et que sa recharge est finie.
func _peut_piquer(heros: Heros) -> bool:
	return Reglages.difficulte("oiseau_pique") > 0.0 and _recharge <= 0.0 and not heros.torche_allumee() \
		and mitis.etat == Mitis.Etat.APPROCHE \
		and global_position.distance_to(heros.global_position) < Reglages.val("oiseau_mitis", "pique_cases") * CASE \
		and not _dans_la_lumiere(heros.global_position)


func _dans_la_lumiere(point: Vector2) -> bool:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(point):
			return true
	return false


## Sur le dos de Mitis : plus bas quand elle est tapie ; un peu en arrière de ses épaules de profil.
func _perchoir() -> Vector2:
	var tapie := mitis.etat in [Mitis.Etat.CACHEE, Mitis.Etat.CHERCHE]
	if mitis.etat == Mitis.Etat.DORT:
		return mitis.global_position + Vector2(-1, -8)   # posé sur son dos roulé, endormi
	var x := 0.0
	if mitis.regard() == "cote":
		x = 2.0 if mitis.vers_la_gauche() else -2.0
	return mitis.global_position + Vector2(x, -9.0 if tapie else -18.0)


func _se_percher() -> void:
	global_position = _perchoir()
	z_index = 0
	_corps.flip_h = mitis.vers_la_gauche()
	_yeux.flip_h = _corps.flip_h


func _jouer(nom: String) -> void:
	for sprite in [_corps, _yeux]:
		if sprite.animation != nom:
			sprite.play(nom)


## Planches : assets/sprites/mitis/<modele % animation>.png, cases de 8 × 8.
func _creer_sprite(modele: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	images.remove_animation("default")
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/mitis/" + (modele % nom) + ".png")
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		for i in planche.get_width() / 8:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 8, 0, 8, 8)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.play("perche")
	return sprite
