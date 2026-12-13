class_name Lucioles
extends Node2D
## Une nuée de lucioles farouches dans la Gueule (fiche docs/fiches/gueule.md, « Obscurité et lumières ») :
## - 5 à 10 points vert-jaune qui flottent toujours au même endroit et scintillent (3 images par point) ;
## - la nuée éclaire un cercle d'environ 3 cases ;
## - elle s'ÉTEINT (en fondu) quand le héros court, dashe ou frappe (frapper, casser) à moins de 3 cases,
##   et se rallume 5 secondes après qu'il est redevenu calme. On ne les récolte pas.
##
## Les points gardent leur vraie couleur dans le noir : ils sont dessinés « sans ombrage » (unshaded), ni la teinte
## sombre du monde ni les autres lumières ne les touchent.
## L'origine est sur le sol, sous la nuée.

const VERT_LUMIERE := Color("A7B067")
const SABLE := Color("E3CD8B")
const PORTEE_CASES := 3.0      # rayon éclairé
const PEUR_CASES := 3.0        # un geste vif plus près que ça les éteint
const CALME_S := 5.0           # secondes de calme avant de se rallumer (secondes réelles, jeu non mis en pause)
const FONDU_S := 0.6           # durée du fondu pour s'éteindre ou se rallumer
const HAUTEUR := 12.0          # elles flottent à peu près à hauteur de tête

## L'éclat de la nuée, de 0 (éteinte) à 1 (allumée).
var eclat := 1.0
var _calme := CALME_S          # depuis combien de temps le héros est calme près d'elles
var _points: Array[Dictionary] = []   # { "base" : Vector2, "phase" : float, "couleur" : Color }
var _temps := 0.0
var _lumiere: PointLight2D


func _ready() -> void:
	add_to_group("lucioles")
	# Toujours les mêmes points au même endroit (le hasard dépend de la position).
	var hasard := RandomNumberGenerator.new()
	hasard.seed = int(position.x) * 7919 + int(position.y) * 104729
	for i in hasard.randi_range(5, 10):
		var angle := hasard.randf() * TAU
		var distance := sqrt(hasard.randf())
		_points.append({
			"base": Vector2(cos(angle) * 14.0, sin(angle) * 7.0 - HAUTEUR) * distance + Vector2(0, -HAUTEUR * (1.0 - distance)),
			"phase": hasard.randf() * TAU,
			"couleur": VERT_LUMIERE,
		})
	_lumiere = PointLight2D.new()
	_lumiere.texture = FeuDeCamp._texture_halo()
	_lumiere.color = VERT_LUMIERE
	_lumiere.texture_scale = PORTEE_CASES * Zone.CASE * 2.0 / 64.0
	_lumiere.position = Vector2(0, -HAUTEUR)
	add_child(_lumiere)
	var matiere := CanvasItemMaterial.new()
	matiere.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = matiere


func _process(delta: float) -> void:
	_temps += delta
	var heros := get_tree().get_first_node_in_group("heros")
	if heros and heros.geste_vif() and heros.global_position.distance_to(global_position) < PEUR_CASES * Zone.CASE:
		_calme = 0.0
	else:
		_calme += delta
	var cible := 1.0 if _calme >= CALME_S else 0.0
	eclat = move_toward(eclat, cible, delta / FONDU_S)
	_lumiere.energy = 0.8 * eclat
	_lumiere.enabled = eclat > 0.0
	queue_redraw()


func _draw() -> void:
	if eclat <= 0.0:
		return
	for point in _points:
		var phase: float = point.phase
		# Elles dérivent doucement autour de leur place.
		var p: Vector2 = point.base + Vector2(sin(_temps * 0.7 + phase) * 2.0, cos(_temps * 0.9 + phase * 1.3) * 1.5)
		p = p.round()
		var couleur: Color = point.couleur
		# Scintillement : 3 images (faible ; vive, au cœur sable ; vive avec une petite croix de sa couleur).
		match int(_temps * 4.0 + phase * 3.0) % 3:
			0:
				draw_rect(Rect2(p, Vector2.ONE), Color(couleur, 0.6 * eclat))
			1:
				draw_rect(Rect2(p, Vector2.ONE), Color(SABLE, eclat))
			2:
				draw_rect(Rect2(p, Vector2.ONE), Color(SABLE, eclat))
				for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					draw_rect(Rect2(p + d, Vector2.ONE), Color(couleur, 0.7 * eclat))
