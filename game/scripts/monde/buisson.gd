class_name Buisson
extends StaticBody2D
## Buisson à baies : on y cueille 3 baies (Action), il se vide, puis se remplit 1 jour de jeu plus tard.
## Bloque le passage. Fiche : docs/fiches/buisson_baies.md — images : assets/sprites/decors/buisson/
##
## L'origine est au pied du buisson.

## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "buisson"
var _sprite: Sprite2D
var _feuilles: FeuillesVolantes   # les feuilles qui s'envolent quand il tremble
var _secousse := 0.0   # > 0 : frappé, il tremble (secondes restantes)
var rayon_frappe := 6.0


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-10, -18)
	add_child(_sprite)
	_montrer_baies(true)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(12, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -2.5)
	add_child(forme)
	add_child(Recoltable.new("buisson_baies", 16))
	add_to_group("frappables")
	add_to_group("frissonnants")   # tremblent quand Mitis passe à côté la nuit
	_feuilles = FeuillesVolantes.new()
	add_child(_feuilles)


func _process(delta: float) -> void:
	if _secousse > 0.0:
		_secousse = maxf(_secousse - delta, 0.0)
		_sprite.position.x = roundf(sin(_secousse * 60.0)) if _secousse > 0.0 else 0.0


## Frappé : les feuilles bougent (effet visuel seulement).
func recevoir_frappe() -> bool:
	_secousse = 0.35
	_feuilles.lancer(3, 14.0)
	return true


func quand_recolte() -> void:
	_montrer_baies(false)


func quand_repousse() -> void:
	_montrer_baies(true)


func _montrer_baies(avec: bool) -> void:
	_sprite.texture = load("res://assets/sprites/decors/buisson/buisson_%s.png" % ("plein" if avec else "vide"))


## Ombre au sol.
func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), 9, 2.5), Color("2A2620", 0.3))


## Mitis passe à côté, la nuit (fiche docs/fiches/indices_mitis.md) : il tremble et 2 ou 3 feuilles s'envolent.
func frissonner() -> void:
	if not visible or _secousse > 0.1:
		return   # il tremble déjà
	_secousse = 0.35
	_feuilles.lancer(randi_range(2, 3), 14.0)
