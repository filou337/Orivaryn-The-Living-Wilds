class_name Arbre
extends StaticBody2D
## Un arbre : tronc + feuillage qui ondule au vent, feuilles (ou pommes de pin) qui tombent de temps en temps,
## feuillage à moitié transparent quand le héros passe derrière.
## Fiche : docs/fiches/arbre.md — images : assets/sprites/decors/arbres/<espece>_<taille>_*.png
##
## Frappé (fiche docs/fiches/recolte_progressive.md) : il tremble, perd des feuilles ; au 3e coup, une branche
## tombe à son pied (au plus 2 branches, qui repoussent en 1 jour de jeu). Le soir et la nuit, le coup attire Mitis.
##
## Bouleau (fiche docs/fiches/fabrication.md) : on pèle son écorce (Action tenue au pied) ; pelé, une petite tache
## caramel reste sur le tronc jusqu'à ce que l'écorce repousse (1 jour).
##
## Hache (fiche docs/fiches/hache.md) : tenue en main, chaque coup compte ; au dernier (3 petit, 6 grand), l'arbre
## bascule et s'efface, donne son bois et laisse une souche. 3 jours : une pousse ; 6 jours : un petit arbre.
## Pas les arbres-refuges ni ceux du bord (coupable = false, réglé par la zone).
##
## L'origine est au pied du tronc (bas de l'image).

const DUREE_IMAGE_VENT := 0.45   # secondes par image d'ondulation
const OPACITE_DERRIERE := 0.45   # opacité du feuillage quand le héros est derrière
const COUPS_PAR_BRANCHE := 3
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md) : le bois, ou la souche sous la pelle.
var matiere: String:
	get:
		return "souche" if etat in ["souche", "pousse"] else "arbre"
const BRANCHES_MAX := 2
## Réglages de chaque espèce :
## - collision : taille de la base du tronc, par taille d'arbre
## - tronc_visible : hauteur de tronc visible sous le feuillage (pixels), pour la transparence
## - chute : ce qui tombe de l'arbre (feuilles ou pommes de pin) : couleurs, taille en pixels,
##   délai entre deux chutes (min, max), balancement pendant la chute, durée au sol
const ESPECES := {
	"chene": {
		"collision": {"grand": Vector2(10, 4), "petit": Vector2(6, 3)},
		"tronc_visible": {"grand": 26, "petit": 16},
		"chute": {"couleurs": [Color("7E8F55"), Color("A7B067")], "taille": Vector2(2, 1),
			"delai": Vector2(5, 14), "balancement": 10.0, "duree": 9.0},
	},
	"refuge": {   # l'arbre-refuge (vieux chêne), voir arbre_refuge.gd
		"collision": {"grand": Vector2(14, 5)},
		"tronc_visible": {"grand": 30},
		"chute": {"couleurs": [Color("7E8F55"), Color("A7B067")], "taille": Vector2(2, 1),
			"delai": Vector2(5, 14), "balancement": 10.0, "duree": 9.0},
	},
	"bouleau": {
		"collision": {"grand": Vector2(6, 3), "petit": Vector2(4, 2)},
		"tronc_visible": {"grand": 26, "petit": 17},
		"chute": {"couleurs": [Color("A7B067"), Color("E3CD8B"), Color("7E8F55")], "taille": Vector2(2, 1),
			"delai": Vector2(5, 14), "balancement": 10.0, "duree": 9.0},
	},
	"pin": {
		"collision": {"grand": Vector2(8, 4), "petit": Vector2(4, 3)},
		"tronc_visible": {"grand": 12, "petit": 7},
		"chute": {"couleurs": [Color("6E4A38"), Color("8F6243")], "taille": Vector2(2, 2),
			"delai": Vector2(20, 45), "balancement": 0.0, "duree": 25.0},
	},
	"saule": {
		"collision": {"grand": Vector2(8, 4), "petit": Vector2(6, 3)},
		"tronc_visible": {"grand": 6, "petit": 4},  # les rideaux descendent presque jusqu'au sol
		"chute": {"couleurs": [Color("5D7052"), Color("B3AC9E"), Color("7E8F55")], "taille": Vector2(1, 2),
			"delai": Vector2(6, 14), "balancement": 8.0, "duree": 9.0},
	},
}

