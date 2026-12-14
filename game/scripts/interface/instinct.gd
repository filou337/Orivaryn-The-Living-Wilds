class_name Instinct
extends Node2D
## L'instinct : une jauge invisible (EtatJoueur.instinct, 0 à 100) qui monte quand un loup ou l'ours menace le héros.
## Ce nœud la calcule à chaque image et dessine ses signaux : voile sombre sur les bords (plus épais du côté de
## danger, qui pulse au maximum), couleurs qui pâlissent ; il fait battre le cœur (vibration sur téléphone).
## Le héros, lui, affiche le « ! » et tourne la tête vers l'animal (heros.gd). Fiche : docs/fiches/instinct.md
## Placé en PREMIER dans le calque de l'interface : il passe sous les jauges et les boutons.

const ENCRE := Color("2A2620")
const BANDE := 2   # le voile est dessiné en bandes de 2 pixels (rendu pixel)

var direction := Vector2.ZERO   # vers le danger le plus proche (pour le voile), vide s'il n'y en a pas
var _paleur: ColorRect          # rectangle plein écran avec le shader qui fait pâlir le monde
var _prochain_battement := 0.0  # secondes avant le prochain battement de cœur
var _battement := 0.0           # 1 juste après un battement, retombe à 0 (pour faire pulser le voile)


func _ready() -> void:
	add_to_group("instinct")   # le héros y lit `direction` pour tourner la tête
	_paleur = ColorRect.new()
	_paleur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paleur.size = get_viewport_rect().size   # (remise à la taille de l'écran à chaque image)
	var matiere := ShaderMaterial.new()
	matiere.shader = load("res://shaders/paleur.gdshader")
	_paleur.material = matiere
	_paleur.visible = false
	add_child(_paleur)


func _process(delta: float) -> void:
	_calculer(delta)
	_battre(delta)
	var seuil := _r("seuil_alerte")
	var paleur := clampf((EtatJoueur.instinct - seuil) / (100.0 - seuil), 0.0, 1.0) * _r("paleur_max")
	_paleur.visible = paleur > 0.0
	_paleur.size = get_viewport_rect().size
	(_paleur.material as ShaderMaterial).set_shader_parameter("force", paleur)
	queue_redraw()


func _r(cle: String) -> float:
	return Reglages.val("instinct", cle)


## Le niveau de l'instinct (fiche docs/fiches/instinct.md) : chaque loup ou ours qui MENACE le héros, à portée,
## donne un niveau visé (plus il est près, plus c'est haut) ; le plus haut l'emporte, et l'instinct le rejoint
## doucement. Juste avant une charge : d'un coup à 100. À l'abri (feu, torche, perché, cabane) : jamais plus de
## abri_max, et pas de saut à 100.
func _calculer(delta: float) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	direction = Vector2.ZERO
	if heros == null or not EtatJoueur.en_vie:
		EtatJoueur.instinct = move_toward(EtatJoueur.instinct, 0.0, _r("descente") * delta)
		return
	var portee := Reglages.difficulte("portee_instinct") * 16.0
	var vise := 0.0
	var saut := false
	var plus_proche := INF
	# Les animaux qui menacent : [position, va-t-il charger ?]
	var menaces: Array = []
	for meute in get_tree().get_nodes_in_group("meutes"):
		if meute.etat in [Meute.Etat.SUIT, Meute.Etat.GRONDE, Meute.Etat.CHARGE, Meute.Etat.RECUL, Meute.Etat.ATTEND]:
			for loup in meute.loups:
				if loup.visible:
					menaces.append([loup.global_position, meute.etat in [Meute.Etat.GRONDE, Meute.Etat.CHARGE]])
	for ours in get_tree().get_nodes_in_group("ours"):
		if ours.visible and ours.etat in [Ours.Etat.DRESSE, Ours.Etat.GROGNE, Ours.Etat.FIXE, Ours.Etat.CHARGE,
				Ours.Etat.COIN, Ours.Etat.REPRISE, Ours.Etat.FEU, Ours.Etat.SECOUE]:
			menaces.append([ours.global_position, ours.etat in [Ours.Etat.CHARGE, Ours.Etat.COIN, Ours.Etat.REPRISE]])
	for menace in menaces:
		var distance: float = heros.global_position.distance_to(menace[0])
		if distance >= portee:
			continue
		vise = maxf(vise, (1.0 - distance / portee) * 100.0)
		if menace[1]:
			saut = true
		if distance < plus_proche:
			plus_proche = distance
			direction = (menace[0] - heros.global_position).normalized()
	if _a_l_abri(heros):
		vise = minf(vise, _r("abri_max"))   # (s'il était plus haut, il redescend doucement)
	elif saut:
		EtatJoueur.instinct = 100.0   # juste avant la charge : d'un coup au maximum
		return
	var vitesse := _r("montee") if vise > EtatJoueur.instinct else _r("descente")
	EtatJoueur.instinct = move_toward(EtatJoueur.instinct, vise, vitesse * delta)


