class_name Recoltable
extends Node2D
## À attacher (comme enfant) à tout ce qui se récolte à la main : cailloux, brindilles, roseaux,
## herbes hautes, bûche à champignons. Fiche : docs/fiches/recolte.md — données : game/data/objets.json
##
## Le héros cherche le Recoltable disponible le plus proche (groupe « recoltables ») et appelle recolter().
## Le Recoltable range les objets dans le sac, puis prévient son parent :
##   - parent.quand_recolte()  : l'objet doit disparaître (ou changer d'aspect) ;
##   - parent.quand_repousse() : il réapparaît, après le délai de repousse, si le héros n'est pas à côté.

const DISTANCE_REPOUSSE := 48.0   # le héros doit être au moins à 3 cases pour qu'un objet repousse

## L'identifiant de la source dans objets.json ("caillou", "brindilles", "roseaux"…).
var source := ""
## Hauteur (en pixels, au-dessus du pied) où afficher l'icône « interagir ».
var hauteur := 10.0
var disponible := true

var _repousse_a := 0.0   # moment (Temps.total) où l'objet pourra repousser


func _init(quelle_source := "", quelle_hauteur := 10.0) -> void:
	source = quelle_source
	hauteur = quelle_hauteur


func _ready() -> void:
	add_to_group("recoltables")
	set_process(false)   # rien à surveiller tant que l'objet n'a pas été récolté


## Ce que la récolte donne : {"donne": "pierre", "quantite": 1, ...}
func gain() -> Dictionary:
	return Reglages.source(source)


## Pourquoi on ne peut pas (message affiché au héros), ou "" si on peut. Le dépeçage demande un couteau.
func refus() -> String:
	return ""


## Ramasse : range dans le sac et fait disparaître l'objet. Renvoie false si le sac est plein.
func recolter() -> bool:
	var donnees := gain()
	if not EtatJoueur.ajouter_objet(donnees.donne, int(donnees.quantite)):
		return false
	disponible = false
	_repousse_a = Temps.total + float(donnees.repousse_jours) * Temps.duree_jour()
	get_parent().quand_recolte()
	set_process(true)
	return true


## Vidé sans rien donner au héros (l'ours a mangé les baies) : repousse comme après une cueillette.
func vider() -> void:
	if not disponible:
		return
	disponible = false
	_repousse_a = Temps.total + float(gain().repousse_jours) * Temps.duree_jour()
	get_parent().quand_recolte()
	set_process(true)


## Nom unique (d'après la source et la position), pour la sauvegarde.
func identifiant() -> String:
	return "%s@%d,%d" % [source, global_position.x, global_position.y]


## Pour la sauvegarde : récolté ou non, et quand il repoussera.
func etat() -> Dictionary:
	return {"disponible": disponible, "repousse_a": _repousse_a}


func restaurer(donnees: Dictionary) -> void:
	_repousse_a = float(donnees.get("repousse_a", 0.0))
	if not donnees.get("disponible", true) and disponible:
		disponible = false
		get_parent().quand_recolte()
		set_process(true)


func _process(_delta: float) -> void:
	if Temps.total < _repousse_a:
		return
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.global_position.distance_to(global_position) < DISTANCE_REPOUSSE:
		return   # on ne fait pas réapparaître un objet sous les yeux du joueur
	disponible = true
	get_parent().quand_repousse()
	set_process(false)
