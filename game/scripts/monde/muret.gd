class_name Muret
extends StaticBody2D
## Un morceau du muret de l'ancien enclos (lettre « m », fiche docs/fiches/mouton.md) : pierres sèches moussues.
## Il bloque toute la case (héros, animaux, Mitis). 3 images (la 3e, à moitié écroulée).
## L'origine est au pied (comme les autres objets de la carte) ; l'image (18 × 18) déborde un peu pour que les
## morceaux voisins se touchent.

var variante := 1
var suite_en_haut := false   # un autre morceau de muret sur la case du dessus : on comble l'écart entre les deux


func _init(quelle_variante := 1, continue_en_haut := false) -> void:
	variante = quelle_variante
	suite_en_haut = continue_en_haut


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/muret/muret_%d.png" % variante)
	sprite.centered = false
	sprite.offset = Vector2(-9, -16)   # le bas de l'image au bas de la case
	add_child(sprite)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(16, 16)
	forme.shape = rectangle
	forme.position = Vector2(0, -6)   # toute la case
	add_child(forme)


## Le muret continue vers le haut : le dessus de pierre (clair, un peu de mousse) rejoint le morceau du dessus,
## sinon on verrait de l'herbe entre les deux. Dessiné sous l'image du muret.
func _draw() -> void:
	if not suite_en_haut:
		return
	# Le haut visible de l'image : 13 lignes de pierre (9 pour la variante écroulée) sur 18, le bas à +2.
	var dessus := -16.0 + 18.0 - (9.0 if variante == 3 else 13.0)
	var hauteur_ecart := dessus + 14.0 + 1.0   # du bas de la case du dessus (-14) jusqu'au haut visible
	draw_rect(Rect2(-9, -14, 18, hauteur_ecart), Color("B3AC9E"))
	draw_rect(Rect2(-9, -14, 1, hauteur_ecart), Color("2A2620"))
	draw_rect(Rect2(8, -14, 1, hauteur_ecart), Color("2A2620"))
	draw_rect(Rect2(-3, -13, 2, 1), Color("4A5E3C"))
	draw_rect(Rect2(3, -12, 1, 1), Color("F9F6EF"))
