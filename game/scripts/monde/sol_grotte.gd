class_name SolGrotte
extends Node2D
## Compose l'image du sol de la Gueule, une seule fois au chargement (fiche docs/fiches/gueule.md, « Apparence ») :
## - sol (« . » et tout ce qui est posé dessus) : terre tassée taupe et grise, graviers, petites flaques ;
##   sablonneux près de l'ouverture ;
## - roche (« # ») : le dessus noir, avec une fine lèvre de pierre sombre au bord des galeries ;
##   au-dessus d'une galerie, on voit la FACE de la paroi sur 2 cases (vue de dessus en 3/4, comme les rochers) ;
## - bassin (« ~ ») : eau sombre, plus claire au bord ;
## - l'ouverture (« E ») : du sable clair, plus lumineux vers le bas (le jour qui entre).
##
## L'image est coupée en MORCEAUX de 10 × 10 cases : chaque morceau ne reçoit que les lumières proches de lui
## (Godot limite le nombre de lumières qui touchent un même dessin ; une seule grande image les recevrait toutes).

const CASE := 16
const MORCEAU := 10   # cases de côté d'un morceau
const ENCRE := Color("2A2620")
const BLEU_NUIT := Color("2E3A55")
const PIERRE_SOMBRE := Color("4A4640")
const TAUPE := Color("6A645A")
const GRIS := Color("8A8378")
const PIERRE_CLAIRE := Color("B3AC9E")
const SABLE := Color("E3CD8B")
const EAU_PROFONDE := Color("1F3340")
const EAU := Color("2C4B52")
const EAU_CLAIRE := Color("3F6663")

var _carte: Array[String]
var _entree := Vector2i(-100, -100)


## Montre le sol de cette zone, morceau par morceau (images gardées par CacheSol : dessinées une seule fois).
func construire(nom_zone: String, carte: Array[String]) -> void:
	var images := CacheSol.images(nom_zone, carte)
	var i := 0
	for my in range(0, carte.size(), MORCEAU):
		for mx in range(0, carte[0].length(), MORCEAU):
			var morceau := Sprite2D.new()
			morceau.texture = ImageTexture.create_from_image(images[i])
			morceau.centered = false
			morceau.position = Vector2(mx * CASE, my * CASE)
			add_child(morceau)
			i += 1


## Dessine les images des morceaux (de gauche à droite, puis de haut en bas). Peut tourner en arrière-plan
## (voir CacheSol) : elle ne touche qu'à un SolGrotte de travail, jamais ajouté à la scène.
static func dessiner(carte: Array[String]) -> Array[Image]:
	var travail := SolGrotte.new()
	var images := travail._composer(carte)
	travail.free()
	return images


func _composer(carte: Array[String]) -> Array[Image]:
	_carte = carte
	var images: Array[Image] = []
	var largeur := carte[0].length()
	for y in carte.size():
		var x := carte[y].find("E")
		if x >= 0:
			_entree = Vector2i(x, y)
	for my in range(0, carte.size(), MORCEAU):
		for mx in range(0, largeur, MORCEAU):
			var l := mini(MORCEAU, largeur - mx)
			var h := mini(MORCEAU, carte.size() - my)
			var image := Image.create(l * CASE, h * CASE, false, Image.FORMAT_RGBA8)
			for y in h:
				for x in l:
					for py in CASE:
						for px in CASE:
							var p := Vector2i((mx + x) * CASE + px, (my + y) * CASE + py)
							image.set_pixel(x * CASE + px, y * CASE + py, _couleur(mx + x, my + y, px, py, p))
			images.append(image)
	return images


