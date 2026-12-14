class_name SolGrotte
extends Node2D
## Compose l'image du sol de la Gueule, une seule fois au chargement (fiches docs/fiches/gueule.md, « Apparence », et
## docs/fiches/parois_grotte.md) :
## - sol (« . » et tout ce qui est posé dessus) : terre tassée taupe et grise, graviers, petites flaques ;
##   sablonneux près de l'ouverture ; quelques pierres éboulées au pied des parois ;
## - roche (« # ») : une forme dessinée au pixel près (coins arrondis, bord qui ondule de 2 pixels : la collision,
##   elle, reste sur la grille). Au-dessus d'une galerie on voit la FACE de la paroi sur 32 pixels (strates, fissures,
##   veines claires, racines, mousse près de l'eau), puis une arête claire (le haut du mur), puis le DESSUS : de la
##   pierre sombre en blocs, vue d'en haut ;
## - bassin (« ~ ») : eau sombre, plus claire au bord ;
## - l'ouverture (« E ») : du sable clair, plus lumineux vers le bas (le jour qui entre).
##
## Comment : on calcule d'abord, pour chaque pixel de la carte, s'il est dans la roche (_roche_px), puis, colonne par
## colonne, à combien de pixels au-dessus du sol il se trouve (_au_dessus) : de 1 à 32, c'est la face ; un peu plus,
## l'arête ; au-delà, le dessus.
##
## L'image est coupée en MORCEAUX de 10 × 10 cases : chaque morceau ne reçoit que les lumières proches de lui
## (Godot limite le nombre de lumières qui touchent un même dessin ; une seule grande image les recevrait toutes).

const CASE := 16
const MORCEAU := 10   # cases de côté d'un morceau
const ENCRE := Color("2A2620")
const PIERRE_SOMBRE := Color("4A4640")
const TAUPE := Color("6A645A")
const GRIS := Color("8A8378")
const PIERRE_CLAIRE := Color("B3AC9E")
const SABLE := Color("E3CD8B")
const EAU_PROFONDE := Color("1F3340")
const EAU := Color("2C4B52")
const EAU_CLAIRE := Color("3F6663")
const MOUSSE := Color("4A5E3C")
const VERT := Color("7E8F55")
const KRAFT := Color("6E4A38")
const BOIS := Color("8F6243")
const FACE := 32       # hauteur de la face d'une paroi, en pixels (2 cases)
const ARRONDI := 4.0   # rayon des coins arrondis, en pixels

