class_name Riviere
extends Node2D
## Anime l'eau, par-dessus l'image du sol : petits traits d'écume qui glissent vers le sud (le courant)
## et reflets qui scintillent. Fiche : docs/fiches/eau.md
##
## Les traits ne vivent que sur l'eau profonde (« ~ » avec de l'eau à gauche et à droite) :
## quand un trait sort de l'eau ou finit sa vie, il renaît ailleurs.

const ECUME := Color("8FB0A4")
const REFLET := Color("F9F6EF")
const VITESSE_COURANT := Vector2(14, 22)   # pixels par seconde (min, max)

var zone: Zone

var _cases_eau: Array[Vector2] = []    # coin haut-gauche de chaque case d'eau, en pixels
var _traits: Array[Dictionary] = []    # { pos, longueur, vitesse, age, vie }
var _reflets: Array[Dictionary] = []   # { pos, age, vie }


func _ready() -> void:
	for y in zone.carte.size():
		for x in zone.largeur():
			if zone.carte[y][x] == "~":
				_cases_eau.append(Vector2(x, y) * Zone.CASE)
	if _cases_eau.is_empty():
		set_process(false)
		return
	for i in _cases_eau.size() / 2:
		var nouveau := _nouveau_trait()
		nouveau.age = randf() * nouveau.vie   # au démarrage, pas tous au même moment de leur vie
		_traits.append(nouveau)
	for i in maxi(4, _cases_eau.size() / 8):
		_reflets.append({"pos": _point_au_hasard(), "age": randf() * 2.0, "vie": randf_range(0.4, 1.0)})


func _process(delta: float) -> void:
	for i in _traits.size():
		var t := _traits[i]
		t.age += delta
		t.pos.y += t.vitesse * delta
		if t.age > t.vie or not _sur_eau_profonde(t.pos + Vector2(0, t.longueur)):
			_traits[i] = _nouveau_trait()
	for r in _reflets:
		r.age += delta
		if r.age > r.vie + 1.5:   # un reflet brille, puis s'éteint un moment avant de briller ailleurs
			r.pos = _point_au_hasard()
			r.age = 0.0
	queue_redraw()


func _draw() -> void:
	for t in _traits:
		var opacite := sin(PI * t.age / t.vie) * 0.7   # apparaît et disparaît en douceur
		draw_rect(Rect2(t.pos.round(), Vector2(1, t.longueur)), Color(ECUME, opacite))
	for r in _reflets:
		if r.age < r.vie:
			draw_rect(Rect2(r.pos, Vector2(1, 1)), Color(REFLET, 0.8))


func _nouveau_trait() -> Dictionary:
	return {"pos": _point_au_hasard(), "longueur": randi_range(2, 5),
		"vitesse": randf_range(VITESSE_COURANT.x, VITESSE_COURANT.y), "age": 0.0, "vie": randf_range(1.5, 3.5)}


## Un point au hasard sur l'eau profonde (on essaie quelques fois).
func _point_au_hasard() -> Vector2:
	var point := Vector2.ZERO
	for essai in 10:
		point = (_cases_eau.pick_random() + Vector2(randi_range(0, 15), randi_range(0, 15))).floor()
		if _sur_eau_profonde(point):
			break
	return point


func _sur_eau_profonde(point: Vector2) -> bool:
	return zone.lettre(point) == "~" and zone.lettre(point + Vector2(-7, 0)) == "~" \
		and zone.lettre(point + Vector2(7, 0)) == "~"
