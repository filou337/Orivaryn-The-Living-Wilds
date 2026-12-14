class_name Loup
extends Node2D
## Un loup (fiche docs/fiches/loup.md). C'est la meute (Meute) qui décide ; le loup joue l'animation, avance,
## et ses yeux brillent la nuit. Frappé : il le dit à sa meute (2 coups, ou 1 avec un outil, la font fuir).
## Images : assets/sprites/faune/loup/loup_<animation>.png (cases de 32 × 20, tourné vers la droite).
## Il ne bloque pas le passage. L'origine est sous ses pattes.

const ENCRE := Color("2A2620")
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "loup"
const ABRICOT := Color("F0BE86")
const ANIMATIONS := {"marche": 0.093, "course": 0.08, "assis": 1.0, "hurle": 0.6, "gronde": 0.12, "dort": 1.0}
## Où est l'œil dans la case (x, y), pour chaque animation (sorti par art/outils/generer_loup.py).
## La marche (6 images, fiche cycle_marche.md) : une position par image, car la tête balance.
## Endormi, il a les yeux fermés : pas d'éclat.
const YEUX := {"marche": [Vector2(22, 6), Vector2(22, 4), Vector2(22, 5), Vector2(22, 6), Vector2(22, 4), Vector2(22, 5)], "course": Vector2(23, 7), "assis": Vector2(18, 4), "hurle": Vector2(20, 4),
	"gronde": Vector2(22, 11)}

var meute: Node2D
var zone: Zone
var rayon_frappe := 6.0
var vie := 0.0               # fiche docs/fiches/chasse.md (8)
var retenu := false          # pris dans un piège (fiche docs/fiches/pieges.md) : il ne bouge plus
var _sprite: AnimatedSprite2D
var _yeux: Node2D
var _vers_gauche := false


func _ready() -> void:
	vie = Reglages.val("chasse", "vie_loup")
	add_to_group("frappables")
	add_to_group("loups")
	_sprite = _creer_sprite()
	add_child(_sprite)
	_yeux = Node2D.new()
	_yeux.draw.connect(_dessiner_yeux)
	add_child(_yeux)


## Pris dans un piège, puis libéré : c'est la meute qui décide (fiche docs/fiches/pieges.md).
func etre_pris() -> void:
	meute.loup_pris(self)


func etre_libere() -> void:
	meute.loup_libere(self)


func vers_gauche() -> bool:
	return _vers_gauche


func jouer(nom: String) -> void:
	if _sprite.animation != nom:
		_sprite.play(nom)


func tourner_vers(x: float) -> void:
	if absf(x - global_position.x) > 1.0:
		_vers_gauche = x < global_position.x


## Va vers ce point, à cette vitesse ; renvoie true quand il y est. Il contourne mal : s'il est bloqué
## (eau, arbre, rocher), il essaie de côté.
func aller_vers(point: Vector2, vitesse: float, delta: float, animation := "marche") -> bool:
	if retenu:
		jouer("gronde")
		return false
	var ecart := point - global_position
	if ecart.length() < 3.0:
		return true
	var direction := ecart.normalized()
	var pas := minf(vitesse * delta, ecart.length())
	for essai in [direction, direction.rotated(0.8), direction.rotated(-0.8), direction.rotated(1.6), direction.rotated(-1.6)]:
		if zone.est_praticable(global_position + essai * (pas + 6.0)):
			global_position += essai * pas
			break
	_vers_gauche = direction.x < 0
	jouer(animation)
	return false


func _process(_delta: float) -> void:
	_sprite.flip_h = _vers_gauche
	_sprite.offset.x = -2.0 if _vers_gauche else 2.0
	_yeux.queue_redraw()


## La nuit, ses yeux brillent : 2 pixels abricot que l'obscurité n'assombrit pas.
func _dessiner_yeux() -> void:
	if Temps.facteur_nuit < 0.3 or not visible or not YEUX.has(_sprite.animation):
		return
	var oeil: Vector2 = YEUX[_sprite.animation][_sprite.frame] if YEUX[_sprite.animation] is Array else YEUX[_sprite.animation]
	var x := (13.0 - oeil.x) if _vers_gauche else (oeil.x - 14.0)
	var point := Vector2(x, oeil.y - 19.0)
	var teinte := Color.WHITE
	for lumiere in get_tree().get_nodes_in_group("lumiere_monde"):
		teinte = (lumiere as CanvasModulate).color
	var eclat := Color(ABRICOT.r / maxf(teinte.r, 0.05), ABRICOT.g / maxf(teinte.g, 0.05), ABRICOT.b / maxf(teinte.b, 0.05))
	_yeux.draw_rect(Rect2(point, Vector2.ONE), eclat)
	_yeux.draw_rect(Rect2(point + Vector2(1 if _vers_gauche else -1, 0), Vector2.ONE), Color(eclat, 0.6))


## Le héros le frappe : la meute compte les coups.
func recevoir_frappe() -> bool:
	if not visible or meute == null:
		return false
	return meute.loup_frappe(self)


func _draw() -> void:
	if visible:
		draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 7, 1.5), Color(ENCRE, 0.3))


func _creer_sprite() -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/faune/loup/loup_%s.png" % nom)
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		images.set_animation_loop(nom, not nom in ["assis", "dort"])
		for i in planche.get_width() / 32:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 32, 0, 32, 20)
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(2, -9)   # les pattes (ligne 19 de la case) sur l'origine
	sprite.play("assis")
	return sprite
