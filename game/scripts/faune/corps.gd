class_name Corps
extends Node2D
## Une bête tuée (fiche docs/fiches/chasse.md) : couchée à plat, immobile. Couteau en main, on tient Action à
## côté pour la dépecer (Depecage, la même barre que la récolte) : le butin va dans le sac (ou en baluchon), et
## il reste un petit tas d'os. Le corps non dépecé, puis les os, disparaissent au bout d'1 jour.
## Réglages : section « chasse » de reglages.json (butin, durées).

const IMAGE_OS := preload("res://assets/sprites/decors/os.png")

var sorte := ""          # « loup », « cerf », « biche », « ours », « mouton » : la durée et le butin
var image := ""          # l'image de la bête morte
var butin := {}          # objet → quantité
var vers_gauche := false
var depece := false      # il ne reste que les os
var fin_a := 0.0         # Temps.total où il disparaît
var _sprite: Sprite2D
var _depecage: Depecage


## Pose un corps dans le monde, à la place de la bête.
static func poser(monde: Node, point: Vector2, quelle_sorte: String, quelle_image: String, quel_butin: Dictionary,
		a_gauche: bool) -> Corps:
	var corps := Corps.new()
	corps.sorte = quelle_sorte
	corps.image = quelle_image
	corps.butin = quel_butin
	corps.vers_gauche = a_gauche
	corps.position = point
	corps.fin_a = Temps.total + Reglages.val("chasse", "corps_jours") * Temps.duree_jour()
	monde.add_child(corps)
	return corps


## Le butin d'une bête (reglages.json), avec un supplément éventuel (la laine d'un mouton pas tondu).
static func butin_de(quelle_sorte: String) -> Dictionary:
	return Reglages.donnees.get("chasse", {}).get("butin", {}).get(quelle_sorte, {}).duplicate()


func _ready() -> void:
	add_to_group("corps")
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_montrer()
	if not depece:
		_depecage = Depecage.new(self)
		add_child(_depecage)


func _montrer() -> void:
	_sprite.texture = IMAGE_OS if depece else load(image)
	_sprite.flip_h = vers_gauche
	_sprite.offset = Vector2(0, -_sprite.texture.get_height() / 2.0 + 1.0)   # posé sur ses pieds (l'origine)


func _process(_delta: float) -> void:
	if Temps.total >= fin_a:
		queue_free()   # les charognards (le corps), ou le temps (les os)


## Appelé par Depecage au bout de la barre : le butin, puis le tas d'os.
func depecer() -> void:
	EtatJoueur.donner_ou_deposer(butin, global_position + Vector2(0, 6), get_parent())
	depece = true
	fin_a = Temps.total + Reglages.val("chasse", "os_jours") * Temps.duree_jour()
	_montrer()
	_depecage.queue_free()
	_depecage = null


## Pour la sauvegarde (zone.gd).
func etat() -> Dictionary:
	return {"sorte": sorte, "image": image, "butin": butin, "gauche": vers_gauche, "depece": depece,
		"fin_a": fin_a, "x": position.x, "y": position.y}


static func depuis(donnees: Dictionary) -> Corps:
	var corps := Corps.new()
	corps.sorte = donnees.get("sorte", "")
	corps.image = donnees.get("image", "")
	corps.butin = donnees.get("butin", {})
	corps.vers_gauche = donnees.get("gauche", false)
	corps.depece = donnees.get("depece", false)
	corps.fin_a = float(donnees.get("fin_a", 0.0))
	corps.position = Vector2(float(donnees.get("x", 0.0)), float(donnees.get("y", 0.0)))
	return corps