var _carte: Array[String]
var _entree := Vector2i(-100, -100)
var _lp := 0                          # largeur de la carte en pixels
var _hp := 0                          # hauteur de la carte en pixels
var _roche := PackedByteArray()       # 1 : ce pixel est dans la roche
var _au_dessus := PackedInt32Array()  # pixels de roche entre ce pixel et le sol en dessous (0 : c'est le sol)
var _humide := {}                     # case → 3 à côté d'un bassin, 2, puis 1 à 2 cases : la mousse diminue
var _bosses := PackedVector2Array()   # le décalage du bord, tous les 8 pixels (voir _decalage)
var _lb := 0                          # largeur de la grille des bosses
var _uni := PackedByteArray()         # 1 : la case et ses 8 voisines sont toutes roche, ou toutes non-roche
var _ondule_x := PackedInt32Array()  # le bord tordu des dalles du dessus (voir _dessus)
var _ondule_y := PackedInt32Array()
var _racines := PackedByteArray()     # 1 : une racine pend dans cette colonne de pixels (si une face y passe)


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
		for xx in largeur:
			if carte[y][xx] == "~":
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						var c := Vector2i(xx + dx, y + dy)
						_humide[c] = maxi(_humide.get(c, 0), 3 - maxi(absi(dx), absi(dy)))
	_lp = largeur * CASE
	_hp = carte.size() * CASE
	_lb = _lp / 8 + 2
	for j in _hp / 8 + 2:
		for i in _lb:
			_bosses.append(Vector2(_hasard(i * 3 + 1, j * 5 + 2) % 5 - 2, _hasard(i * 7 + 3, j * 11 + 5) % 5 - 2))
	_uni.resize(largeur * carte.size())
	for y in carte.size():
		for x in largeur:
			var r := _lettre(x, y) == "#"
			var pareil := true
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					pareil = pareil and (_lettre(x + dx, y + dy) == "#") == r
			_uni[y * largeur + x] = 1 if pareil else 0
	# D'abord chaque case pleine ou vide en entier (une ligne de pixels par rangée de cases, recopiée 16 fois), puis le
	# calcul précis seulement pour les cases qui touchent un bord (plus rapide : c'est le plus long du dessin).
	for y in carte.size():
		var ligne := PackedByteArray()
		for x in largeur:
			var plein := PackedByteArray()
			plein.resize(CASE)
			plein.fill(1 if carte[y][x] == "#" else 0)
			ligne.append_array(plein)
		for py in CASE:
			_roche.append_array(ligne)
	# Près d'un bord, seuls les pixels à 6 pixels ou moins d'une voisine différente (le bord ondule de 2, les coins
	# s'arrondissent sur 4) peuvent changer.
	var proche := ARRONDI + 2
	for y in carte.size():
		for x in largeur:
			if _uni[y * largeur + x]:
				continue
			var r := _lettre(x, y) == "#"
			var autre := func(dx: int, dy: int) -> bool: return (_lettre(x + dx, y + dy) == "#") != r
			var g: bool = autre.call(-1, 0)
			var d: bool = autre.call(1, 0)
			var h: bool = autre.call(0, -1)
			var b: bool = autre.call(0, 1)
			var hg: bool = autre.call(-1, -1)
			var hd: bool = autre.call(1, -1)
			var bg: bool = autre.call(-1, 1)
			var bd: bool = autre.call(1, 1)
			for ly in CASE:
				var en_haut: bool = ly < proche
				var en_bas: bool = ly >= CASE - proche
				for lx in CASE:
					var a_gauche: bool = lx < proche
					var a_droite: bool = lx >= CASE - proche
					if a_gauche and (g or en_haut and hg or en_bas and bg) or a_droite and (d or en_haut and hd or en_bas and bd) \
							or en_haut and h or en_bas and b:
						var px := x * CASE + lx
						var py := y * CASE + ly
						_roche[py * _lp + px] = 1 if _roche_px(px, py) else 0
	# Le bord tordu des dalles du dessus : un décalage par colonne et par ligne, qui ondule doucement.
	_ondule_x.resize(_hp)
	for py in _hp:
		_ondule_x[py] = roundi(_decalage(0, py).x * 2.0 + 2.0 * sin(py / 11.0))
	_ondule_y.resize(_lp)
	for px in _lp:
		_ondule_y[px] = roundi(_decalage(px, 0).y * 2.0 + 2.0 * sin(px / 13.0))
	_racines.resize(_lp)
	for px in _lp:
		_racines[px] = 1 if _hasard(px, 7) % 47 == 0 else 0
	_au_dessus.resize(_lp * _hp)
	for px in _lp:   # de bas en haut : chaque pixel de roche compte la distance jusqu'au sol en dessous
		var d := FACE * 4
		for py in range(_hp - 1, -1, -1):
			d = d + 1 if _roche[py * _lp + px] else 0
			_au_dessus[py * _lp + px] = d
	for my in range(0, carte.size(), MORCEAU):
		for mx in range(0, largeur, MORCEAU):
			var l := mini(MORCEAU, largeur - mx)
			var h := mini(MORCEAU, carte.size() - my)
			var image := Image.create(l * CASE, h * CASE, false, Image.FORMAT_RGBA8)
			for y in h:
				for x in l:
					var lettre := _lettre(mx + x, my + y)   # une fois par case
					for py in CASE:
						for px in CASE:
							var p := Vector2i((mx + x) * CASE + px, (my + y) * CASE + py)
							image.set_pixel(x * CASE + px, y * CASE + py, _couleur(lettre, mx + x, my + y, px, py, p))
			images.append(image)
	return images