var espece := "chene"
var taille := "grand"

var _tronc: Sprite2D
var _feuillage: Sprite2D
var _couche_feuilles: Node2D
var _vent := 0.0
var _prochaine_feuille := 0.0
## Feuilles en train de tomber : { "pos", "age", "sol" (hauteur où elle se pose) }
var _feuilles: Array[Dictionary] = []
var rayon_frappe := 6.0           # le tronc : le coup l'atteint un peu avant son pied
var _coups := 0                   # coups reçus depuis la dernière branche
var _branches := BRANCHES_MAX     # branches qu'il peut encore donner
var _repousse_a := 0.0            # moment (Temps.total) où ses branches auront repoussé
var _secousse := 0.0              # > 0 : frappé, le feuillage tremble (secondes restantes)
var _pelure: Node2D               # bouleau : la tache claire de l'écorce pelée (cachée tant qu'il a son écorce)
## La hache (fiche docs/fiches/hache.md)
var coupable := false             # réglé par la zone : ni refuge, ni bord de carte
var etat := "arbre"               # « arbre », « chute » (il tombe), « souche », « pousse », « arrachee » (pelle)
var coupe_a := -1.0               # moment (Temps.total) où il a été coupé (-1 : jamais)
var taille_coupee := ""           # sa taille quand on l'a coupé (pour l'image de la souche)
var _coups_hache := 0
var _coups_pelle := 0
var _forme: CollisionShape2D
var _souche: Sprite2D
var _pousse: Sprite2D
var _copeaux: Array[Dictionary] = []   # { pos, vitesse, age }


func _init(quelle_espece := "chene", quelle_taille := "grand") -> void:
	espece = quelle_espece
	taille = quelle_taille


func _ready() -> void:
	var chemin := "res://assets/sprites/decors/arbres/%s_%s_" % [espece, taille]
	_tronc = _creer_sprite(load(chemin + "tronc.png"), 1)
	_feuillage = _creer_sprite(load(chemin + "feuillage.png"), 4)
	_souche = _creer_sprite(load(chemin + "tronc.png"), 1)   # l'image changera à la coupe
	_souche.visible = false
	add_child(_souche)
	_pousse = _creer_sprite(load("res://assets/sprites/decors/arbres/pousse.png"), 1)
	_pousse.visible = false
	add_child(_pousse)
	_couche_feuilles = Node2D.new()
	_couche_feuilles.draw.connect(_dessiner_feuilles)
	add_child(_tronc)
	if espece == "bouleau":
		_pelure = Node2D.new()
		_pelure.position = _tache_ecorce()
		_pelure.visible = false
		_pelure.draw.connect(_dessiner_pelure)
		add_child(_pelure)   # sur le tronc, sous le feuillage
		add_child(Recoltable.new("ecorce", 16))
	add_child(_feuillage)
	add_child(_couche_feuilles)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = ESPECES[espece].collision[taille]
	forme.shape = rectangle
	forme.position = Vector2(0, -rectangle.size.y / 2)
	add_child(forme)
	_forme = forme
	_vent = randf() * 4.0  # chaque arbre ondule à son propre rythme
	add_to_group("frappables")
	_prochaine_feuille = randf_range(2.0, 12.0)


func _process(delta: float) -> void:
	_animer_copeaux(delta)
	if etat == "souche" or etat == "pousse":
		_repousser()
		return
	if etat == "chute" or etat == "arrachee":
		return
	_vent += delta / DUREE_IMAGE_VENT
	_feuillage.frame = int(_vent) % 4
	_regler_transparence(delta)
	_faire_tomber_feuilles(delta)
	if _secousse > 0.0:
		_secousse = maxf(_secousse - delta, 0.0)
		_feuillage.position.x = roundf(sin(_secousse * 60.0)) if _secousse > 0.0 else 0.0
	if _branches < BRANCHES_MAX and Temps.total >= _repousse_a:
		_branches = BRANCHES_MAX


