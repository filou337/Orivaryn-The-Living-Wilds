class_name Muret
extends StaticBody2D
## Un morceau du muret de l'ancien enclos (lettre « m », fiches docs/fiches/mouton.md et docs/fiches/muret.md) :
## pierres sèches moussues. Chaque morceau choisit son dessin selon les murets voisins, pour que l'enclos se lise
## comme un seul mur continu vu d'en haut :
## - un côté qui descend (un muret dessous) : une bande de pierres vue d'en haut ; « coin » s'il part aussi à gauche
##   ou à droite ;
## - sinon on voit la face : « droit » (2 dessins) ou « irregulier » (haut un peu plus bas), « coin_bas » en bas d'un
##   côté, « bout » au bord d'une brèche (il descend en escalier, des pierres tombées à côté).
## L'origine est au pied. Les images (18 × 37) débordent : vers le haut pour que la bande rejoigne le morceau du
## dessus, sur les côtés pour que les voisins se touchent.

const DEMI_BANDE := 5.0   # la bande d'un côté : 10 pixels de large, au milieu de la case

var piece := "droit_1"


## voisins : y a-t-il un muret en haut, en bas, à gauche, à droite. numero : pour varier les morceaux droits.
func _init(haut := false, bas := false, gauche := false, droite := false, numero := 0) -> void:
	if bas:
		piece = "coin_g" if droite and not gauche else "coin_d" if gauche and not droite else "cote"
	elif haut and droite != gauche:
		piece = "coin_bas_g" if droite else "coin_bas_d"
	elif haut and not gauche:
		piece = "fin"
	elif gauche != droite:
		piece = "bout_d" if gauche else "bout_g"   # la brèche (ou la fin du mur) est du côté sans voisin
	else:
		piece = ["droit_1", "droit_2", "droit_1", "droit_2", "irregulier"][numero % 5]


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/decors/muret/muret_%s.png" % piece)
	sprite.centered = false
	sprite.offset = Vector2(-9, -32)   # la ligne 34 de l'image au bas de la case
	add_child(sprite)
	if piece.begins_with("bout"):
		var pierres := Sprite2D.new()   # des pierres tombées au sol, dans la brèche (elles ne bloquent rien)
		pierres.texture = load("res://assets/sprites/decors/muret/pierres_tombees.png")
		pierres.position = Vector2(14 if piece == "bout_d" else -14, -4)
		pierres.flip_h = piece == "bout_g"
		add_child(pierres)
	# La collision suit ce qu'on voit : toute la case, ou seulement la bande d'un côté (comme un tronc d'arbre).
	var gauche := -DEMI_BANDE if piece in ["cote", "fin", "coin_g", "coin_bas_g"] else -8.0
	var droite := DEMI_BANDE if piece in ["cote", "fin", "coin_d", "coin_bas_d"] else 8.0
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(droite - gauche, 16)
	forme.shape = rectangle
	forme.position = Vector2((gauche + droite) / 2.0, -6)
	add_child(forme)