func _couleur(lettre: String, x: int, y: int, px: int, py: int, p: Vector2i) -> Color:
	var bruit := _hasard(p.x, p.y)
	var i := p.y * _lp + p.x
	if _roche[i]:
		return _paroi(x, y, p, bruit)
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
	# (les cases du bord de la carte sont toujours de la roche : pas besoin de vérifier qu'on en sort)
	if _roche[i - 1] or _roche[i + 1]:
		return PIERRE_SOMBRE
	# Des pierres éboulées au pied des faces (sur le sol : elles ne bloquent rien).
	var pied := 1 if _roche[i - _lp] else 2 if _roche[i - 2 * _lp] else 3 if _roche[i - 3 * _lp] else 0
	if pied > 0:
		var tas := p.x / 6
		var largeur := 2 + _hasard(tas, p.y / CASE) % 2
		if _hasard(tas, p.y / CASE * 13) % 4 == 0 and p.x % 6 >= 1 and p.x % 6 <= largeur:
			if pied == 3:
				return ENCRE   # l'ombre sous la pierre
			return PIERRE_CLAIRE if pied == 1 and p.x % 6 == 1 else GRIS
	# Petites flaques : une tache d'eau de quelques pixels, une case sur 23 environ.
	var flaque := _hasard(x, y * 7)
	if flaque % 23 == 0 and Vector2(px - 4 - flaque % 7, (py - 5 - flaque % 5) * 1.6).length() < 3.0:
		return EAU if (px + py) % 4 else EAU_CLAIRE
	if bruit % 41 == 0:
		return PIERRE_CLAIRE   # gravier
	if bruit % 13 == 0:
		return PIERRE_SOMBRE
	return GRIS if (bruit / 7) % 5 == 0 else TAUPE


## Ce pixel est-il dans la roche ? La case dit « # » ou non ; on adoucit les coins (ARRONDI) et on fait onduler le
## bord en lisant la case un peu à côté (_decalage, 2 pixels au plus).
func _roche_px(px: int, py: int) -> bool:
	var q := Vector2(px, py) + _decalage(px, py)
	var tx := floori(q.x / CASE)
	var ty := floori(q.y / CASE)
	var lx := q.x - tx * CASE
	var ly := q.y - ty * CASE
	var roche := _lettre(tx, ty) == "#"
	var sx := -1 if lx < CASE / 2.0 else 1
	var sy := -1 if ly < CASE / 2.0 else 1
	var cx := lx if sx < 0 else CASE - lx   # distance au bord, du côté du coin le plus proche
	var cy := ly if sy < 0 else CASE - ly
	if cx < ARRONDI and cy < ARRONDI:
		var h := _lettre(tx + sx, ty) == "#"
		var v := _lettre(tx, ty + sy) == "#"
		# Coin sortant (roche, ses deux voisines sol) ou rentrant (sol, ses deux voisines roche) : on l'arrondit.
		if h == v and h != roche and Vector2(ARRONDI - cx, ARRONDI - cy).length() > ARRONDI:
			return not roche
	return roche


## Le petit décalage (−2 à 2 pixels) qui fait onduler le bord : des valeurs au hasard tous les 8 pixels, mélangées
## en douceur entre elles. Aucun autour de l'ouverture (elle garde sa forme).
func _decalage(px: int, py: int) -> Vector2:
	if absi(px / CASE - _entree.x) <= 1 and absi(py / CASE - _entree.y) <= 1:
		return Vector2.ZERO
	var gx := px / 8.0
	var gy := py / 8.0
	var i := floori(gx)
	var j := floori(gy)
	var k := j * _lb + i
	var haut := _bosses[k].lerp(_bosses[k + 1], gx - i)
	var bas := _bosses[k + _lb].lerp(_bosses[k + _lb + 1], gx - i)
	return haut.lerp(bas, gy - j)