## À l'abri : près d'un feu allumé, torche allumée en main, perché dans l'arbre-refuge, ou dans la cabane.
func _a_l_abri(heros: Heros) -> bool:
	if heros.est_perche() or heros.torche_allumee() or heros.dans_cabane():
		return true
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(heros.global_position):
			return true
	return false


## Battement de cœur à partir du seuil d'alerte : de plus en plus rapide ; une vibration à chaque battement.
func _battre(delta: float) -> void:
	_battement = maxf(_battement - delta * 4.0, 0.0)
	var seuil := _r("seuil_alerte")
	if EtatJoueur.instinct < seuil:
		_prochain_battement = 0.0
		return
	_prochain_battement -= delta
	if _prochain_battement <= 0.0:
		var t := (EtatJoueur.instinct - seuil) / (100.0 - seuil)
		_prochain_battement = lerpf(_r("battement_lent_s"), _r("battement_rapide_s"), t)
		_battement = 1.0
		Parametres.vibrer(40)
		# Le son : de plus en plus fort avec l'instinct (fiche docs/fiches/sons.md).
		Sons.jouer("coeur", lerpf(Reglages.val("sons", "coeur_faible_db") - Reglages.val("sons", "coeur_db"), 0.0, t))


## Le voile : des bandes sombres le long des 4 bords, plus larges du côté du danger.
func _draw() -> void:
	var niveau := EtatJoueur.instinct / 100.0
	if niveau <= 0.01:
		return
	var ecran := get_viewport_rect().size
	var largeur := niveau * _r("voile_max")
	if EtatJoueur.instinct >= 90.0:
		largeur *= 1.0 + 0.25 * _battement   # au maximum, il pulse avec le cœur
	# Épaisseur de chaque bord : ×1,6 du côté du danger, ×0,6 du côté opposé.
	var cotes := {
		"gauche": _facteur(-direction.x), "droite": _facteur(direction.x),
		"haut": _facteur(-direction.y), "bas": _facteur(direction.y),
	}
	for cote in cotes:
		var epaisseur: float = largeur * cotes[cote]
		var bandes := int(epaisseur / BANDE)
		for i in bandes:
			var opacite := 0.75 * niveau * (1.0 - float(i) / bandes)
			var rect: Rect2
			match cote:
				"gauche":
					rect = Rect2(i * BANDE, 0, BANDE, ecran.y)
				"droite":
					rect = Rect2(ecran.x - (i + 1) * BANDE, 0, BANDE, ecran.y)
				"haut":
					rect = Rect2(0, i * BANDE, ecran.x, BANDE)
				"bas":
					rect = Rect2(0, ecran.y - (i + 1) * BANDE, ecran.x, BANDE)
			draw_rect(rect, Color(ENCRE, opacite))


## Combien un bord est épais selon la direction du danger : `vers` = 1 s'il est de ce côté, −1 à l'opposé.
func _facteur(vers: float) -> float:
	if direction == Vector2.ZERO:
		return 1.0
	return 1.0 + 0.6 * maxf(vers, 0.0) - 0.4 * maxf(-vers, 0.0)
