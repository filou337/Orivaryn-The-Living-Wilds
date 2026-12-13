class_name SolGrotte
extends Sprite2D
## Compose l'image du sol de la Gueule, une seule fois au chargement. PROVISOIRE (étape 1 de docs/fiches/gueule.md) :
## des couleurs de la palette, sans textures dessinées ; le vrai décor (sol, parois en 3/4, stalagmites, ouverture vue
## de dedans) viendra à l'étape 2.
## - sol (« . » et tout ce qui est posé dessus) : terre tassée taupe et grise, quelques graviers ;
## - roche (« # ») : le dessus noir ; la face visible (la case de roche juste au-dessus d'une galerie) en pierre ;
## - bassin (« ~ ») : eau sombre, plus claire au bord ;
## - autour de l'ouverture (« E ») : un sol plus clair, sablonneux.

const CASE := 16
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


func construire(carte: Array[String]) -> void:
	_carte = carte
	var largeur := carte[0].length()
	var image := Image.create(largeur * CASE, carte.size() * CASE, false, Image.FORMAT_RGBA8)
	var entree := Vector2i(-100, -100)
	for y in carte.size():
		var x := carte[y].find("E")
		if x >= 0:
			entree = Vector2i(x, y)
	for y in carte.size():
		for x in largeur:
			for py in CASE:
				for px in CASE:
					var p := Vector2i(x * CASE + px, y * CASE + py)
					image.set_pixelv(p, _couleur(x, y, px, py, p, entree))
	texture = ImageTexture.create_from_image(image)
	centered = false


func _couleur(x: int, y: int, px: int, py: int, p: Vector2i, entree: Vector2i) -> Color:
	var lettre := _lettre(x, y)
	var bruit := _hasard(p.x, p.y)
	if lettre == "#":
		if _lettre(x, y + 1) != "#":
			# La face de la paroi, vue de dessus en 3/4 : plus sombre en haut, une arête claire tout en haut.
			if py == 0:
				return PIERRE_SOMBRE
			if py == 1:
				return GRIS if bruit % 3 else TAUPE
			if py >= CASE - 2:
				return ENCRE   # l'ombre au pied de la paroi
			return TAUPE if (py + bruit % 4) < 9 else PIERRE_SOMBRE
		return BLEU_NUIT if bruit % 23 == 0 else ENCRE   # le dessus de la roche, dans le noir
	if lettre == "~":
		var bord := _lettre(x - 1, y) != "~" and px < 3 or _lettre(x + 1, y) != "~" and px > CASE - 4 \
			or _lettre(x, y - 1) != "~" and py < 3 or _lettre(x, y + 1) != "~" and py > CASE - 4
		if bord:
			return EAU_CLAIRE
		return EAU if bruit % 9 == 0 else EAU_PROFONDE
	# Le sol : sablonneux près de l'ouverture, terre tassée ailleurs.
	var pres := Vector2(x - entree.x, y - entree.y).length()
	if pres < 3.0 and bruit % 3 != 0:
		return SABLE.lerp(GRIS, clampf(pres / 3.0, 0.2, 1.0))
	if bruit % 41 == 0:
		return PIERRE_CLAIRE   # gravier
	if bruit % 13 == 0:
		return PIERRE_SOMBRE
	return GRIS if (bruit / 7) % 5 == 0 else TAUPE


func _lettre(x: int, y: int) -> String:
	if y < 0 or y >= _carte.size() or x < 0 or x >= _carte[y].length():
		return "#"
	return _carte[y][x]


## Un nombre pseudo-aléatoire, toujours le même pour un pixel donné.
func _hasard(x: int, y: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663)) % 1000
