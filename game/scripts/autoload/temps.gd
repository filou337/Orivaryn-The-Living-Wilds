extends Node
## Le cycle jour / nuit. Une journée : jour → crépuscule → nuit → aube → jour…
## Durées dans game/data/reglages.json (section "temps"). Une partie neuve commence à "heure_depart_s"
## (pour les tests : 2 min avant le crépuscule).
## Touche T maintenue : le temps passe beaucoup plus vite (pour tester).

## Secondes écoulées depuis le début de la journée en cours.
var secondes := 0.0
## Secondes de jeu écoulées depuis le début de la partie (sert aux délais de repousse).
var total := 0.0
## Secondes de jeu écoulées pendant cette image (plus grand quand on accélère le temps avec T).
var delta_jeu := 0.0
## "jour", "crepuscule", "nuit" ou "aube".
var phase := "jour"
## 0 = plein jour, 1 = pleine nuit (passe progressivement au crépuscule et à l'aube).
var facteur_nuit := 0.0
## Teinte chaude du crépuscule et de l'aube : 0 = aucune, 1 = au plus fort.
var chaleur := 0.0
## Vrai quand le héros est sous terre (la Gueule) : il y fait toujours sombre. Réglé par la zone.
var sous_terre := false


func _ready() -> void:
	secondes = Reglages.val("temps", "heure_depart_s")


func _process(delta: float) -> void:
	var vitesse := 1.0
	if Input.is_action_pressed("accelerer_temps"):
		vitesse = Reglages.val("temps", "acceleration_debug")
	var jour := Reglages.val("temps", "jour_s")
	var crepuscule := Reglages.val("temps", "crepuscule_s")
	var nuit := Reglages.val("temps", "nuit_s")
	var aube := Reglages.val("temps", "aube_s")
	secondes = fmod(secondes + delta * vitesse, jour + crepuscule + nuit + aube)
	total += delta * vitesse
	delta_jeu = delta * vitesse

	var t := secondes
	if t < jour:
		_regler("jour", 0.0, 0.0)
		return
	t -= jour
	if t < crepuscule:
		var p := t / crepuscule  # avancement du crépuscule, de 0 à 1
		_regler("crepuscule", p, sin(p * PI))
		return
	t -= crepuscule
	if t < nuit:
		_regler("nuit", 1.0, 0.0)
		return
	t -= nuit
	var p := t / aube
	_regler("aube", 1.0 - p, sin(p * PI))


## Durée d'une journée complète, en secondes (jour + crépuscule + nuit + aube).
func duree_jour() -> float:
	return Reglages.val("temps", "jour_s") + Reglages.val("temps", "crepuscule_s") \
		+ Reglages.val("temps", "nuit_s") + Reglages.val("temps", "aube_s")


## Combien il fait sombre là où est le héros : comme facteur_nuit dehors, toujours 1 sous terre.
## Sert aux lumières (feu, torche) et aux cheveux de nuit du héros.
func obscurite() -> float:
	return 1.0 if sous_terre else facteur_nuit


func est_nuit() -> bool:
	return facteur_nuit > 0.5


func _regler(nouvelle_phase: String, nuit: float, chaud: float) -> void:
	phase = nouvelle_phase
	facteur_nuit = nuit
	chaleur = chaud