func _couleur(x: int, y: int, px: int, py: int, p: Vector2i) -> Color:
	var lettre := _lettre(x, y)
	var bruit := _hasard(p.x, p.y)
	if lettre == "#":
		return _roche(x, y, px, py, p, bruit)
	if lettre == "~":
		var bord := _lettre(x - 1, y) != "~" and px < 3 or _lettre(x + 1, y) != "~" and px > CASE - 4 \
			or _lettre(x, y - 1) != "~" and py < 3 or _lettre(x, y + 1) != "~" and py > CASE - 4
		if bord:
			return EAU_CLAIRE
		return EAU if bruit % 9 == 0 else EAU_PROFONDE
	if lettre == "E":
		# L'ouverture : le sable, de plus en plus clair vers le dehors (en bas).
		return SABLE.lerp(PIERRE_CLAIRE, 0.5 - py / 32.0) if bruit % 5 else PIERRE_CLAIRE
	# Le sol : sablonneux près de l'ouverture, terre tassée ailleurs.
	var pres := Vector2(x - _entree.x, y - _entree.y).length()
	if pres < 3.0 and bruit % 3 != 0:
		return SABLE.lerp(GRIS, clampf(pres / 3.0, 0.2, 1.0))
	# Une ombre étroite le long des parois de gauche et de droite.
	if px == 0 and _lettre(x - 1, y) == "#" or px == CASE - 1 and _lettre(x + 1, y) == "#":
		return PIERRE_SOMBRE
	# Petites flaques : une tache d'eau de quelques pixels, une case sur 23 environ.
	var flaque := _hasard(x, y * 7)
	if flaque % 23 == 0 and Vector2(px - 4 - flaque % 7, (py - 5 - flaque % 5) * 1.6).length() < 3.0:
		return EAU if (px + py) % 4 else EAU_CLAIRE
	if bruit % 41 == 0:
		return PIERRE_CLAIRE   # gravier
	if bruit % 13 == 0:
		return PIERRE_SOMBRE
	return GRIS if (bruit / 7) % 5 == 0 else TAUPE


## Une case de roche. Si une galerie est juste en dessous (ou 2 cases en dessous), on voit la face de la paroi :
## 32 pixels de haut au total (2 cases), 16 si la roche n'a qu'une case d'épaisseur. Sinon : le dessus, noir.
func _roche(x: int, y: int, px: int, py: int, p: Vector2i, bruit: int) -> Color:
	var hauteur_face := -1   # la ligne de la face (0 en haut de la face), ou -1 : pas de face ici
	if _lettre(x, y + 1) != "#":
		hauteur_face = py + 16 if _lettre(x, y - 1) == "#" else py * 2   # 1 case d'épaisseur : face tassée
	elif _lettre(x, y + 2) != "#":
		hauteur_face = py
	if hauteur_face >= 0:
		return _face(hauteur_face, p, bruit)
	# Le dessus de la roche : noir ; une lèvre de pierre sombre au bord d'une galerie (à gauche, à droite, en haut).
	if py == 0 and _lettre(x, y - 1) != "#" or px == 0 and _lettre(x - 1, y) != "#" \
			or px == CASE - 1 and _lettre(x + 1, y) != "#":
		return PIERRE_SOMBRE
	return BLEU_NUIT if bruit % 23 == 0 else ENCRE


## La face d'une paroi, ligne h de 0 (en haut) à 31 (au pied).
func _face(h: int, p: Vector2i, bruit: int) -> Color:
	if h == 0:
		return PIERRE_CLAIRE if bruit % 4 == 0 else GRIS   # l'arête du haut accroche la lumière
	if h >= 30:
		return ENCRE   # l'ombre au pied de la paroi
	# Des fissures verticales, toujours aux mêmes colonnes, qui ne descendent pas jusqu'en bas.
	var colonne := _hasard(p.x, 0)
	if colonne % 9 == 0 and h > 2 + colonne % 6 and h < 20 + colonne % 8:
		return PIERRE_SOMBRE
	# Des strates : bandes horizontales un peu ondulées ; plus sombre en descendant.
	var strate := (h + int(2.0 * sin(p.x / 7.0))) / 5
	if h < 10:
		return GRIS if (strate + bruit % 5) % 4 else TAUPE
	if h < 22:
		return TAUPE if (strate + bruit % 6) % 5 else PIERRE_SOMBRE
	return PIERRE_SOMBRE if bruit % 7 else TAUPE


func _lettre(x: int, y: int) -> String:
	if y < 0 or y >= _carte.size() or x < 0 or x >= _carte[y].length():
		return "#"
	return _carte[y][x]


## Un nombre pseudo-aléatoire, toujours le même pour un pixel donné.
func _hasard(x: int, y: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663)) % 1000
