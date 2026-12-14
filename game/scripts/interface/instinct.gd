class_name Instinct
extends Node2D
## L'instinct : une jauge invisible (EtatJoueur.instinct, 0 à 100) qui monte quand Mitis est proche, même cachée.
## Ce nœud la calcule à chaque image et dessine ses signaux : voile sombre sur les bords (plus épais du côté de
## Mitis, qui pulse au maximum), couleurs qui pâlissent ; il fait battre le cœur (vibration sur téléphone).
## Le héros, lui, affiche le « ! » et tourne la tête (heros.gd). Fiche : docs/fiches/instinct.md
## Placé en PREMIER dans le calque de l'interface : il passe sous les jauges et les boutons.

const ENCRE := Color("2A2620")
const BANDE := 2   # le voile est dessiné en bandes de 2 pixels (rendu pixel)

var direction := Vector2.ZERO   # vers la Mitis la plus proche (pour le voile), vide s'il n'y en a pas
var _paleur: ColorRect          # rectangle plein écran avec le shader qui fait pâlir le monde
var _prochain_battement := 0.0  # secondes avant le prochain battement de cœur
var _battement := 0.0           # 1 juste après un battement, retombe à 0 (pour faire pulser le voile)


func _ready() -> void:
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


## Le niveau visé dépend de la distance à la Mitis la plus proche ; l'instinct le rejoint doucement.
func _calculer(delta: float) -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros == null or not EtatJoueur.en_vie:
		EtatJoueur.instinct = move_toward(EtatJoueur.instinct, 0.0, _r("descente") * delta)
		return
	var portee := Reglages.difficulte("portee_instinct") * 16.0
	var vise := 0.0
	var vitesse := _r("montee")
	direction = Vector2.ZERO
	var plus_proche := INF
	var signal_en_cours := false
	for mitis in get_tree().get_nodes_in_group("mitis"):
		if mitis.etat == Mitis.Etat.AILLEURS:
			continue   # elle est dans l'autre zone (la Gueule le jour, dehors la nuit)
		var distance: float = heros.global_position.distance_to(mitis.global_position)
		if mitis.en_signal:
			signal_en_cours = true
		if distance < plus_proche:
			plus_proche = distance
			direction = (mitis.global_position - heros.global_position).normalized()
		if distance < portee:
			vise = maxf(vise, (1.0 - distance / portee) * 100.0)
			if mitis.repere:
				vitesse = _r("montee_repere")
	if plus_proche >= portee and not signal_en_cours:
		direction = Vector2.ZERO
	if signal_en_cours:
		EtatJoueur.instinct = 100.0   # juste avant le bond : d'un coup au maximum, et il y reste
		return
	if vise > EtatJoueur.instinct:
		EtatJoueur.instinct = move_toward(EtatJoueur.instinct, vise, vitesse * delta)
	else:
		EtatJoueur.instinct = move_toward(EtatJoueur.instinct, vise, _r("descente") * delta)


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


## Le voile : des bandes sombres le long des 4 bords, plus larges du côté de Mitis.
func _draw() -> void:
	var niveau := EtatJoueur.instinct / 100.0
	if niveau <= 0.01:
		return
	var ecran := get_viewport_rect().size
	var largeur := niveau * _r("voile_max")
	if EtatJoueur.instinct >= 90.0:
		largeur *= 1.0 + 0.25 * _battement   # au maximum, il pulse avec le cœur
	# Épaisseur de chaque bord : ×1,6 du côté de Mitis, ×0,6 du côté opposé.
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


## Combien un bord est épais selon la direction de Mitis : `vers` = 1 si elle est de ce côté, −1 à l'opposé.
func _facteur(vers: float) -> float:
	if direction == Vector2.ZERO:
		return 1.0
	return 1.0 + 0.6 * maxf(vers, 0.0) - 0.4 * maxf(-vers, 0.0)
