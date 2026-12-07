class_name Fleche
extends Node2D
## Une flèche tirée par le héros (fiche docs/fiches/arc.md). Elle file en ligne droite, par petits pas :
## - une bête touchable sur son chemin : la bête reçoit le coup (avec les dégâts de l'arc), puis la flèche se
##   casse (1 fois sur 3) ou tombe là ;
## - un arbre, un rocher, un mur : elle s'y plante (juste devant) ; l'eau : perdue ;
## - au bout de sa portée : elle tombe et se plante au sol.
## Une flèche qui rate fait un petit bruit là où elle tombe.
## Sa position est le point au sol sous elle (pour la carte et le tri) ; le dessin vole 8 pixels plus haut.
## Réglages : section « arc » de reglages.json.

const IMAGE := preload("res://assets/sprites/objets/fleche_vol.png")
const HAUTEUR := 8.0                    # le dessin vole à hauteur de poitrine
const PAS := 4.0                        # elle avance par pas de 4 pixels (pour ne rien traverser)
const EAU := ["~", "n", "o", "g"]

var sens := Vector2.RIGHT
var portee := 128.0                     # en pixels
var degats := 3.0
var zone: Zone
var depuis := Vector2.ZERO              # d'où elle est partie (le héros) : le sens du recul de la bête
var _parcouru := 0.0


## Peut-elle toucher ce nœud ? Les bêtes visibles ; l'oiseau de Mitis seulement en piqué ; Mitis seulement
## pendant son signal (sinon la flèche passe à côté).
static func peut_toucher(n: Node) -> bool:
	if not n is Node2D or not n.visible:
		return false
	if n is OiseauMitis:
		return n.etat == OiseauMitis.Etat.PIQUE
	if n is Mitis:
		return n.etat == Mitis.Etat.SIGNAL
	return n is Loup or n is Cerf or n is Ours or n is Mouton or n is Lapin


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = IMAGE
	sprite.position = Vector2(0, -HAUTEUR)
	sprite.rotation = sens.angle()   # le dessin pointe à droite : on le tourne dans son sens
	add_child(sprite)


func _physics_process(delta: float) -> void:
	var reste := Reglages.val("arc", "vitesse_cases_s") * 16.0 * delta
	while reste > 0.0:
		var pas := minf(PAS, reste)
		reste -= pas
		position += sens * pas
		_parcouru += pas
		var bete := _bete_touchee()
		if bete:
			_toucher(bete)
			return
		if zone.lettre(position) in EAU:
			queue_free()   # perdue dans l'eau
			return
		if not zone.est_praticable(position):
			_planter(position - sens * PAS)   # dans l'arbre ou le rocher : elle reste juste devant
			return
		if _parcouru >= portee:
			_planter(position)
			return


func _bete_touchee() -> Node2D:
	for n in get_tree().get_nodes_in_group("frappables"):
		if not peut_toucher(n):
			continue
		var rayon: float = n.get("rayon_frappe") if n.get("rayon_frappe") != null else 4.0
		if n.global_position.distance_to(global_position) < rayon + 3.0:
			return n
	return null


## La bête reçoit le coup comme une frappe, mais avec les dégâts de l'arc ; le poids du coup sans arrêt sur
## image ni tremblement (on est loin). Puis la flèche se casse, ou tombe là.
func _toucher(bete: Node2D) -> void:
	EtatJoueur.degats_force = degats
	var touchee: bool = bete.recevoir_frappe()
	EtatJoueur.degats_force = -1.0
	if touchee:
		Impact.frappe(bete, depuis, true)
	if touchee and randf() < Reglages.val("arc", "casse"):
		queue_free()
		return
	_planter(position, touchee)


## Elle se plante là (une flèche à ramasser). Si elle n'a rien touché, son petit bruit : Mitis l'entend comme
## une marche, à cet endroit, et les bêtes proches tournent la tête.
func _planter(point: Vector2, touchee := false) -> void:
	get_parent().add_child(FlechePlantee.nouvelle(point, Temps.total + Reglages.val("arc", "fleche_jours") * Temps.duree_jour()))
	if not touchee:
		Sons.jouer("bois_leger")
		get_tree().call_group("mitis", "entendre_fleche", point)
		for n in get_tree().get_nodes_in_group("frappables"):
			if n is Node2D and n.visible and n.has_method("tourner_vers") \
					and n.global_position.distance_to(point) < Reglages.val("arc", "regard_cases") * 16.0:
				n.tourner_vers(point.x)
	queue_free()
