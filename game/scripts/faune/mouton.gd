class_name Mouton
extends Node2D
## Un mouton du troupeau (fiche docs/fiches/mouton.md). C'est le troupeau (Troupeau) qui décide ; le mouton
## joue l'animation, avance, bêle, et reçoit l'Action du héros (nourrir, tondre) et ses coups.
## Images : assets/sprites/faune/mouton/<modele>_<animation>.png (cases de 24 × 18, tourné vers la droite).
## Il ne bloque pas le passage. L'origine est sous ses pattes.

const ENCRE := Color("2A2620")
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "mouton"
const PAPIER := Color("F9F6EF")
const ANIMATIONS := {"repos": 1.0, "broute": 0.5, "marche": 0.107, "trotte": 0.09, "bele": 0.25, "couche": 1.0}
static var _images := {}   # les SpriteFrames déjà préparées, par nom d'image (« brebis », « belier_tondu »…)

var troupeau: Node2D
var zone: Zone
var modele := "brebis"      # « brebis », « belier » ou « agneau »
var ne_a := 0.0              # quand il est né (Temps.total) : l'agneau grandit
var laine_a := 0.0           # quand sa laine aura repoussé (Temps.total) ; avant : tondu
var but := Vector2.ZERO      # où le troupeau veut qu'il aille
var fuit_reste := 0.0        # > 0 : il trottine loin du héros
var rayon_frappe := 6.0
var vie := 0.0               # fiche docs/fiches/chasse.md (4 : un coup de lance le tue)
var hauteur := 14.0          # l'icône « main » au-dessus de lui
var _sprite: AnimatedSprite2D
var _image := ""
var _vers_gauche := false
var _bele_reste := 0.0
var _depuis_empreinte := 0.0


func _ready() -> void:
	add_to_group("frappables")
	add_to_group("interactifs")
	add_to_group("moutons")
	_sprite = AnimatedSprite2D.new()
	_sprite.offset = Vector2(0, -8)   # les pattes (ligne 17 de la case) sur l'origine
	add_child(_sprite)
	mettre_a_jour_image()


## Pour le héros : peut-on le nourrir ou le tondre maintenant ? (l'icône main)
var disponible: bool:
	get:
		return troupeau != null and visible and troupeau.peut_interagir(self)


func interagir() -> void:
	troupeau.interagir(self)


func recevoir_frappe() -> bool:
	if not visible:
		return false
	troupeau.mouton_frappe(self)
	return true


## L'image du mouton mort (le même modèle, tondu ou non).
func image_morte() -> String:
	return "res://assets/sprites/faune/mouton/%s_mort.png" % _image


func vers_gauche() -> bool:
	return _vers_gauche


func a_de_la_laine() -> bool:
	return modele != "agneau" and Temps.total >= laine_a


## L'image change quand il est tondu, quand sa laine repousse, quand l'agneau grandit.
func mettre_a_jour_image() -> void:
	var nom := modele
	if modele != "agneau" and not a_de_la_laine():
		nom += "_tondue" if modele == "brebis" else "_tondu"
	if nom == _image:
		return
	_image = nom
	var animation := _sprite.animation if _sprite.sprite_frames else &"repos"
	_sprite.sprite_frames = _preparer(nom)
	_sprite.play(animation)


func jouer(nom: String) -> void:
	if _bele_reste > 0.0 and nom != "bele":
		return   # il finit de bêler
	if _sprite.animation != nom:
		_sprite.play(nom)


## Il bêle (1 s) : la bouche s'ouvre, et deux petits traits au-dessus de sa tête.
func beler() -> void:
	_bele_reste = 1.0
	_sprite.play("bele")
	queue_redraw()


func tourner_vers(x: float) -> void:
	if absf(x - global_position.x) > 1.0:
		_vers_gauche = x < global_position.x


## Va vers ce point ; true quand il y est. S'il est bloqué (eau, arbre, muret), il essaie de côté.
func aller_vers(point: Vector2, vitesse: float, delta: float, animation := "marche") -> bool:
	var ecart := point - global_position
	if ecart.length() < 2.0:
		return true
	var direction := ecart.normalized()
	var pas := minf(vitesse * delta, ecart.length())
	for essai in [direction, direction.rotated(0.8), direction.rotated(-0.8), direction.rotated(1.6), direction.rotated(-1.6)]:
		if zone.est_praticable(global_position + essai * (pas + 4.0)):
			global_position += essai * pas
			break
	_vers_gauche = direction.x < 0
	jouer(animation)
	return false


func _process(delta: float) -> void:
	_sprite.flip_h = _vers_gauche
	if _bele_reste > 0.0:
		_bele_reste -= delta
		queue_redraw()
		if _bele_reste <= 0.0:
			_sprite.play("repos")


func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2.ZERO, 6, 1.5), Color(ENCRE, 0.25))
	if _bele_reste <= 0.0:
		return
	# Deux petits traits papier près de la bouche (la nuit, ils restent clairs).
	var teinte := Color.WHITE
	for lumiere in get_tree().get_nodes_in_group("lumiere_monde"):
		teinte = (lumiere as CanvasModulate).color
	var clair := Color(PAPIER.r / maxf(teinte.r, 0.05), PAPIER.g / maxf(teinte.g, 0.05), PAPIER.b / maxf(teinte.b, 0.05))
	var cote := -1.0 if _vers_gauche else 1.0
	var monte := (1.0 - _bele_reste) * 3.0
	for i in 2:
		var depart := Vector2(cote * (10 + i * 2), -13 - i * 2 - monte)
		draw_line(depart, depart + Vector2(cote * 2, -1), clair, 1.0)


static func _preparer(nom: String) -> SpriteFrames:
	if _images.has(nom):
		return _images[nom]
	var images := SpriteFrames.new()
	for anim in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/faune/mouton/%s_%s.png" % [nom, anim])
		images.add_animation(anim)
		images.set_animation_speed(anim, 1.0 / ANIMATIONS[anim])
		images.set_animation_loop(anim, anim != "couche" and anim != "repos")
		for i in planche.get_width() / 24:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 24, 0, 24, 18)
			images.add_frame(anim, case)
	_images[nom] = images
	return images
