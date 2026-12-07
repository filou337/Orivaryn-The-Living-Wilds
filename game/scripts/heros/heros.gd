class_name Heros
extends CharacterBody2D
## Le héros : déplacement libre en 8 directions, marche et course, animations, cheveux jour/nuit,
## récolte à la main (icône au-dessus de l'objet le plus proche, touche Action, message « +1 pierre »),
## boire au bord de l'eau, affaiblissement quand la faim ou la soif sont basses.
## Fiches : docs/fiches/deplacement_heros.md, docs/fiches/recolte.md, docs/fiches/jauges_survie.md
##
## L'origine du héros (sa position) est à ses PIEDS : c'est ce qui permet de passer
## devant ou derrière les arbres (tri par Y).

## Bruit que fait le héros : les animaux l'entendent de plus ou moins loin.
enum Bruit { IMMOBILE, MARCHE, COURSE }

## Animations : nom → durée d'une image en secondes. Les images viennent de
## assets/sprites/heros/<jour|nuit>/heros_<nom>.png (bandes de cases 16 × 18 ; fiche docs/fiches/jambes_heros.md).
const ANIMATIONS := {
	"repos_bas": 0.5, "repos_haut": 0.5, "repos_cote": 0.5,
	"marche_bas": 0.14, "marche_haut": 0.14, "marche_cote": 0.1,
	"ramasse_bas": 0.5, "ramasse_haut": 0.5, "ramasse_cote": 0.5,
	"course_bas": 0.08, "course_haut": 0.08, "course_cote": 0.08,   # fiche docs/fiches/course_heros.md
}
const PORTEE_RECOLTE := 18.0   # distance (pixels) jusqu'à laquelle on peut ramasser
const DUREE_RAMASSE := 0.3     # le temps de se baisser
const DUREE_MESSAGE := 1.2
const PAPIER := Color("F9F6EF")
const ABRICOT := Color("F0BE86")
const SABLE := Color("E3CD8B")
const DUREE_POUSSIERE := 0.4      # durée de vie d'une bouffée de poussière (course)
const EAU_CLAIRE := Color("3F6663")
const ECUME := Color("8FB0A4")

var bruit := Bruit.IMMOBILE
var regard := "bas"  # "bas", "haut" ou "cote" : la direction affichée
## La zone où se trouve le héros (pour savoir sur quel sol il marche). Donnée par la zone.
var zone: Zone
## Vrai quand le héros marche dans le gué.
var dans_gue := false

var _sprite_jour: AnimatedSprite2D
var _sprite_nuit: AnimatedSprite2D
var _camera: Camera2D
var _eau: Node2D                       # dessine l'eau sur ses pieds et les éclaboussures, dans le gué
var _poussiere: Node2D                 # dessine les bouffées de poussière de la course, derrière le héros
var _bouffees: Array[Dictionary] = []  # { "pos": position dans le monde, "age": secondes, "sens": ±1 }
var _derniere_image := -1              # pour savoir quand la course passe à une nouvelle image
var _gouttes: Array[Dictionary] = []   # éclaboussures : { pos, vitesse, age }
var _prochaine_eclaboussure := 0.0
var _cible: Node2D                     # ce qu'on ramasserait / utiliserait en appuyant sur Action
var _point_eau := Vector2.INF          # point d'eau où l'on boirait (Vector2.INF : pas d'eau à portée)
var _ramasse := 0.0                    # temps restant accroupi
var _indications: Node2D               # icône « main » et messages, dessinés par-dessus le monde
var _messages: Array[Dictionary] = []  # { texte, pos, age, couleur }
var _icone_main: Texture2D


