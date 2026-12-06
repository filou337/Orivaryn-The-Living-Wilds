class_name Texte
## Écrit du texte avec la police pixel maison (assets/polices/police_3x5.png) : majuscules de 3 × 5 pixels.
## Utilisation, depuis le _draw() d'un nœud : Texte.dessiner(self, "+1 pierre", Vector2(10, 10), couleur)
## Les minuscules sont écrites en majuscules ; un caractère inconnu devient « ? ».
## Pour ajouter un caractère : le dessiner dans art/outils/generer_recolte.py ET l'ajouter ici, au même rang.

const CARACTERES := " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+-.,!?:'ÉÈÊÀÂÇÔÛÎÙ×/<>()"
const LARGEUR := 4   # 3 pixels de lettre + 1 d'espace
const HAUTEUR := 7   # 1 ligne d'accent + 5 de lettre + 1 qui descend
const ENCRE := Color("2A2620")

static var _police: Texture2D


## Largeur en pixels d'un texte.
static func largeur(texte: String) -> int:
	return texte.length() * LARGEUR - 1


## Écrit `texte` avec son coin haut-gauche en `position`. Avec contour : entouré d'encre, pour rester
## lisible sur n'importe quel fond.
static func dessiner(item: CanvasItem, texte: String, position: Vector2, couleur: Color, contour := true) -> void:
	if _police == null:
		_police = load("res://assets/polices/police_3x5.png")
	texte = texte.to_upper()
	var decalages := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)] if contour else []
	for passage in decalages.size() + 1:
		var teinte := couleur if passage == decalages.size() else Color(ENCRE, couleur.a)
		var decalage: Vector2 = Vector2.ZERO if passage == decalages.size() else decalages[passage]
		for i in texte.length():
			var rang := CARACTERES.find(texte[i])
			if rang == -1:
				rang = CARACTERES.find("?")
			var source := Rect2(rang * LARGEUR, 0, 3, HAUTEUR)
			var cible := Rect2(position.round() + decalage + Vector2(i * LARGEUR, 0), Vector2(3, HAUTEUR))
			item.draw_texture_rect_region(_police, cible, source, teinte)
