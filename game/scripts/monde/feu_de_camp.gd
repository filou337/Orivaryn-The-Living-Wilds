class_name FeuDeCamp
extends StaticBody2D
## Un foyer de pierres, éteint au départ. Action avec 3 bois : il s'allume ; avec 1 bois : on le nourrit.
## Allumé ou nourri, il devient le point de réapparition et la partie est sauvegardée.
## Il brûle 1 jour de jeu, faiblit puis s'éteint. Allumé : lumière la nuit, soin plus rapide et protection
## (les créatures de nuit hostiles, à venir, n'entreront pas dans son cercle).
## Fiche : docs/fiches/feu_de_camp.md — réglages : reglages.json, section "feu".
##
## L'origine est au pied du foyer.

const DUREE_IMAGE := 0.12
const ABRICOT := Color("F0BE86")
const SABLE := Color("E3CD8B")
const GRIS := Color("8A8378")

## Donnée par la zone : sert à sauvegarder la partie.
var zone: Zone
## Nom unique du feu (d'après sa position), pour la sauvegarde.
var identifiant := ""
var allume := false
var combustible := 0.0   # secondes de jeu avant qu'il s'éteigne
## Pour le héros : on peut toujours interagir avec un feu ; hauteur de l'icône « main ».
var disponible := true
var hauteur := 14.0
## Posé par le joueur (fiche docs/fiches/etabli.md) : éteint, on peut le démonter (appui long).
var pose := false

var _foyer: Sprite2D
var _flammes: Sprite2D
var _lumiere: PointLight2D
var _temps := 0.0
var _particules: Array[Dictionary] = []   # étincelles (feu allumé) ou fumée (feu éteint) : { pos, age, vie }
var _prochaine_particule := 0.0
var _crepitement: AudioStreamPlayer2D   # le feu qui crépite (fiche docs/fiches/sons.md)


func _ready() -> void:
	identifiant = "feu@%d,%d" % [position.x, position.y]
	add_to_group("feux")
	add_to_group("interactifs")
	_foyer = Sprite2D.new()
	_foyer.centered = false
	_foyer.offset = Vector2(-10, -13)
	add_child(_foyer)
	_flammes = Sprite2D.new()
	_flammes.hframes = 4
	_flammes.centered = false
	_flammes.offset = Vector2(-6, -21)
	add_child(_flammes)
	_lumiere = PointLight2D.new()
	_lumiere.texture = _texture_halo()
	_lumiere.color = ABRICOT
	_lumiere.position = Vector2(0, -6)
	add_child(_lumiere)
	_crepitement = Sons.lecteur_2d(Reglages.val("sons", "feu_portee_cases"), "feu")
	add_child(_crepitement)
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(14, 6)
	forme.shape = rectangle
	forme.position = Vector2(0, -4)
	add_child(forme)
	_mettre_a_jour_aspect()


func _process(delta: float) -> void:
	if allume:
		combustible -= Temps.delta_jeu
		if combustible <= 0.0:
			combustible = 0.0
			allume = false
			_mettre_a_jour_aspect()
	_temps += delta
	_flammes.frame = int(_temps / DUREE_IMAGE) % 4
	_flammes.texture = load("res://assets/sprites/decors/feu/flammes_%s.png" % ("faible" if _faiblit() else "vif"))
	# Halo : seulement la nuit, qui vacille un peu, et rétrécit quand le feu faiblit.
	_lumiere.enabled = allume
	_lumiere.texture_scale = portee() * 2.0 / 64.0
	_lumiere.energy = Temps.obscurite() * (0.9 + 0.1 * sin(_temps * 9.0))
	_animer_particules(delta)
	_crepiter()
	queue_redraw()


## Allumé : il crépite (moins fort quand il faiblit) ; éteint : silence.
func _crepiter() -> void:
	if not allume:
		_crepitement.stop()
		return
	_crepitement.volume_db = Reglages.val("sons", "feu_db") + (Reglages.val("sons", "feu_faible_db") if _faiblit() else 0.0)
	if not _crepitement.playing:
		_crepitement.play(randf() * 7.0)   # chaque feu à un moment différent de la boucle


## Rayon (en pixels) de la lumière, du soin et de la protection : 0 si le feu est éteint.
func portee() -> float:
	if not allume:
		return 0.0
	var reste := combustible / _duree()
	return lerpf(Reglages.val("feu", "portee_min"), Reglages.val("feu", "portee_max"), reste) * 16.0


## Ce point est-il dans le cercle du feu ? (soin plus rapide ; plus tard : protection contre les créatures)
func protege(point: Vector2) -> bool:
	return allume and point.distance_to(position) < portee()


