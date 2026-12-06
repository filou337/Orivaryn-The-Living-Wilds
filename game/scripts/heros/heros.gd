class_name Heros
extends CharacterBody2D
## Le héros : déplacement libre en 8 directions, marche et course, animations, cheveux jour/nuit.
## Fiche : docs/fiches/deplacement_heros.md
##
## L'origine du héros (sa position) est à ses PIEDS : c'est ce qui permet de passer
## devant ou derrière les arbres (tri par Y).

## Bruit que fait le héros : les animaux l'entendent de plus ou moins loin.
enum Bruit { IMMOBILE, MARCHE, COURSE }

## Animations : nom → durée d'une image en secondes. Les images viennent de
## assets/sprites/heros/<jour|nuit>/heros_<nom>.png (bandes de cases 16 × 16).
const ANIMATIONS := {
	"repos_bas": 0.5, "repos_haut": 0.5, "repos_cote": 0.5,
	"marche_bas": 0.14, "marche_haut": 0.14, "marche_cote": 0.1,
}
const VITESSE_ANIM_COURSE := 1.6  # en courant, les animations défilent plus vite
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
var _gouttes: Array[Dictionary] = []   # éclaboussures : { pos, vitesse, age }
var _prochaine_eclaboussure := 0.0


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
	_eau = Node2D.new()
	_eau.draw.connect(_dessiner_eau)
	add_child(_eau)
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
	var entree := Commandes.direction()
	dans_gue = zone != null and zone.lettre(position) == "g"
	# Dans le gué : on ne peut pas courir, et on marche moins vite.
	var court := Input.is_action_pressed("courir") and entree != Vector2.ZERO and not dans_gue
	var marche := Reglages.val("heros", "vitesse_marche")
	if dans_gue:
		marche *= Reglages.val("heros", "facteur_gue")
	var course := Reglages.val("heros", "vitesse_course")

	# Élan : la vitesse rejoint la vitesse voulue en douceur.
	var cible := entree * (course if court else marche)
	var taux := course / Reglages.val("heros", "temps_acceleration")
	if cible == Vector2.ZERO:
		taux = course / Reglages.val("heros", "temps_arret")
	velocity = velocity.move_toward(cible, taux * delta)
	move_and_slide()

	var bouge := velocity.length() > 4.0
	if bouge:
		bruit = Bruit.COURSE if court else Bruit.MARCHE
	else:
		bruit = Bruit.IMMOBILE
	_animer(entree, bouge, court)

	# La caméra s'avance dans la direction du mouvement.
	var avance := Reglages.val("heros", "avance_camera")
	_camera.offset = _camera.offset.lerp(velocity.normalized() * avance, 2.0 * delta)


func _process(delta: float) -> void:
	_sprite_nuit.modulate.a = Temps.facteur_nuit
	_animer_eclaboussures(delta)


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
	var nom := ("marche_" if bouge else "repos_") + regard
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.speed_scale = VITESSE_ANIM_COURSE if court else 1.0
		if sprite.animation != nom:
			sprite.play(nom)


func _creer_sprite(variante: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/heros/%s/heros_%s.png" % [variante, nom])
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		for i in planche.get_width() / 16:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 16, 0, 16, 16)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -8)  # les pieds (bas de la case) sur l'origine
	sprite.play("repos_bas")
	return sprite


## Distance (en pixels) à laquelle les animaux d'une espèce entendent le héros, selon qu'il est
## immobile, qu'il marche ou qu'il court. `espece` = section de reglages.json ("lapin", "oiseaux"…).
func portee_bruit(espece: String) -> float:
	var cle: String = ["alerte_immobile", "alerte_marche", "alerte_course"][bruit]
	return Reglages.val(espece, cle) * 16.0
