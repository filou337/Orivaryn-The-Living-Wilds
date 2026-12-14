extends Node
## Les paramètres du joueur (commandes tactiles, affichage, vibrations, touches du clavier), gardés dans
## user://parametres.json,
## même après une nouvelle partie. La difficulté, elle, appartient à la partie : elle vit dans EtatJoueur.
## La fenêtre qui les modifie : scripts/interface/fenetre_parametres.gd. Fiche : docs/fiches/parametres.md

signal change   # un paramètre vient de changer : les éléments de l'interface se remettent à jour

const CHEMIN := "user://parametres.json"
## Chaque paramètre et ses valeurs possibles (la première est celle par défaut, sauf indication).
const CHOIX := {
	"gaucher": [false, true],
	"taille_boutons": ["normale", "grande", "petite"],
	"boutons_visibles": ["moyen", "beaucoup", "peu"],
	"tactile_pc": ["auto", "toujours", "jamais"],
	"plein_ecran": [false, true],
	"taille_interface": ["normale", "grande"],
	"horloge": [true, false],
	"vibrations": [true, false],
	"volume_effets": ["100", "75", "50", "25", "0"],   # en %, gardé en texte
	"volume_ambiance": ["100", "75", "50", "25", "0"], # en % : ambiances (et plus tard la musique)
	"tremblement": [true, false],
}

var valeurs := {}


func _ready() -> void:
	for cle in CHOIX:
		valeurs[cle] = CHOIX[cle][0]
	if FileAccess.file_exists(CHEMIN):
		var lu = JSON.parse_string(FileAccess.get_file_as_string(CHEMIN))
		if lu is Dictionary:
			for cle in lu:
				if CHOIX.has(cle) and lu[cle] in CHOIX[cle]:
					valeurs[cle] = lu[cle]
			if lu.get("touches") is Dictionary:
				Commandes.definir(lu.touches)
	_appliquer_plein_ecran()


## F11 : plein écran (sur PC).
func _unhandled_input(evenement: InputEvent) -> void:
	if evenement.is_action_pressed("plein_ecran"):
		modifier("plein_ecran", not valeurs.plein_ecran)


func val(cle: String) -> Variant:
	return valeurs[cle]


## Passe à la valeur suivante (sens = 1) ou précédente (sens = -1) dans la liste des choix.
func suivant(cle: String, sens := 1) -> void:
	var liste: Array = CHOIX[cle]
	modifier(cle, liste[posmod(liste.find(valeurs[cle]) + sens, liste.size())])


func modifier(cle: String, valeur: Variant) -> void:
	valeurs[cle] = valeur
	if cle == "plein_ecran":
		_appliquer_plein_ecran()
	ecrire()


## Écrit les paramètres (et les touches actuelles, qui vivent dans Commandes) dans parametres.json.
func ecrire() -> void:
	var tout := valeurs.duplicate()
	tout["touches"] = Commandes.touches
	var fichier := FileAccess.open(CHEMIN, FileAccess.WRITE)
	if fichier:
		fichier.store_string(JSON.stringify(tout, "\t"))
	change.emit()


## Les petits éléments de l'interface (jauges, horloge, engrenage, bouton sac) : × 1 ou × 2.
func echelle_interface() -> int:
	return 2 if valeurs.taille_interface == "grande" else 1


## Taille des boutons tactiles (courir, action, joystick).
func echelle_boutons() -> float:
	return {"petite": 0.75, "normale": 1.0, "grande": 1.25}[valeurs.taille_boutons]


## Opacité des boutons tactiles (multiplie leur transparence de base).
func opacite_boutons() -> float:
	return {"peu": 0.5, "moyen": 1.0, "beaucoup": 1.7}[valeurs.boutons_visibles]


## Faire vibrer le téléphone (si les vibrations sont activées). Rien ne s'en sert encore : l'instinct le fera.
func vibrer(millisecondes: int) -> void:
	if valeurs.vibrations and est_mobile():
		Input.vibrate_handheld(millisecondes)


static func est_mobile() -> bool:
	return OS.has_feature("mobile")


func _appliquer_plein_ecran() -> void:
	if est_mobile() or DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if valeurs.plein_ecran else DisplayServer.WINDOW_MODE_WINDOWED)