## Action du héros : allumer (3 bois) ou nourrir (1 bois).
func interagir() -> void:
	if not allume:
		var cout := int(Reglages.val("feu", "cout_allumage"))
		if EtatJoueur.quantite("bois") < cout:
			EtatJoueur.message.emit("Il faut %d bois" % cout, ABRICOT)
			return
		EtatJoueur.retirer_objet("bois", cout)
		allume = true
		combustible = _duree()
		EtatJoueur.message.emit("Feu allumé", SABLE)
	else:
		if combustible > _duree() * 0.95:
			EtatJoueur.message.emit("Le feu est vif", SABLE)
			return
		if not EtatJoueur.retirer_objet("bois", 1):
			EtatJoueur.message.emit("Il faut 1 bois", ABRICOT)
			return
		combustible = minf(combustible + Reglages.val("feu", "bois_ajout_jours") * Temps.duree_jour(), _duree())
		EtatJoueur.message.emit("+1 bois au feu", SABLE)
	_mettre_a_jour_aspect()
	EtatJoueur.dernier_feu = identifiant
	EtatJoueur.zone_feu = zone.nom   # le dernier feu peut être dans la Lisière ou dans la Gueule
	zone.sauvegarder()


## Démonter un feu posé et éteint : 3 pierres (appelée par le héros après un appui long).
func demonter() -> void:
	if not pose or allume:
		return
	if not EtatJoueur.ajouter_objet("pierre", 3):
		EtatJoueur.message.emit("Sac plein", ABRICOT)
		return
	EtatJoueur.message.emit("Feu démonté : +3 pierres", SABLE)
	if EtatJoueur.dernier_feu == identifiant and EtatJoueur.zone_feu == zone.nom:
		EtatJoueur.dernier_feu = ""   # plus de dernier feu : on réapparaîtra au point de départ, dehors
		EtatJoueur.zone_feu = "lisiere"
	zone.retirer_pose(self)


## Pour la sauvegarde.
func etat() -> Dictionary:
	return {"allume": allume, "combustible": combustible}


func restaurer(donnees: Dictionary) -> void:
	allume = donnees.get("allume", false)
	combustible = float(donnees.get("combustible", 0.0))
	_mettre_a_jour_aspect()


## Le temps a passé sans lui (le héros était dans l'autre zone) : il a brûlé d'autant.
func passer_temps(secondes: float) -> void:
	if allume:
		combustible -= secondes
		if combustible <= 0.0:
			combustible = 0.0
			allume = false
		_mettre_a_jour_aspect()


## Combien de temps il brûle, plein. Posé sur le plancher de la cabane, abrité du vent : plus longtemps
## (fiche docs/fiches/cabane.md).
func _duree() -> float:
	var duree := Reglages.val("feu", "duree_jours") * Temps.duree_jour()
	if pose and zone and is_instance_valid(zone.cabane) and zone.cabane.couvre(zone.case_de(position)):
		duree *= Reglages.val("cabane", "feu_sol_facteur")
	return duree


func _faiblit() -> bool:
	return combustible < _duree() * 0.35


func _mettre_a_jour_aspect() -> void:
	_foyer.texture = load("res://assets/sprites/decors/feu/foyer_%s.png" % ("allume" if allume else "eteint"))
	_flammes.visible = allume


## Étincelles qui montent (feu allumé) ou filet de fumée (feu éteint).
func _animer_particules(delta: float) -> void:
	_prochaine_particule -= delta
	if _prochaine_particule <= 0.0:
		_prochaine_particule = randf_range(0.15, 0.4) if allume else randf_range(1.5, 4.0)
		_particules.append({"pos": Vector2(randf_range(-3, 3), -10.0 if allume else -6.0), "age": 0.0,
			"vie": randf_range(0.6, 1.2) if allume else 2.5})
	for particule in _particules:
		particule.age += delta
		particule.pos += Vector2(sin(particule.age * 5.0) * 4.0, -14.0 if allume else -6.0) * delta
	_particules = _particules.filter(func(p): return p.age < p.vie)


func _draw() -> void:
	draw_colored_polygon(Decor.ellipse(Vector2(0, -2), 10, 3), Color("2A2620", 0.3))   # ombre au sol
	for particule in _particules:
		var opacite: float = 1.0 - particule.age / particule.vie
		var couleur := Color(ABRICOT, opacite) if allume else Color(GRIS, 0.6 * opacite)
		draw_rect(Rect2(particule.pos.round(), Vector2.ONE), couleur)


## Texture du halo : un disque blanc qui s'efface vers le bord (la couleur vient de la lumière).
static var _halo: Texture2D


static func _texture_halo() -> Texture2D:
	if _halo == null:
		var degrade := Gradient.new()
		degrade.set_color(0, Color(1, 1, 1, 1))
		degrade.set_color(1, Color(1, 1, 1, 0))
		var texture := GradientTexture2D.new()
		texture.gradient = degrade
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.width = 64
		texture.height = 64
		_halo = texture
	return _halo