## Bouleau : où mettre la tache d'écorce pelée (au milieu du tronc, 12 px au-dessus du pied).
func _tache_ecorce() -> Vector2:
	var image := _tronc.texture.get_image()
	var y := image.get_height() - 13
	var gauche := -1
	var droite := -1
	for x in image.get_width():
		if image.get_pixel(x, y).a > 0.5:
			if gauche == -1:
				gauche = x
			droite = x
	var milieu := (gauche + droite) / 2
	return Vector2(milieu - image.get_width() / 2 - 1, -14)


## La tache : 2 × 3 pixels, caramel et bois en damier (le bois sous l'écorce).
func _dessiner_pelure() -> void:
	for y in 3:
		for x in 2:
			_pelure.draw_rect(Rect2(x, y, 1, 1), Color("C18845") if (x + y) % 2 == 0 else Color("8F6243"))


## L'ours a griffé ce tronc (fiche docs/fiches/ours.md) : 3 traits clairs en biais, à hauteur d'ours.
## Posés sur l'image du tronc : ils disparaissent avec lui quand on le coupe.
func griffer() -> void:
	if _tronc.has_node("griffures"):
		return
	var griffures := Node2D.new()
	griffures.name = "griffures"
	griffures.position = _tache_ecorce() + Vector2(0, -3)
	griffures.draw.connect(func():
		for i in 3:
			for k in 4:
				griffures.draw_rect(Rect2(i * 2 - 2 + (1 if k >= 2 else 0), k, 1, 1), Color("DBC8B0")))
	_tronc.add_child(griffures)


## Appelées par le Recoltable de l'écorce (bouleau seulement).
func quand_recolte() -> void:
	_pelure.visible = true


func quand_repousse() -> void:
	_pelure.visible = false


## Le héros le frappe : il tremble, quelques feuilles tombent ; au 3e coup, une branche (s'il en reste).
## Le bruit : Mitis l'entend de loin le soir et la nuit (elle viendra voir plus tard : voir Mitis.entendre_coup).
func recevoir_frappe() -> bool:
	if (etat == "souche" or etat == "pousse") and EtatJoueur.tient("pelle"):
		return _coup_de_pelle()
	if etat != "arbre":
		return false   # souche, pousse sans pelle, arrachée : le coup passe à côté
	if coupable and EtatJoueur.tient("hache"):
		return _coup_de_hache()
	_secousse = 0.3
	for i in randi_range(4, 6):
		_ajouter_feuille()
	# Le bruit vient d'où se tient le héros (un endroit où l'on peut marcher, contrairement au tronc).
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	get_tree().call_group("mitis", "entendre_coup", heros.global_position if heros else global_position)
	if _branches <= 0:
		return true
	_coups += 1
	if _coups >= COUPS_PAR_BRANCHE:
		_coups = 0
		_branches -= 1
		_repousse_a = Temps.total + Temps.duree_jour()
		var branche := BrancheTombee.new()
		var cote := -1.0 if randf() < 0.5 else 1.0
		branche.position = position + Vector2(cote * 10.0, 5.0)
		get_parent().add_child(branche)
	return true


## Pour la sauvegarde (zone.gd) : un nom unique (sa place sur la carte).
func identifiant() -> String:
	return "arbre@%d,%d" % [position.x, position.y]


func _r(cle: String) -> float:
	return Reglages.val("hache", cle)


## Un coup de hache : secousse, feuilles, copeaux, bruit (Mitis, oiseaux) ; au dernier, il tombe.
func _coup_de_hache() -> bool:
	_secousse = 0.3
	for i in 2:
		_ajouter_feuille()
	for i in 4:
		_copeaux.append({"pos": Vector2(randf_range(-3, 3), -6), "age": 0.0,
			"vitesse": Vector2(randf_range(-30, 30), randf_range(-40, -15))})
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	var point := heros.global_position if heros else global_position
	get_tree().call_group("mitis", "entendre_coup", point)
	for groupe in get_tree().get_nodes_in_group("oiseaux_poses"):
		if groupe.global_position.distance_to(global_position) < _r("oiseaux_cases") * 16.0:
			groupe._s_envoler(global_position)
	_coups_hache += 1
	if _coups_hache >= int(_r("coups_grand" if taille == "grand" else "coups_petit")):
		_abattre(point)
	return true


