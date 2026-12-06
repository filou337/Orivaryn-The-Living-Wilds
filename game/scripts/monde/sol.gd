class_name Sol
extends Sprite2D
## Compose l'image du sol d'une zone, une seule fois au chargement :
## - herbe partout, qui s'assombrit en sous-bois là où les arbres sont nombreux (fondu par petites taches) ;
## - chemins de terre (lettre ":") aux bords irréguliers, grignotés par l'herbe ;
## - eau (provisoire, sera refaite à l'étape « eau ») ;
## - détails posés automatiquement : touffes partout, fleurs dans les clairières,
##   feuilles mortes et brindilles sous les arbres.
## Fiche : docs/fiches/sol.md — textures : assets/sprites/decors/sol/

const CASE := 16
const DOSSIER := "res://assets/sprites/decors/sol/"
const ARBRES := "TtBbPpSs"
const EAU := Color("2E3A55")
const BERGE := Color("6E4A38")
const REFLET := Color(0.976, 0.965, 0.937, 0.35)

var _carte: Array[String]
var _densite: Array = []  # densité d'arbres de chaque case, de 0 (clairière) à 1 (sous-bois)
var _textures := {}       # nom → Image


func construire(carte: Array[String]) -> void:
	_carte = carte
	for nom in ["herbe_1", "herbe_2", "herbe_3", "herbe_4", "sous_bois_1", "sous_bois_2", "sous_bois_3",
			"terre_1", "terre_2", "terre_3", "touffe_1", "touffe_2", "fleur_mauve", "fleur_sable",
			"fleur_papier", "fleur_abricot", "feuilles_1", "feuilles_2", "feuilles_3", "brindille"]:
		var image: Image = load(DOSSIER + nom + ".png").get_image()
		image.convert(Image.FORMAT_RGBA8)
		_textures[nom] = image
	_calculer_densite()
	var largeur := carte[0].length()
	var image := Image.create(largeur * CASE, carte.size() * CASE, false, Image.FORMAT_RGBA8)
	for y in carte.size():
		for x in largeur:
			_peindre_case(image, x, y)
	for y in carte.size():
		for x in largeur:
			_poser_details(image, x, y)
	texture = ImageTexture.create_from_image(image)
	centered = false


## Nombre d'arbres dans les 5 × 5 cases autour → densité de 0 à 1.
func _calculer_densite() -> void:
	for y in _carte.size():
		var ligne := []
		for x in _carte[0].length():
			var arbres := 0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					if ARBRES.contains(_lettre(x + dx, y + dy)):
						arbres += 1
			ligne.append(clampf((arbres - 1) / 5.0, 0.0, 1.0))
		_densite.append(ligne)


func _peindre_case(image: Image, x: int, y: int) -> void:
	var coin := Vector2i(x * CASE, y * CASE)
	var lettre := _lettre(x, y)
	if lettre == "~":
		_peindre_eau(image, x, y)
		return
	var herbe: Image = _textures["herbe_%d" % (_hasard(x, y, 1) % 4 + 1)]
	var sous_bois: Image = _textures["sous_bois_%d" % (_hasard(x, y, 2) % 3 + 1)]
	var terre: Image = _textures["terre_%d" % (_hasard(x, y, 3) % 3 + 1)]
	var pres_chemin := lettre == ":"
	var uniforme := _densite_voisins_egale(x, y)
	if not pres_chemin and uniforme:
		# Case entièrement en herbe ou entièrement en sous-bois : copie rapide.
		image.blit_rect(sous_bois if _densite[y][x] > 0.5 else herbe, Rect2i(0, 0, CASE, CASE), coin)
		return
	for py in CASE:
		for px in CASE:
			var gx := coin.x + px
			var gy := coin.y + py
			var couleur: Color
			if _est_terre(x, y, px, py):
				couleur = terre.get_pixel(px, py)
			elif _densite_pixel(gx, gy) * 16.0 > _hasard(gx / 2, gy / 2, 8) % 16:  # taches de 2 × 2 pixels
				couleur = sous_bois.get_pixel(px, py)
			else:
				couleur = herbe.get_pixel(px, py)
			image.set_pixel(gx, gy, couleur)


