class_name Cerf
extends StaticBody2D
## Un cerf (avec bois) ou une biche (fiche docs/fiches/cerf.md). C'est la harde (Harde) qui décide quand
## brouter, se figer ou fuir ; le cerf joue l'animation, se déplace, laisse ses empreintes sur les chemins.
## Images : assets/sprites/faune/cerf/<cerf|biche>/<modele>_<animation>.png (cases de 32 × 26, tourné vers la droite).
## Il bloque le passage (collision). L'origine est sous ses pattes.

const ENCRE := Color("2A2620")
## Animations : nom → durée d'une image (secondes).
const ANIMATIONS := {"repos": 0.6, "marche": 0.12, "broute": 0.35, "alerte": 1.0, "pied": 0.12, "course": 0.09, "couche": 1.0}

var modele := "cerf"           # « cerf » ou « biche »
var zone: Zone
var harde: Node2D
var vie := 0.0                 # fiche docs/fiches/chasse.md (6)
var rayon_frappe := 8.0
var retenu := false            # pris dans un piège (fiche docs/fiches/pieges.md) : il ne bouge plus
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md).
const matiere := "cerf"
var _sprite: AnimatedSprite2D
var _forme: CollisionShape2D
var _vers_gauche := false
var _distance_trace := 0.0
var _cote_trace := 1.0


func _init(quel_modele := "cerf") -> void:
	modele = quel_modele


func _ready() -> void:
	vie = Reglages.val("chasse", "vie_cerf")
	add_to_group("frappables")
	_sprite = _creer_sprite()
	add_child(_sprite)
	_forme = CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(14, 4) if modele == "cerf" else Vector2(11, 4)
	_forme.shape = rectangle
	_forme.position = Vector2(0, -2)
	add_child(_forme)
	_vers_gauche = randf() < 0.5


## Frappé par le héros : c'est la harde qui décide (fiche docs/fiches/chasse.md).
func recevoir_frappe() -> bool:
	if not visible or harde == null:
		return false
	return harde.cerf_frappe(self)


func etre_pris() -> void:
	jouer("alerte")
	harde.cerf_pris(self)


func etre_libere() -> void:
	harde.cerf_libere(self)


func vers_gauche() -> bool:
	return _vers_gauche


func jouer(nom: String) -> void:
	if _sprite.animation != nom:
		_sprite.play(nom)


func tourner_vers(x: float) -> void:
	if absf(x - position.x) > 1.0:
		_vers_gauche = x < position.x


## Un pas dans cette direction (s'il peut : ni eau, ni arbre, ni rocher). Renvoie false s'il est bloqué.
## Il laisse une empreinte de sabots tous les 2 cases, sur la terre des chemins.
func avancer(direction: Vector2, distance: float) -> bool:
	if retenu:
		return false
	var vers := position + direction * distance
	if not zone.est_praticable(vers + direction * 8.0):
		return false
	position = vers
	if absf(direction.x) > 0.1:
		_vers_gauche = direction.x < 0
	_distance_trace += distance
	if _distance_trace >= Reglages.val("cerf", "empreinte_tous_les_cases") * 16.0:
		_distance_trace = 0.0
		if zone.lettre(position) == ":":
			var cote := Vector2(-direction.y, direction.x) * 2.0 * _cote_trace
			_cote_trace = -_cote_trace
			get_tree().call_group("traces", "ajouter", position + cote, direction, "sabot")
	return true


## Caché (parti, ou revenu) : invisible, il ne bloque plus.
func montrer(oui: bool) -> void:
	visible = oui
	modulate.a = 1.0
	_forme.set_deferred("disabled", not oui)


func _process(_delta: float) -> void:
	_sprite.flip_h = _vers_gauche
	_sprite.offset.x = -2.0 if _vers_gauche else 2.0   # le corps n'est pas au milieu de la case


## Ombre au sol, sous le sprite.
func _draw() -> void:
	var rayon := 8.0 if modele == "cerf" else 6.0
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, rayon, 1.8), Color(ENCRE, 0.3))


func _creer_sprite() -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/faune/cerf/%s/%s_%s.png" % [modele, modele, nom])
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		images.set_animation_loop(nom, not nom in ["alerte", "couche"])
		for i in planche.get_width() / 32:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 32, 0, 32, 26)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(2, -12)   # les sabots (ligne 25 de la case) sur l'origine
	sprite.play("repos")
	return sprite
