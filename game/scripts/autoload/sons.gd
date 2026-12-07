extends Node
## Les bruitages du jeu (fiche docs/fiches/impact.md). Sons.jouer("bois") joue un son de la famille « bois » :
## une variante au hasard, une hauteur un peu différente à chaque fois (pour ne pas lasser).
## Les fichiers : game/assets/sons/impact/ (pack Impact Sounds de Kenney, CC0, voir audio/CREDITS.md).
## Le volume vient des paramètres du joueur (« Volume des effets »).

const DOSSIER := "res://assets/sons/impact/"
## Chaque famille : le début du nom des fichiers (suivi de _000, _001, _002).
const FAMILLES := {
	"bois": "impactWood_medium", "bois_leger": "impactWood_light", "pierre": "impactMining",
	"chair": "impactPunch_medium", "chair_fort": "impactPunch_heavy", "feuillage": "impactSoft_medium",
}
const VARIANTES := 3
const LECTEURS := 6   # combien de sons peuvent se jouer en même temps

var _sons := {}             # famille → liste de sons chargés
var _lecteurs: Array[AudioStreamPlayer] = []
var _suivant := 0
var _deja := {}             # famille → n° de l'image où elle a été jouée (un seul son par famille et par image)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for famille in FAMILLES:
		_sons[famille] = []
		for i in VARIANTES:
			_sons[famille].append(load(DOSSIER + "%s_%03d.ogg" % [FAMILLES[famille], i]))
	for i in LECTEURS:
		var lecteur := AudioStreamPlayer.new()
		add_child(lecteur)
		_lecteurs.append(lecteur)


func jouer(famille: String) -> void:
	if not _sons.has(famille):
		return
	var image := Engine.get_process_frames()
	if _deja.get(famille, -1) == image:
		return   # un coup qui touche deux loups : un seul bruit
	_deja[famille] = image
	var volume := float(Parametres.val("volume_effets")) / 100.0
	if volume <= 0.0:
		return
	var lecteur := _lecteurs[_suivant]
	_suivant = (_suivant + 1) % LECTEURS
	var variation := Reglages.val("impact", "variation_hauteur")
	lecteur.stream = _sons[famille].pick_random()
	lecteur.pitch_scale = randf_range(1.0 - variation, 1.0 + variation)
	lecteur.volume_db = Reglages.val("impact", "son_db") + linear_to_db(volume)
	lecteur.play()


## À la fermeture du jeu : on coupe les sons en cours (sinon Godot signale des sons « encore utilisés »).
func _exit_tree() -> void:
	for lecteur in _lecteurs:
		lecteur.stop()
		lecteur.stream = null