## Ce pixel de la case (x, y) est-il de la terre ? Seules les cases « : » en ont. Leurs bords sont irréguliers :
## l'herbe « grignote » de 0 à 3 pixels, une profondeur qui varie doucement le long du bord.
func _est_terre(x: int, y: int, px: int, py: int) -> bool:
	var directions := [[Vector2i.LEFT, px, y * CASE + py], [Vector2i.RIGHT, CASE - 1 - px, y * CASE + py],
		[Vector2i.UP, py, x * CASE + px], [Vector2i.DOWN, CASE - 1 - py, x * CASE + px]]
	if _lettre(x, y) == ":":
		for d in directions:
			var voisin: Vector2i = Vector2i(x, y) + d[0]
			if _lettre(voisin.x, voisin.y) != ":" and d[1] < floori(3.5 * _bruit(d[2] / 5.0, d[0].x * 3 + d[0].y)):
				return false
		return true
	return false


func _peindre_eau(image: Image, x: int, y: int) -> void:
	var coin := Vector2i(x * CASE, y * CASE)
	image.fill_rect(Rect2i(coin, Vector2i(CASE, CASE)), EAU)
	var h := _hasard(x, y, 4)
	if h % 5 == 0:
		image.fill_rect(Rect2i(coin + Vector2i(3 + h % 8, 4 + h % 9), Vector2i(4, 1)), EAU.lerp(Color.WHITE, 0.3))
	if _lettre(x - 1, y) not in ["~", "#"]:
		image.fill_rect(Rect2i(coin, Vector2i(1, CASE)), BERGE)
	if _lettre(x + 1, y) not in ["~", "#"]:
		image.fill_rect(Rect2i(coin + Vector2i(CASE - 1, 0), Vector2i(1, CASE)), BERGE)


## Détails posés automatiquement selon l'endroit.
func _poser_details(image: Image, x: int, y: int) -> void:
	var lettre := _lettre(x, y)
	if lettre in ["~", ":"]:
		return
	var densite: float = _densite[y][x]
	var tirages := [
		["touffe_%d" % (_hasard(x, y, 5) % 2 + 1), 0.35],
		[["fleur_mauve", "fleur_mauve", "fleur_sable", "fleur_papier", "fleur_abricot"][_hasard(x, y, 6) % 5], 0.30 * (1.0 - densite)],
		["feuilles_%d" % (_hasard(x, y, 7) % 3 + 1), 0.10 + 0.45 * densite],
		["brindille", 0.12 * densite],
	]
	for i in tirages.size():
		var nom: String = tirages[i][0]
		if (_hasard(x, y, 10 + i) % 1000) / 1000.0 < tirages[i][1]:
			var detail: Image = _textures[nom]
			var position_detail := Vector2i(x * CASE + _hasard(x, y, 20 + i) % 9, y * CASE + _hasard(x, y, 30 + i) % 9)
			image.blend_rect(detail, Rect2i(0, 0, detail.get_width(), detail.get_height()), position_detail)


func _densite_voisins_egale(x: int, y: int) -> bool:
	var d: float = _densite[y][x]
	if d > 0.0 and d < 1.0:
		return false
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var yy := clampi(y + dy, 0, _carte.size() - 1)
			var xx := clampi(x + dx, 0, _carte[0].length() - 1)
			if _densite[yy][xx] != d:
				return false
	return true


## Densité à un pixel précis : interpolée entre les centres des cases voisines (fondu progressif).
func _densite_pixel(gx: int, gy: int) -> float:
	var fx := (gx - CASE / 2.0) / CASE
	var fy := (gy - CASE / 2.0) / CASE
	var x0 := floori(fx)
	var y0 := floori(fy)
	var tx := fx - x0
	var ty := fy - y0
	var haut: float = lerpf(_d(x0, y0), _d(x0 + 1, y0), tx)
	var bas: float = lerpf(_d(x0, y0 + 1), _d(x0 + 1, y0 + 1), tx)
	return lerpf(haut, bas, ty)


func _d(x: int, y: int) -> float:
	return _densite[clampi(y, 0, _carte.size() - 1)][clampi(x, 0, _carte[0].length() - 1)]


func _lettre(x: int, y: int) -> String:
	if y < 0 or y >= _carte.size() or x < 0 or x >= _carte[y].length():
		return "#"
	return _carte[y][x]


## Nombre « au hasard » mais toujours le même pour une case donnée (la carte est identique à chaque partie).
func _hasard(x: int, y: int, sel: int) -> int:
	var h := x * 374761393 + y * 668265263 + sel * 2246822519
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))


## Bruit doux à une dimension, entre 0 et 1 (pour des bords qui varient sans à-coups).
func _bruit(t: float, sel: int) -> float:
	var i := floori(t)
	var f := t - i
	var a := (_hasard(i, sel, 99) % 1000) / 1000.0
	var b := (_hasard(i + 1, sel, 99) % 1000) / 1000.0
	return lerpf(a, b, f * f * (3.0 - 2.0 * f))