func _ready() -> void:
	add_to_group("heros")
	# Collision : un petit rectangle aux pieds seulement.
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(10, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -2.5)
	add_child(forme)
	# Deux sprites superposés : cheveux encre (jour) et brun kraft (nuit).
	# Le sprite de nuit devient opaque peu à peu au crépuscule : les cheveux changent en fondu.
	_sprite_jour = _creer_sprite("jour")
	_sprite_nuit = _creer_sprite("nuit")
	add_child(_sprite_jour)
	add_child(_sprite_nuit)
	# Ajouté après les sprites : il est donc dessiné par-dessus (l'eau cache le bas des jambes).
	_poussiere = Node2D.new()
	_poussiere.show_behind_parent = true   # derrière le sprite du héros, mais devant le sol
	_poussiere.draw.connect(_dessiner_poussiere)
	add_child(_poussiere)
	_eau = Node2D.new()
	_eau.draw.connect(_dessiner_eau)
	add_child(_eau)
	# Indications : top_level = position indépendante du héros ; z_index élevé = toujours par-dessus.
	_indications = Node2D.new()
	_indications.top_level = true
	_indications.z_index = 100
	_indications.draw.connect(_dessiner_indications)
	add_child(_indications)
	_icone_main = load("res://assets/interface/main.png")
	EtatJoueur.message.connect(_afficher_message)
	# Caméra lissée, qui regarde un peu devant le héros.
	_camera = Camera2D.new()
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 6.0
	add_child(_camera)


## Empêche la caméra de montrer ce qui est hors de la carte.
func limiter_camera(taille: Vector2) -> void:
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(taille.x)
	_camera.limit_bottom = int(taille.y)


func _physics_process(delta: float) -> void:
	if not EtatJoueur.en_vie:
		velocity = Vector2.ZERO
		EtatJoueur.en_course = false
		return
	if _ramasse > 0.0:
		# Accroupi : on ne bouge pas le temps de ramasser.
		_ramasse -= delta
		velocity = Vector2.ZERO
		bruit = Bruit.IMMOBILE
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play("ramasse_" + regard)
		return
	var entree := Commandes.direction()
	dans_gue = zone != null and zone.lettre(position) == "g"
	# Dans le gué : on ne peut pas courir, et on marche moins vite.
	# Affaibli (faim ou soif basses) : on marche moins vite et on ne peut plus courir.
	var affaibli := EtatJoueur.est_affaibli()
	var court := Input.is_action_pressed("courir") and entree != Vector2.ZERO and not dans_gue and not affaibli
	var marche := Reglages.val("heros", "vitesse_marche")
	if dans_gue:
		marche *= Reglages.val("heros", "facteur_gue")
	if affaibli:
		marche *= Reglages.val("survie", "facteur_marche_affaibli")
	var course := Reglages.val("heros", "vitesse_course")

	# Élan : la vitesse rejoint la vitesse voulue en douceur.
	var cible := entree * (course if court else marche)
	var taux := course / Reglages.val("heros", "temps_acceleration")
	if cible == Vector2.ZERO:
		taux = course / Reglages.val("heros", "temps_arret")
	velocity = velocity.move_toward(cible, taux * delta)
	move_and_slide()

	var bouge := velocity.length() > 4.0
	EtatJoueur.en_course = court and bouge
	if bouge:
		bruit = Bruit.COURSE if court else Bruit.MARCHE
	else:
		bruit = Bruit.IMMOBILE
	_animer(entree, bouge, court)

	EtatJoueur.pres_du_feu = _pres_d_un_feu()
	_cible = _chercher_cible()
	_point_eau = _chercher_eau() if _cible == null else Vector2.INF
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	var sac_prend_l_action: bool = inventaire != null and inventaire.veut_action()   # manger depuis le sac
	if Input.is_action_just_pressed("action") and not sac_prend_l_action:
		if _cible is Recoltable:
			_ramasser(_cible)
		elif _cible:
			_ramasse = DUREE_RAMASSE   # on se baisse (allumer le feu, reprendre le baluchon…)
			_cible.call("interagir")
		elif _point_eau != Vector2.INF:
			_ramasse = DUREE_RAMASSE   # on se baisse pour boire
			EtatJoueur.boire()

	# La caméra s'avance dans la direction du mouvement.
	var avance := Reglages.val("heros", "avance_camera")
	_camera.offset = _camera.offset.lerp(velocity.normalized() * avance, 2.0 * delta)


func _process(delta: float) -> void:
	_sprite_nuit.modulate.a = Temps.facteur_nuit
	_animer_eclaboussures(delta)
	_animer_poussiere(delta)
	for message in _messages:
		message.age += delta
	_messages = _messages.filter(func(m): return m.age < DUREE_MESSAGE)
	_indications.queue_redraw()