## Un pixel de roche : la face (32 pixels au-dessus du sol), l'arête du haut du mur, ou le dessus.
func _paroi(x: int, y: int, p: Vector2i, bruit: int) -> Color:
	var i := p.y * _lp + p.x
	var d := _au_dessus[i]
	if d <= FACE:
		return _face(FACE - d, p, bruit)
	# L'arête : 2 lignes claires juste au-dessus de la face, parfois 3 (un peu bosselée).
	var arete := d - FACE
	if arete <= 2 + (1 if _hasard(p.x / 2, 3) % 3 == 0 else 0):
		if bruit % 5 < _humide.get(Vector2i(x, y), 0) - 1:
			return MOUSSE
		if arete == 1:
			return PIERRE_CLAIRE if bruit % 3 else GRIS
		return GRIS if arete == 2 and bruit % 4 else TAUPE
	# Le bord du dessus le long d'une galerie, à gauche, à droite ou en haut : une lèvre de pierre.
	if p.x >= 2 and p.x < _lp - 2 and p.y >= 2:
		if not _roche[i - 1] or not _roche[i + 1] or not _roche[i - _lp]:
			return TAUPE
		if not _roche[i - 2] or not _roche[i + 2] or not _roche[i - 2 * _lp]:
			return PIERRE_SOMBRE
	return _dessus(p, bruit)


## Le dessus de la roche, vu d'en haut : de grandes dalles de pierre sombre aux bords tordus (la grille des dalles est
## déformée par _ondule_x et _ondule_y, et une partie des joints manque), joints à l'encre, le bord haut-gauche un peu éclairé.
func _dessus(p: Vector2i, bruit: int) -> Color:
	var qy := p.y + _ondule_y[p.x] + 8
	var rang := qy / 9
	var largeur := 10 + _hasard(rang, 3) % 8
	var qx := p.x + _ondule_x[p.y] + 8 + _hasard(rang, 4) % largeur
	var bloc := qx / largeur
	var dans_x := qx - bloc * largeur
	var dans_y := qy - rang * 9
	if dans_x == 0 and _hasard(bloc, rang) % 4 != 0 or dans_y == 0 and _hasard(bloc, rang + 50) % 3 != 0:
		return ENCRE
	if (dans_x == 1 or dans_y == 1) and _hasard(bloc, rang) % 2 == 0:
		return PIERRE_SOMBRE
	var teinte := _hasard(bloc, rang * 3 + 1) % 4   # certaines dalles un peu plus claires
	return PIERRE_SOMBRE if bruit % 6 < teinte else ENCRE


## La face d'une paroi, ligne h de 0 (en haut) à 31 (au pied).
func _face(h: int, p: Vector2i, bruit: int) -> Color:
	if h >= FACE - 2:
		return ENCRE   # l'ombre au pied de la paroi
	# Des racines qui pendent du haut de la face, de temps en temps (la forêt est au-dessus).
	for c in range(maxi(p.x - 1, 0), mini(p.x + 2, _lp)):
		if _racines[c] and h < 5 + _hasard(c, 8) % 12 and p.x == c + roundi(sin(h / 3.0 + c) * 0.8):
			return BOIS if h % 4 == 0 else KRAFT
	if h == 0:
		return GRIS
	# Des veines claires : de petits traits obliques.
	var u := p.x + h
	if _hasard(u, 5) % 61 == 0 and h > 3 + _hasard(u, 6) % 10 and h < 9 + _hasard(u, 6) % 10:
		return PIERRE_CLAIRE
	# Des fissures obliques, dans les deux sens, qui ne descendent pas jusqu'en bas.
	var f1 := p.x - h / 2
	var f2 := p.x + h / 2
	if _hasard(f1, 9) % 61 == 0 and h > 2 + _hasard(f1, 10) % 6 and h < 16 + _hasard(f1, 10) % 10 \
			or _hasard(f2, 11) % 71 == 0 and h > 4 + _hasard(f2, 12) % 8 and h < 20 + _hasard(f2, 12) % 6:
		return ENCRE if h % 3 else PIERRE_SOMBRE
	# Près d'un bassin : de la mousse (plus vers le pied) et des taches d'humidité.
	var humide: int = _humide.get(Vector2i(p.x / CASE, p.y / CASE), 0)
	if humide > 0:
		var m := _hasard(p.x / 2, p.y / 2) % 10
		if m < humide * 2 - (2 if h < 16 else 0):
			return MOUSSE if m % 2 == 0 else VERT
		if m == 5:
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
