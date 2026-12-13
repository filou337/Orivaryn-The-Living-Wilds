class_name EntreeGrotte
extends Node2D
## L'entrée de la Gueule (fiche docs/fiches/passage_grotte.md). C'est la zone qui fait le passage quand le héros
## marche dans l'ouverture ; ce nœud ne fait que la montrer :
## - dehors : l'amas rocheux de 3 × 2 cases, l'ouverture sombre en bas au milieu ;
## - dedans : la lumière qui entre par l'ouverture, en éventail vers l'intérieur, sur 4 à 5 cases :
##   couleur sable et forte le jour, bleu sombre et faible la nuit (fiche docs/fiches/gueule.md).
##   Le sol de l'ouverture (sable clair) est dessiné par SolGrotte.
##
## L'origine est au pied de la case de l'ouverture.

const SABLE := Color("E3CD8B")
const BLEU_NUIT := Color("2E3A55")
const EAU_PEU_PROFONDE := Color("3F6663")
## Portée de la lumière du jour, dedans, en cases (elle s'annule un peu plus loin).
const PORTEE_JOUR_CASES := 6.0
## Demi-ouverture de l'éventail, en degrés.
const DEMI_ANGLE := 42.0

static var _eventail: Texture2D

var _dedans := false
var _lumiere: PointLight2D


func _init(dedans := false) -> void:
	_dedans = dedans


func _ready() -> void:
	if not _dedans:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/sprites/decors/grotte/entree_grotte.png")
		sprite.centered = false
		sprite.offset = Vector2(-24, -38)   # le milieu de l'ouverture sur la case « E », le bas sur le sol
		add_child(sprite)
		return
	_lumiere = PointLight2D.new()
	_lumiere.texture = _texture_eventail()
	_lumiere.texture_scale = PORTEE_JOUR_CASES * Zone.CASE / 64.0
	_lumiere.offset = Vector2(0, -32)   # la pointe de l'éventail (le bas de l'image) sur l'ouverture
	add_child(_lumiere)


func _process(_delta: float) -> void:
	if _lumiere:
		# Le jour dehors : sable, fort ; la nuit dehors : bleu sombre, faible.
		_lumiere.color = SABLE.lerp(BLEU_NUIT.lerp(EAU_PEU_PROFONDE, 0.5), Temps.facteur_nuit)
		_lumiere.energy = lerpf(1.0, 0.45, Temps.facteur_nuit)


## L'image de la lumière en éventail (64 × 64) : la pointe au milieu du bas, elle s'ouvre vers le haut et s'efface
## en s'éloignant et sur les bords. Calculée une seule fois.
static func _texture_eventail() -> Texture2D:
	if _eventail == null:
		var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		var pointe := Vector2(31.5, 63.5)
		for y in 64:
			for x in 64:
				var vers := Vector2(x, y) - pointe
				var angle := absf(rad_to_deg(vers.angle_to(Vector2.UP)))
				var force := clampf(1.0 - vers.length() / 64.0, 0.0, 1.0) * clampf((DEMI_ANGLE - angle) / 15.0, 0.0, 1.0)
				image.set_pixel(x, y, Color(1, 1, 1, force))
		_eventail = ImageTexture.create_from_image(image)
	return _eventail