## Le plus proche, à portée, de ce avec quoi on peut agir : objets à récolter (groupe « recoltables »)
## et autres (groupe « interactifs » : feux, baluchon). Ce qui est devant le héros passe en premier.
func _chercher_cible() -> Node2D:
	var devant := {"bas": Vector2.DOWN, "haut": Vector2.UP, "cote": Vector2.LEFT if _sprite_jour.flip_h else Vector2.RIGHT}[regard] as Vector2
	var meilleur: Node2D = null
	var meilleur_score := INF
	var candidats := get_tree().get_nodes_in_group("recoltables") + get_tree().get_nodes_in_group("interactifs")
	for noeud in candidats:
		var objet := noeud as Node2D
		if not objet.get("disponible"):
			continue
		var ecart := objet.global_position - global_position
		if ecart.length() > PORTEE_RECOLTE:
			continue
		var score := ecart.length() - 6.0 * ecart.normalized().dot(devant)
		if score < meilleur_score:
			meilleur_score = score
			meilleur = objet
	return meilleur


## Un point d'eau à portée : devant le héros d'abord, puis sur les côtés ; dans le gué, à ses pieds.
func _chercher_eau() -> Vector2:
	if zone == null:
		return Vector2.INF
	if dans_gue:
		return global_position
	var devant := {"bas": Vector2.DOWN, "haut": Vector2.UP, "cote": Vector2.LEFT if _sprite_jour.flip_h else Vector2.RIGHT}[regard] as Vector2
	for direction in [devant, Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
		var point: Vector2 = global_position + direction * 10.0
		if zone.lettre(point) in ["~", "n", "o", "g"]:
			return point
	return Vector2.INF


func _pres_d_un_feu() -> bool:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(global_position):
			return true
	return false


func _ramasser(objet: Recoltable) -> void:
	var gain := objet.gain()
	if objet.recolter():
		_ramasse = DUREE_RAMASSE
		var fiche := Reglages.objet(gain.donne)
		var nom: String = fiche.get("nom", gain.donne) if int(gain.quantite) == 1 else fiche.get("pluriel", gain.donne)
		_afficher_message("+%d %s" % [int(gain.quantite), nom], PAPIER)
	else:
		_afficher_message("Sac plein", ABRICOT)


func _afficher_message(texte: String, couleur: Color) -> void:
	_messages.append({"texte": texte, "pos": global_position + Vector2(0, -20), "age": 0.0, "couleur": couleur})


## Icône « main » qui flotte au-dessus de l'objet à ramasser ; messages qui montent et s'effacent.
func _dessiner_indications() -> void:
	var flotte: float = round(sin(Time.get_ticks_msec() / 250.0))   # petit mouvement de haut en bas
	if _cible and _ramasse <= 0.0:
		var pos := _cible.global_position - Vector2(4, float(_cible.get("hauteur")) + 9 + flotte)
		_indications.draw_texture(_icone_main, pos.round())
	elif _point_eau != Vector2.INF and _ramasse <= 0.0:
		# Au-dessus de la tête dans le gué ; sinon, poussée un peu plus loin vers l'eau pour ne pas cacher le héros.
		var pos := global_position - Vector2(4, 30 + flotte)
		if _point_eau != global_position:
			pos = _point_eau + (_point_eau - global_position).normalized() * 6.0 - Vector2(4, 12 + flotte)
		_indications.draw_texture(_icone_main, pos.round())
	for message in _messages:
		var avance: float = message.age / DUREE_MESSAGE
		var opacite := clampf((DUREE_MESSAGE - message.age) / 0.4, 0.0, 1.0)
		var largeur := Texte.largeur(message.texte)
		var pos: Vector2 = message.pos + Vector2(-largeur / 2.0, -12.0 * avance)
		Texte.dessiner(_indications, message.texte, pos, Color(message.couleur, opacite))


## Dans le gué, à chaque pas, quelques gouttes sautent et retombent.
func _animer_eclaboussures(delta: float) -> void:
	_prochaine_eclaboussure -= delta
	if dans_gue and velocity.length() > 4.0 and _prochaine_eclaboussure <= 0.0:
		_prochaine_eclaboussure = 0.25
		for i in 3:
			_gouttes.append({"pos": Vector2(randf_range(-4, 4), -2), "age": 0.0,
				"vitesse": Vector2(randf_range(-14, 14), randf_range(-28, -16))})
	for goutte in _gouttes:
		goutte.age += delta
		goutte.vitesse.y += 90.0 * delta   # elles retombent
		goutte.pos += goutte.vitesse * delta
	_gouttes = _gouttes.filter(func(g): return g.age < 0.45)
	_eau.queue_redraw()


func _dessiner_eau() -> void:
	if dans_gue:
		# L'eau couvre le bas des jambes, avec une petite ligne d'écume qui ondule.
		_eau.draw_rect(Rect2(-6, -3, 12, 3), EAU_CLAIRE)
		var decalage := int(Time.get_ticks_msec() / 250) % 2
		for x in range(-6, 6):
			if (x + decalage) % 2 == 0:
				_eau.draw_rect(Rect2(x, -3, 1, 1), ECUME)
	for goutte in _gouttes:
		_eau.draw_rect(Rect2(goutte.pos.round(), Vector2(1, 1)), ECUME)


func _animer(entree: Vector2, bouge: bool, court: bool) -> void:
	if entree != Vector2.ZERO:
		# En diagonale, le profil l'emporte.
		if absf(entree.x) >= absf(entree.y):
			regard = "cote"
			_sprite_jour.flip_h = entree.x < 0
			_sprite_nuit.flip_h = entree.x < 0
		elif entree.y > 0:
			regard = "bas"
		else:
			regard = "haut"
	var nom := ("repos_" if not bouge else ("course_" if court else "marche_")) + regard
	for sprite in [_sprite_jour, _sprite_nuit]:
		if sprite.animation != nom:
			sprite.play(nom)
	# Course : une bouffée de poussière à chaque appui (images 0 et 3), derrière le pied.
	var image := _sprite_jour.frame
	if nom.begins_with("course_") and image != _derniere_image and image in [0, 3]:
		var arriere := -velocity.normalized() * 3.0
		_bouffees.append({"pos": global_position + arriere, "age": 0.0, "sens": 1.0 if image == 0 else -1.0})
	_derniere_image = image if nom.begins_with("course_") else -1


func _animer_poussiere(delta: float) -> void:
	for bouffee in _bouffees:
		bouffee.age += delta
	_bouffees = _bouffees.filter(func(b): return b.age < DUREE_POUSSIERE)
	_poussiere.queue_redraw()


## Chaque bouffée : 3 grains de sable qui s'écartent, montent un peu et s'effacent.
func _dessiner_poussiere() -> void:
	for bouffee in _bouffees:
		var t: float = bouffee.age / DUREE_POUSSIERE
		var centre: Vector2 = bouffee.pos - global_position + Vector2(0, -1 - 2.0 * t)
		var couleur := Color(SABLE, 0.8 * (1.0 - t))
		for decalage in [Vector2(-1 - 2.0 * t, 0), Vector2(1 + 2.0 * t, 0), Vector2(bouffee.sens * t, -1 - t)]:
			_poussiere.draw_rect(Rect2((centre + decalage).round(), Vector2.ONE), couleur)


func _creer_sprite(variante: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/heros/%s/heros_%s.png" % [variante, nom])
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		for i in planche.get_width() / 16:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 16, 0, 16, planche.get_height())
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -9)  # les pieds (bas de la case de 18 px) sur l'origine
	sprite.play("repos_bas")
	return sprite


## Distance (en pixels) à laquelle les animaux d'une espèce entendent le héros, selon qu'il est
## immobile, qu'il marche ou qu'il court. `espece` = section de reglages.json ("lapin", "oiseaux"…).
func portee_bruit(espece: String) -> float:
	var cle: String = ["alerte_immobile", "alerte_marche", "alerte_course"][bruit]
	return Reglages.val(espece, cle) * 16.0