## Il tombe : il bascule du côté opposé au héros et s'efface ; le bois va dans le sac (le reste : un baluchon).
func _abattre(depuis: Vector2) -> void:
	etat = "chute"
	_donner_bois()
	var sens := 1.0 if global_position.x >= depuis.x else -1.0
	var chute := create_tween().set_parallel(true)
	for sprite in [_tronc, _feuillage]:
		chute.tween_property(sprite, "rotation", sens * PI / 2.0, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		chute.tween_property(sprite, "modulate:a", 0.0, 0.3).set_delay(0.5)
	if _pelure:
		_pelure.visible = false
	chute.chain().tween_callback(func(): _devenir_souche(Temps.total, taille))


func _donner_bois() -> void:
	var gains := {"bois": int(_r("bois_grand" if taille == "grand" else "bois_petit"))}
	if taille == "grand":
		gains["branche"] = int(_r("branches_grand"))
	if espece == "bouleau":
		gains["ecorce"] = int(_r("ecorces_bouleau"))
	EtatJoueur.donner_ou_deposer(gains, position + Vector2(0, 8), get_parent())


## Devient une souche (coupé à ce moment-là, à cette taille) ; aussi à la reprise d'une partie.
func _devenir_souche(quand: float, quelle_taille: String) -> void:
	etat = "souche"
	coupe_a = quand
	taille_coupee = quelle_taille
	_coups_hache = 0
	_tronc.visible = false
	_feuillage.visible = false
	_feuilles.clear()   # la couche reste visible : elle montre les mottes de terre à la pelle
	_souche.texture = load("res://assets/sprites/decors/arbres/%s_%s_souche.png" % [espece, quelle_taille])
	_souche.offset = Vector2(-_souche.texture.get_width() / 2.0, -_souche.texture.get_height())
	_souche.visible = true
	_pousse.position = Vector2(0, -_souche.texture.get_height() + 2)
	for enfant in get_children():   # le bouleau : plus d'écorce à peler
		if enfant is Recoltable:
			enfant.remove_from_group("recoltables")
	queue_redraw()
	_repousser()


## Souche → pousse (pousse_jours) → petit arbre (arbre_jours), selon le temps écoulé depuis la coupe.
func _repousser() -> void:
	var jours := (Temps.total - coupe_a) / Temps.duree_jour()
	if jours >= _r("arbre_jours"):
		_redevenir_arbre()
	elif jours >= _r("pousse_jours") and etat == "souche":
		etat = "pousse"
		_pousse.visible = true


## Il a repoussé : un petit arbre de la même espèce (on pourra le recouper).
func _redevenir_arbre() -> void:
	etat = "arbre"
	taille = "petit"
	var chemin := "res://assets/sprites/decors/arbres/%s_petit_" % espece
	for paire in [[_tronc, "tronc.png", 1], [_feuillage, "feuillage.png", 4]]:
		var sprite: Sprite2D = paire[0]
		sprite.texture = load(chemin + paire[1])
		sprite.offset = Vector2(-sprite.texture.get_width() / paire[2] / 2.0, -sprite.texture.get_height())
		sprite.rotation = 0.0
		sprite.modulate.a = 1.0
		sprite.visible = true
	_couche_feuilles.visible = true
	_souche.visible = false
	_pousse.visible = false
	_branches = BRANCHES_MAX
	for enfant in get_children():
		if enfant is Recoltable:
			enfant.add_to_group("recoltables")
	if _pelure:
		_pelure.position = _tache_ecorce()
	queue_redraw()


## À la reprise d'une partie (zone.gd) : il avait été coupé (et peut-être arraché).
func restaurer(donnees: Dictionary) -> void:
	_devenir_souche(float(donnees.coupe_a), str(donnees.taille))
	if donnees.get("arrachee", false):
		_arracher(false)


## Pelle sur la souche (fiche docs/fiches/pioche_pelle.md) : des mottes sautent ; au 3e coup, arrachée.
func _coup_de_pelle() -> bool:
	_coups_pelle += 1
	for i in 4:
		_copeaux.append({"pos": Vector2(randf_range(-3, 3), -3), "age": 0.0,
			"vitesse": Vector2(randf_range(-30, 30), randf_range(-35, -15))})
	if _coups_pelle >= int(Reglages.val("outils", "coups_souche")):
		EtatJoueur.donner_ou_deposer({"bois": 1}, position + Vector2(0, 8), get_parent())
		_arracher(true)
	return true


## Arrachée : plus de souche ni de repousse, la case est libre ; un tas de terre reste 1 jour (pas à la reprise).
func _arracher(tas: bool) -> void:
	etat = "arrachee"
	_souche.visible = false
	_pousse.visible = false
	_forme.set_deferred("disabled", true)
	var zone := get_tree().get_first_node_in_group("zone")
	if zone:
		zone.liberer(zone.case_de(position + Vector2(0, -4)))
		if tas:
			zone.marquer("tas_terre", position + Vector2(0, -2), Reglages.val("outils", "trou_jours"))
	queue_redraw()


func _animer_copeaux(delta: float) -> void:
	if _copeaux.is_empty():
		return
	for copeau in _copeaux:
		copeau.age += delta
		copeau.vitesse.y += 90.0 * delta
		copeau.pos += copeau.vitesse * delta
	_copeaux = _copeaux.filter(func(c): return c.age < 0.5)
	_couche_feuilles.queue_redraw()


func _regler_transparence(delta: float) -> void:
	var cible := 1.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.position.y < position.y:
		var largeur := _feuillage.texture.get_width() / 4.0
		var hauteur := float(_feuillage.texture.get_height())
		var zone := Rect2(position + Vector2(-largeur / 2, -hauteur), Vector2(largeur, hauteur - ESPECES[espece].tronc_visible[taille]))
		if zone.has_point(heros.position + Vector2(0, -8)):
			cible = OPACITE_DERRIERE
	_feuillage.modulate.a = move_toward(_feuillage.modulate.a, cible, 3.0 * delta)


func _faire_tomber_feuilles(delta: float) -> void:
	var chute: Dictionary = ESPECES[espece].chute
	_prochaine_feuille -= delta
	if _prochaine_feuille <= 0.0:
		_prochaine_feuille = randf_range(chute.delai.x, chute.delai.y)
		_ajouter_feuille()
	for feuille in _feuilles:
		feuille.age += delta
		if feuille.pos.y < feuille.sol:
			feuille.pos += Vector2(sin(feuille.age * 3.0) * chute.balancement, 14.0 + 30.0 * float(chute.balancement == 0.0)) * delta
	_feuilles = _feuilles.filter(func(f): return f.age < chute.duree)  # disparaît après un moment au sol
	_couche_feuilles.queue_redraw()


func _ajouter_feuille() -> void:
	var chute: Dictionary = ESPECES[espece].chute
	var largeur := _feuillage.texture.get_width() / 4.0
	_feuilles.append({
		"pos": Vector2(randf_range(-largeur * 0.35, largeur * 0.35), -ESPECES[espece].tronc_visible[taille] - randf_range(0, 8)),
		"age": 0.0, "sol": randf_range(-2.0, 5.0), "couleur": chute.couleurs.pick_random()})


func _dessiner_feuilles() -> void:
	for copeau in _copeaux:   # copeaux de bois (hache) ou mottes de terre (pelle, sur la souche)
		_couche_feuilles.draw_rect(Rect2(copeau.pos.round(), Vector2.ONE), Color("E3CD8B") if etat == "arbre" else Color("6E4A38"))
	var chute: Dictionary = ESPECES[espece].chute
	for feuille in _feuilles:
		var opacite := clampf(chute.duree - feuille.age, 0.0, 1.0)
		_couche_feuilles.draw_rect(Rect2(feuille.pos.round(), chute.taille), Color(feuille.couleur, opacite))


## Ombre au sol (dessinée sous le tronc et le feuillage).
func _draw() -> void:
	var rayon := 12.0 if taille == "grand" else 7.0
	if etat == "souche" or etat == "pousse":
		rayon = 6.0
	if etat == "arrachee":
		return
	draw_colored_polygon(Decor.ellipse(Vector2(0, -1), rayon, rayon * 0.3), Color("2A2620", 0.3))


func _creer_sprite(texture: Texture2D, images: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = images
	sprite.centered = false
	sprite.offset = Vector2(-texture.get_width() / images / 2.0, -texture.get_height())
	return sprite
