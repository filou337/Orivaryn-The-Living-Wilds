class_name FeuillesVolantes
extends Node2D
## Quelques feuilles qui s'envolent d'un buisson ou d'une touffe d'herbes qui tremble (Mitis passe à côté la nuit).
## Fiche : docs/fiches/indices_mitis.md. À ajouter comme enfant, après le sprite (dessiné par-dessus).

const DUREE := 0.8
const COULEURS := [Color("7E8F55"), Color("A7B067")]

var _feuilles: Array[Dictionary] = []   # { "pos", "vitesse", "age", "couleur" }


## Lance `nombre` feuilles depuis `hauteur` pixels au-dessus de l'origine.
func lancer(nombre: int, hauteur: float) -> void:
	for i in nombre:
		_feuilles.append({"pos": Vector2(randf_range(-5, 5), -hauteur), "age": 0.0, "couleur": COULEURS.pick_random(),
			"vitesse": Vector2(randf_range(-18, 18), randf_range(-22, -10))})


func _process(delta: float) -> void:
	if _feuilles.is_empty():
		return
	for feuille in _feuilles:
		feuille.age += delta
		feuille.vitesse.y += 40.0 * delta   # elles retombent doucement
		feuille.pos += feuille.vitesse * delta
	_feuilles = _feuilles.filter(func(f): return f.age < DUREE)
	queue_redraw()


func _draw() -> void:
	for feuille in _feuilles:
		var opacite: float = clampf((DUREE - feuille.age) / 0.3, 0.0, 1.0)
		draw_rect(Rect2(feuille.pos.round(), Vector2(2, 1)), Color(feuille.couleur, opacite))
