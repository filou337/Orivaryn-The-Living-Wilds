extends Node
## Tous les sons du jeu (fiches docs/fiches/impact.md et docs/fiches/sons.md).
##
## - Sons.jouer("bois") joue un son court de la famille « bois » : une variante au hasard, une hauteur un peu
##   différente à chaque fois (pour ne pas lasser).
## - Les sons placés DANS le monde (le feu qui crépite, Mitis) : on les entend plus fort en s'approchant. Le feu et
##   Mitis ont leur propre lecteur « 2D » (Sons.lecteur_2d), et Sons.jouer_ici(lecteur, "mitis_cri") y joue un son.
## - Les ambiances (forêt de jour, de nuit, grotte) tournent en boucle et se fondent l'une dans l'autre.
##
## Deux « canaux » (bus audio de Godot) : « Effets » et « Ambiance ». Leur volume vient des Paramètres
## (« Volume des effets », « Volume de l'ambiance ») : un seul réglage pour tous les sons du canal.
## Les fichiers : game/assets/sons/ (pack Kenney CC0, voir audio/CREDITS.md, et sons fabriqués par
## art/outils/generer_sons.py). Les volumes de chaque son : section « sons » de reglages.json.

const DOSSIER := "res://assets/sons/"
## Chaque famille : [début du nom des fichiers, nombre de variantes (_000, _001…), réglage de volume].
## 0 variante : un seul fichier, sans numéro.
const FAMILLES := {
	"bois": ["impact/impactWood_medium", 3, "son_db"], "bois_leger": ["impact/impactWood_light", 3, "son_db"],
	"pierre": ["impact/impactMining", 3, "son_db"], "chair": ["impact/impactPunch_medium", 3, "son_db"],
	"chair_fort": ["impact/impactPunch_heavy", 3, "son_db"], "feuillage": ["impact/impactSoft_medium", 3, "son_db"],
	"pas_herbe": ["pas/footstep_grass", 5, "pas_db"], "pas_terre": ["pas/footstep_carpet", 5, "pas_db"],
	"pas_pierre": ["pas/footstep_concrete", 5, "pas_db"], "pas_eau": ["pas/pas_eau", 3, "pas_db"],
	"coeur": ["coeur", 0, "coeur_db"],
	"mitis_frolement": ["mitis/frolement", 3, "mitis_frolement_db"], "mitis_souffle": ["mitis/souffle", 0, "mitis_db"],
	"mitis_cri": ["mitis/cri", 0, "mitis_db"], "mitis_fuite": ["mitis/fuite", 0, "mitis_db"],
}
const AMBIANCES := ["jour", "nuit", "grotte"]
const LECTEURS := 6   # combien de sons courts peuvent se jouer en même temps

## Faut-il entendre l'ambiance ? Mis à vrai par le menu et la partie (pas pendant les tests de scènes isolées).
var ambiance_active := false
## Combien de fois chaque famille a été jouée (même volume coupé) : sert aux tests.
var compteur := {}

var _sons := {}             # famille → liste de sons chargés
var _lecteurs: Array[AudioStreamPlayer] = []
var _suivant := 0
var _lecteur_pas: AudioStreamPlayer     # les pas ont le leur : ils ne coupent jamais un coup
var _lecteur_coeur: AudioStreamPlayer
var _ambiances := {}        # "jour" / "nuit" / "grotte" → lecteur en boucle
var _poids := {"jour": 0.0, "nuit": 0.0, "grotte": 0.0}   # volume actuel de chaque ambiance (0 à 1)
var _deja := {}             # famille → n° de l'image où elle a été jouée (un seul son par famille et par image)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for canal in ["Effets", "Ambiance"]:
		if AudioServer.get_bus_index(canal) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, canal)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for famille in FAMILLES:
		var debut: String = FAMILLES[famille][0]
		var nombre: int = FAMILLES[famille][1]
		_sons[famille] = []
		if nombre == 0:
			_sons[famille].append(load(DOSSIER + debut + ".ogg"))
		for i in nombre:
			_sons[famille].append(load(DOSSIER + "%s_%03d.ogg" % [debut, i]))
	for i in LECTEURS:
		_lecteurs.append(_nouveau_lecteur())
	_lecteur_pas = _nouveau_lecteur()
	_lecteur_coeur = _nouveau_lecteur()
	for nom in AMBIANCES:
		var lecteur := _nouveau_lecteur("Ambiance")
		lecteur.stream = _en_boucle("ambiance/" + nom)
		_ambiances[nom] = lecteur


func _process(delta: float) -> void:
	_regler_canal("Effets", float(Parametres.val("volume_effets")) / 100.0)
	var ambiance := float(Parametres.val("volume_ambiance")) / 100.0
	if get_tree().paused:
		ambiance *= Reglages.val("sons", "pause_facteur")   # pendant les Paramètres : moitié moins fort
	_regler_canal("Ambiance", ambiance)
	_fondre_ambiances(delta)


## Joue un son court de cette famille. db_en_plus : plus fort (positif) ou moins fort (négatif) que d'habitude.
func jouer(famille: String, db_en_plus := 0.0) -> void:
	if not _sons.has(famille):
		return
	var image := Engine.get_process_frames()
	if _deja.get(famille, -1) == image:
		return   # un coup qui touche deux loups : un seul bruit
	_deja[famille] = image
	var lecteur := _lecteur_pas if famille.begins_with("pas_") else _lecteur_coeur if famille == "coeur" else _lecteurs[_suivant]
	if lecteur == _lecteurs[_suivant]:
		_suivant = (_suivant + 1) % LECTEURS
	_preparer(lecteur, famille, db_en_plus)
	lecteur.play()


## Un lecteur placé dans le monde (à ajouter comme enfant d'un nœud) : on l'entend jusqu'à portee_cases, de plus en
## plus fort en s'approchant. nom_boucle : un son en boucle (« feu », « mitis/sommeil »), ou "" pour des sons courts.
func lecteur_2d(portee_cases: float, nom_boucle := "") -> AudioStreamPlayer2D:
	var lecteur := AudioStreamPlayer2D.new()
	lecteur.bus = "Effets"
	lecteur.max_distance = portee_cases * 16.0
	lecteur.attenuation = 1.0
	if nom_boucle != "":
		lecteur.stream = _en_boucle(nom_boucle)
	return lecteur


## Joue un son court de cette famille dans un lecteur placé dans le monde (voir lecteur_2d).
func jouer_ici(lecteur: AudioStreamPlayer2D, famille: String) -> void:
	_preparer(lecteur, famille, 0.0)
	lecteur.play()


func _preparer(lecteur: Node, famille: String, db_en_plus: float) -> void:
	compteur[famille] = compteur.get(famille, 0) + 1
	var variation := Reglages.val("impact", "variation_hauteur")
	lecteur.stream = _sons[famille].pick_random()
	lecteur.pitch_scale = 1.0 if famille == "coeur" else randf_range(1.0 - variation, 1.0 + variation)
	var reglage: String = FAMILLES[famille][2]
	var base := Reglages.val("impact", "son_db") if reglage == "son_db" else Reglages.val("sons", reglage)
	lecteur.volume_db = base + db_en_plus


func _nouveau_lecteur(canal := "Effets") -> AudioStreamPlayer:
	var lecteur := AudioStreamPlayer.new()
	lecteur.bus = canal
	add_child(lecteur)
	return lecteur


## Un son qui tourne en boucle (une copie : le même fichier pourrait aussi servir sans boucle).
func _en_boucle(nom: String) -> AudioStream:
	var son: AudioStreamOggVorbis = load(DOSSIER + nom + ".ogg").duplicate()
	son.loop = true
	return son


func _regler_canal(canal: String, volume: float) -> void:
	var index := AudioServer.get_bus_index(canal)
	AudioServer.set_bus_mute(index, volume <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))


## Ambiance visée : la grotte sous terre ; dehors, le jour et la nuit selon l'heure (fondus au crépuscule et à
## l'aube). Chaque ambiance rejoint doucement son volume visé (au passage de la grotte : pendant le fondu au noir).
func _fondre_ambiances(delta: float) -> void:
	var nuit := Temps.facteur_nuit
	var vises := {"jour": 0.0, "nuit": 0.0, "grotte": 0.0}
	if ambiance_active:
		if Temps.sous_terre:
			vises.grotte = 1.0
		else:
			vises.jour = 1.0 - nuit
			vises.nuit = nuit
	for nom in AMBIANCES:
		_poids[nom] = move_toward(_poids[nom], vises[nom], delta / Reglages.val("sons", "ambiance_fondu_s"))
		var lecteur: AudioStreamPlayer = _ambiances[nom]
		if _poids[nom] <= 0.0:
			if lecteur.playing:
				lecteur.stop()
			continue
		if not lecteur.playing:
			lecteur.play(randf() * lecteur.stream.get_length())   # on ne reprend pas toujours au même endroit
		lecteur.volume_db = Reglages.val("sons", "ambiance_" + nom + "_db") + linear_to_db(_poids[nom])


## Le volume actuel d'une ambiance (0 à 1) : sert aux tests.
func poids_ambiance(nom: String) -> float:
	return _poids[nom]


## À la fermeture du jeu : on coupe les sons en cours (sinon Godot signale des sons « encore utilisés »).
func _exit_tree() -> void:
	for lecteur in get_children():
		lecteur.stop()
		lecteur.stream = null
