class_name Heros
extends CharacterBody2D
## Le héros : déplacement libre en 8 directions, marche et course, animations, cheveux jour/nuit,
## récolte à la main (icône au-dessus de l'objet le plus proche, touche Action, message « +1 pierre »),
## boire au bord de l'eau, affaiblissement quand la faim ou la soif sont basses.
## Fiches : docs/fiches/deplacement_heros.md, docs/fiches/recolte.md, docs/fiches/jauges_survie.md
##
## L'origine du héros (sa position) est à ses PIEDS : c'est ce qui permet de passer
## devant ou derrière les arbres (tri par Y).

## Bruit que fait le héros : les animaux l'entendent de plus ou moins loin.
enum Bruit { IMMOBILE, MARCHE, COURSE }

## Animations : nom → durée d'une image en secondes. Les images viennent de
## assets/sprites/heros/<jour|nuit>/heros_<nom>.png (bandes de cases 16 × 18 ; fiche docs/fiches/jambes_heros.md).
const ANIMATIONS := {
	"repos_bas": 0.5, "repos_haut": 0.5, "repos_cote": 0.5,
	"marche_bas": 0.14, "marche_haut": 0.14, "marche_cote": 0.1,
	"ramasse_bas": 0.5, "ramasse_haut": 0.5, "ramasse_cote": 0.5,
	"course_bas": 0.08, "course_haut": 0.08, "course_cote": 0.08,   # fiche docs/fiches/course_heros.md
	"roulade_bas": 0.07, "roulade_haut": 0.07, "roulade_cote": 0.07, # fiche docs/fiches/roulade.md
	"penche_bas": 0.5, "penche_haut": 0.5, "penche_cote": 0.5,       # fiche docs/fiches/recolte_progressive.md
	"grimpe_haut": 0.15,                                                # fiche docs/fiches/arbre_refuge.md
	"frappe_bas": 0.083, "frappe_haut": 0.083, "frappe_cote": 0.083, # fiche docs/fiches/frappe.md
	"fabrique_bas": 0.15,                                               # fiche docs/fiches/fabrication.md
	"travaille_haut": 0.2,                                              # fiche docs/fiches/etabli.md
	"tombe_bas": 0.1, "tombe_haut": 0.1, "tombe_cote": 0.1,          # fiche docs/fiches/impact.md
}
const PORTEE_RECOLTE := 18.0   # distance (pixels) jusqu'à laquelle on peut ramasser
const DUREE_RAMASSE := 0.3     # le temps de se baisser
# Les fantômes des objets à poser. Gardés ici (preload) : une image chargée juste pour un dessin serait libérée
# aussitôt, et le jeu dessinerait un rectangle blanc à sa place.
const IMAGE_ETABLI := preload("res://assets/sprites/decors/etabli.png")
const IMAGE_FOYER := preload("res://assets/sprites/decors/feu/foyer_eteint.png")
const IMAGE_PLAN := preload("res://assets/sprites/decors/cabane/cabane_plan.png")
const IMAGE_BROCHE := preload("res://assets/sprites/decors/feu/broche.png")
const DUREE_MESSAGE := 1.2
const PAPIER := Color("F9F6EF")
const ABRICOT := Color("F0BE86")
const SABLE := Color("E3CD8B")
const DUREE_POUSSIERE := 0.4      # durée de vie d'une bouffée de poussière (course)
const DUREE_FANTOME := 0.25       # images fantômes du dash
const DUREE_TRAIT := 0.15         # traits de vitesse du dash
const EAU_CLAIRE := Color("3F6663")
const ECUME := Color("8FB0A4")

var bruit := Bruit.IMMOBILE
var regard := "bas"  # "bas", "haut" ou "cote" : la direction affichée
## La zone où se trouve le héros (pour savoir sur quel sol il marche). Donnée par la zone.
var zone: Zone
## Vrai quand le héros marche dans le gué.
var dans_gue := false

var _sprite_jour: AnimatedSprite2D
var _sprite_nuit: AnimatedSprite2D
var _camera: Camera2D
var _eau: Node2D                       # dessine l'eau sur ses pieds et les éclaboussures, dans le gué
var _poussiere: Node2D                 # dessine les bouffées de poussière de la course, derrière le héros
var _bouffees: Array[Dictionary] = []  # { "pos": position dans le monde, "age": secondes, "sens": ±1 }
var _derniere_image := -1              # pour savoir quand la course passe à une nouvelle image
var _image_pas := -1                   # dernière image où un pied a touché le sol (bruit de pas)
# Dash (fiche docs/fiches/dash.md, réglages : section "dash" de reglages.json)
var _dash_reste := 0.0                 # temps restant du dash en cours (0 : pas de dash)
var _dash_direction := Vector2.ZERO
var _dash_recharge := 0.0              # temps avant de pouvoir refaire un dash
var _fantomes: Array[Dictionary] = []  # images fantômes : { "pos", "texture", "flip", "age" }
var _traits: Array[Dictionary] = []    # traits de vitesse : { "pos", "age", "longueur" }
var _prochain_fantome := 0.0
# Roulade (même touche que le dash, mais à l'arrêt ; réglages : section "roulade" de reglages.json)
var _roulade_reste := 0.0              # temps restant de la roulade en cours
var _releve_reste := 0.0               # temps restant pour se relever (il ne bouge pas)
var _roulade_recharge := 0.0
# Frappe (fiche docs/fiches/frappe.md, réglages : section "frappe" de reglages.json)
var _frappe_reste := 0.0               # temps restant du coup en cours (il ne bouge pas)
var _frappe_recharge := 0.0            # temps avant de pouvoir refrapper
var _frappe_faite := false             # le coup a-t-il déjà touché ? (une seule fois par coup)
var _coup_bruyant := false             # le coup a touché un arbre : il s'entend comme une course
var _bande_temps := -1.0               # arc : depuis combien de temps il bande (-1 : il ne bande pas)
var _tir_reste := 0.0                  # arc : il reste immobile un instant après le tir
var _tir_bruit := Bruit.IMMOBILE       # arc : le bruit de ce tir (selon l'arc)
# Récolte progressive (fiche docs/fiches/recolte_progressive.md) : on maintient Action, un cercle se remplit.
var _recolte: Recoltable               # ce qu'il est en train de ramasser (null : rien)
var _recolte_temps := 0.0              # depuis combien de temps il tient Action dessus
# Arbre-refuge (fiche docs/fiches/arbre_refuge.md, réglages : section "refuge" de reglages.json)
var _refuge: ArbreRefuge               # l'arbre où il grimpe, est perché ou redescend (null : au sol)
var _refuge_etape := ""                # "monte", "perche" ou "descend"
var _refuge_reste := 0.0               # temps restant de la montée ou de la descente
# Torche (fiche docs/fiches/torche.md, réglages : section "torche" de reglages.json)
var _torches := {}                     # main → Sprite2D : la torche dessinée dans sa main
var _lumiere_torche: PointLight2D      # le halo de la torche allumée
var _halo_grotte: PointLight2D         # sous terre : un tout petit halo autour de lui, même sans lumière (fiche gueule.md)
# Maintien d'Action sur un feu ou un établi : appui court = interagir() ; appui long (cercle) = _maintien_long.
# Feu allumé : allumer une torche ; feu posé éteint, établi : démonter (fiches torche.md, etabli.md).
var _maintien: Node2D                  # ce sur quoi on tient Action (null : rien)
var _maintien_temps := 0.0
var _maintien_duree := 0.0
var _maintien_long: Callable
# Objet à poser (fiche docs/fiches/etabli.md) : « etabli » ou « feu_de_camp » ("" : rien). Un fantôme le montre.
var _pose_id := ""
var _pose_relachee := false
var _copeaux: Array[Dictionary] = []   # à l'établi : petits copeaux qui sautent { pos, vitesse, age }
# Fabrication à la main (fiche docs/fiches/fabrication.md) : la recette en cours (vide : rien) et son avancement.
var _fabrication: Dictionary = {}
var _fabrication_temps := 0.0
## Où est la main dans l'image du héros (16 × 18), selon la direction et la main ; et si la torche passe
## derrière lui (de profil, la main du fond). « droite » / « gauche » : de profil, tourné vers la droite / gauche.
## Mêmes valeurs que l'aperçu (art/outils/generer_torche.py).
## L'arc (il prend les deux mains) : toujours devant lui, de profil et de face ; caché derrière lui de dos.
const MAINS_ARC := {"bas": [12, false], "haut": [12, true], "droite": [10, false], "gauche": [6, false]}
const MAINS_TORCHE := {
	"bas": {"gauche": [12, false], "droite": [3, false]},
	"haut": {"gauche": [3, false], "droite": [12, false]},
	"droite": {"gauche": [3, true], "droite": [10, false]},
	"gauche": {"gauche": [5, false], "droite": [12, true]},
}
# Instinct (fiche docs/fiches/instinct.md)
var _projection_reste := 0.0           # > 0 : il est projeté (touché par un loup, un ours)
# Touché (fiche docs/fiches/impact.md)
var _sonne_reste := 0.0                # > 0 : sonné (ou à terre) : il ne peut ni bouger ni agir
var _au_sol := false                   # le coup de l'ours l'a fait tomber
var _invuln_reste := 0.0               # > 0 : invulnérable après un coup (pas deux coups d'affilée)
var _avance := Vector2.ZERO            # la caméra s'avance dans la direction du mouvement (sans le tremblement)
var _alerte := 0.0                     # > 0 : le « ! » est affiché au-dessus de la tête (secondes restantes)
var _alerte_armee := true              # le « ! » ne revient qu'après que l'instinct est redescendu
var _gouttes: Array[Dictionary] = []   # éclaboussures : { pos, vitesse, age }
var _prochaine_eclaboussure := 0.0
var _cible: Node2D                     # ce qu'on ramasserait / utiliserait en appuyant sur Action
var _cabane: Cabane                    # la cabane où il est entré (null : dehors). Fiche docs/fiches/cabane.md
# Au feu (fiche docs/fiches/cuisine_soins.md) : ce qu'on peut y faire, et ce qui est choisi.
var _choix_feu: Array = []             # [{ type : « torche », « cuire », « bouillir » ; icone ; entree }] (vide : rien)
var _choix_i := 0
var _feu_choix: Node2D                 # le feu où l'on cuit
var _maintien_suite := false           # la cuisson continue d'elle-même : lâcher Action ne fait pas l'appui court
## Hauteur du cercle quand on tient Action sur soi-même (remplir la gourde à la rivière).
var hauteur := 22.0
var _forme: CollisionShape2D
var _point_eau := Vector2.INF          # point d'eau où l'on boirait (Vector2.INF : pas d'eau à portée)
var _clic_cible: Node2D                # l'objet cliqué ou touché, cible d'Action tant qu'on tient (clic_objets.md)
var _clic_eau := Vector2.INF           # l'eau cliquée ou touchée (Vector2.INF : aucune)
var _ramasse := 0.0                    # temps restant accroupi
var _indications: Node2D               # icône « main » et messages, dessinés par-dessus le monde
var _messages: Array[Dictionary] = []  # { texte, pos, age, couleur }
var _icone_main: Texture2D


func _ready() -> void:
	add_to_group("heros")
	# Collision : un petit rectangle aux pieds seulement.
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(10, 5)
	forme.shape = rectangle
	forme.position = Vector2(0, -2.5)
	add_child(forme)
	_forme = forme
	# Deux sprites superposés : cheveux encre (jour) et brun kraft (nuit).
	# Le sprite de nuit devient opaque peu à peu au crépuscule : les cheveux changent en fondu.
	_sprite_jour = _creer_sprite("jour")
	_sprite_nuit = _creer_sprite("nuit")
	add_child(_sprite_jour)
	add_child(_sprite_nuit)
	# Ajouté après les sprites : il est donc dessiné par-dessus (l'eau cache le bas des jambes).
	_poussiere = Node2D.new()
	_poussiere.show_behind_parent = true   # derrière le sprite du héros, mais devant le sol
	_poussiere.draw.connect(_dessiner_poussiere)
	add_child(_poussiere)
	_eau = Node2D.new()
	_eau.draw.connect(_dessiner_eau)
	add_child(_eau)
	for main in ["gauche", "droite"]:
		var torche := Sprite2D.new()
		torche.centered = false
		torche.visible = false
		add_child(torche)
		_torches[main] = torche
	_lumiere_torche = PointLight2D.new()
	_lumiere_torche.texture = FeuDeCamp._texture_halo()
	_lumiere_torche.color = Color("F0BE86")
	add_child(_lumiere_torche)
	# Sous terre, sans lumière, on voit à peine ses pieds et les murs tout proches (environ 1 case).
	_halo_grotte = PointLight2D.new()
	_halo_grotte.texture = FeuDeCamp._texture_halo()
	_halo_grotte.color = Color("DBC8B0")
	# (taille et force : section "grotte" de reglages.json ; à 1,6 case, il est bien visible sur 1 case)
	_halo_grotte.texture_scale = Reglages.val("grotte", "halo_heros_cases") * 16.0 * 2.0 / 64.0
	_halo_grotte.energy = Reglages.val("grotte", "halo_heros_force")
	_halo_grotte.position = Vector2(0, -6)
	add_child(_halo_grotte)
	# Indications : top_level = position indépendante du héros ; z_index élevé = toujours par-dessus.
	_indications = Node2D.new()
	_indications.top_level = true
	_indications.z_index = 100
	# Ni la nuit ni la grotte ne les assombrissent : messages, icône main et cercle restent lisibles.
	var sans_ombre := CanvasItemMaterial.new()
	sans_ombre.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_indications.material = sans_ombre
	_indications.draw.connect(_dessiner_indications)
	add_child(_indications)
	_icone_main = load("res://assets/interface/main.png")
	EtatJoueur.message.connect(_afficher_message)
	# Caméra lissée, qui regarde un peu devant le héros.
	_camera = Camera2D.new()
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = 6.0
	add_child(_camera)


## Empêche la caméra de montrer ce qui est hors de la carte.
func limiter_camera(taille: Vector2) -> void:
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(taille.x)
	_camera.limit_bottom = int(taille.y)


func _physics_process(delta: float) -> void:
	if not EtatJoueur.en_vie:
		if _cabane:
			sortir_cabane()   # mort de faim ou de soif dans la cabane : il réapparaîtra dehors
		if _refuge:
			_quitter_refuge()
		velocity = Vector2.ZERO
		EtatJoueur.en_course = false
		_sonne_reste = 0.0
		_au_sol = false
		return
	if _cabane:
		# Dans la cabane : il ne bouge pas ; c'est le panneau qui reçoit les touches.
		velocity = Vector2.ZERO
		bruit = Bruit.IMMOBILE
		EtatJoueur.en_course = false
		EtatJoueur.pres_du_feu = false
		_cible = null
		return
	# Invulnérable pendant la roulade, et un instant après un coup reçu.
	_invuln_reste = maxf(_invuln_reste - delta, 0.0)
	EtatJoueur.invulnerable = _roulade_reste > 0.0 or _invuln_reste > 0.0
	if _projection_reste > 0.0 or _sonne_reste > 0.0:
		# Touché : il est projeté, puis sonné (ou à terre) : il ne peut rien faire.
		if _projection_reste > 0.0:
			_projection_reste -= delta
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			_sonne_reste -= delta
			if _sonne_reste <= 0.0:
				_se_remettre()
		if _au_sol:
			_animer_chute()
		bruit = Bruit.MARCHE
		return
	if _refuge:
		_gerer_refuge(delta)
		return
	_dash_recharge = maxf(_dash_recharge - delta, 0.0)
	_roulade_recharge = maxf(_roulade_recharge - delta, 0.0)
	if _roulade_reste > 0.0 or _releve_reste > 0.0 or _peut_rouler():
		if _roulade_reste <= 0.0 and _releve_reste <= 0.0:
			_commencer_roulade()
		_rouler(delta)
		return
	if _dash_reste > 0.0 or _peut_dasher():
		if _dash_reste <= 0.0:
			_commencer_dash()
		_dasher(delta)
		return
	_frappe_recharge = maxf(_frappe_recharge - delta, 0.0)
	var arc := EtatJoueur.arc_tenu()
	if not arc.is_empty() and (_bande_temps >= 0.0 or _tir_reste > 0.0 or _peut_frapper()):
		_utiliser_arc(arc, delta)   # l'arc ne frappe pas : il tire (fiche docs/fiches/arc.md)
		return
	_bande_temps = -1.0
	if _frappe_reste > 0.0 or _peut_frapper():
		if _frappe_reste <= 0.0:
			_commencer_frappe()
		_frapper(delta)
		return
	if _recolte:
		_recolter(delta)
		return
	if _maintien:
		_maintenir(delta)
		return
	if not _fabrication.is_empty():
		_fabriquer(delta)
		return
	if _ramasse > 0.0:
		# Accroupi : on ne bouge pas le temps de ramasser.
		_ramasse -= delta
		velocity = Vector2.ZERO
		bruit = Bruit.IMMOBILE
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play("ramasse_" + regard)
		return
	var entree := Commandes.direction()
	dans_gue = zone != null and zone.lettre(position) == "g"
	# Dans le gué : on ne peut pas courir, et on marche moins vite.
	# Affaibli (faim ou soif basses) : on marche moins vite et on ne peut plus courir.
	var affaibli := EtatJoueur.est_affaibli()
	var court := Input.is_action_pressed("courir") and entree != Vector2.ZERO and not dans_gue and not affaibli
	var marche := Reglages.val("heros", "vitesse_marche")
	if dans_gue:
		marche *= Reglages.val("heros", "facteur_gue")
	if affaibli:
		marche *= Reglages.val("survie", "facteur_marche_affaibli")
	var course := Reglages.val("heros", "vitesse_course")

	# Élan : la vitesse rejoint la vitesse voulue en douceur.
	var cible := entree * (course if court else marche)
	var taux := course / Reglages.val("heros", "temps_acceleration")
	if cible == Vector2.ZERO:
		taux = course / Reglages.val("heros", "temps_arret")
	velocity = velocity.move_toward(cible, taux * delta)
	move_and_slide()

	var bouge := velocity.length() > 4.0
	EtatJoueur.en_course = court and bouge
	if bouge:
		bruit = Bruit.COURSE if court else Bruit.MARCHE
	else:
		bruit = Bruit.IMMOBILE
	_animer(entree, bouge, court)

	EtatJoueur.pres_du_feu = _pres_d_un_feu()
	_cible = _chercher_cible()
	_point_eau = _chercher_eau() if _cible == null else Vector2.INF
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	var sac_prend_l_action: bool = inventaire != null and inventaire.veut_action()   # manger depuis le sac
	if _pose_id != "" and Input.is_action_just_pressed("inventaire"):
		_pose_id = ""   # rouvrir le sac annule la pose
	if _pose_id != "" and EtatJoueur.quantite(_pose_id) == 0:
		_pose_id = ""   # l'objet n'est plus dans le sac (mort, baluchon…)
	if not Input.is_action_pressed("action"):
		_pose_relachee = true
	if Input.is_action_just_pressed("action") and not sac_prend_l_action and _pose_id != "":
		if _pose_relachee:
			_poser()
	elif Input.is_action_just_pressed("action") and not sac_prend_l_action:
		if _cible is ArbreRefuge:
			_commencer_montee(_cible)
		elif _cible is Recoltable and _cible.refus() != "":
			_afficher_message(_cible.refus(), ABRICOT)   # « Il faut un couteau » (dépecer)
		elif _cible is Recoltable:
			_recolte = _cible   # il commence à se baisser ; tant qu'on tient Action, le cercle se remplit
			_recolte_temps = 0.0
		elif _cible is FeuDeCamp and _cible.allume and not _choses_au_feu().is_empty():
			_commencer_au_feu(_cible)   # torche, cuisson, gourde (fiche docs/fiches/cuisine_soins.md)
		elif _cible is FeuDeCamp and _cible.pose and not _cible.allume:
			_commencer_maintien(_cible, 1.0, _cible.demonter)
		elif _cible is Etabli:
			_commencer_maintien(_cible, 1.0, _cible.demonter)
		elif _cible is Cabane:
			# Appui court : déposer, ou entrer ; tenir : construire (hache), démonter (pioche), reprendre le plan.
			var duree: float = _cible.duree_maintien()
			if duree > 0.0:
				_commencer_maintien(_cible, duree, _cible.maintien_fini)
			else:
				_ramasse = DUREE_RAMASSE
				_cible.interagir()
		elif _cible is Piege:
			# Appui court : ramasser, réarmer, appât… (interagir) ; tenir : le reprendre (fiche docs/fiches/pieges.md).
			_commencer_maintien(_cible, Reglages.val("pieges", "reprendre_s"), _cible.maintien_fini)
		elif _cible:
			_ramasse = DUREE_RAMASSE   # on se baisse (allumer le feu, reprendre le baluchon…)
			_cible.call("interagir")
		elif _point_eau != Vector2.INF and EtatJoueur.gourde_a_remplir():
			# Appui court : boire (ou remplir la gourde si on n'a plus soif) ; tenir : remplir la gourde.
			_commencer_maintien(self, Reglages.val("cuisine", "remplir_s"), EtatJoueur.remplir_gourde.bind(eau_propre()))
		elif _point_eau != Vector2.INF:
			_ramasse = DUREE_RAMASSE   # on se baisse pour boire
			EtatJoueur.boire(eau_propre())
		elif EtatJoueur.tient("pelle"):
			_commencer_fosse()

	# La caméra s'avance dans la direction du mouvement.
	var avance := Reglages.val("heros", "avance_camera")
	_avance = _avance.lerp(velocity.normalized() * avance, 2.0 * delta)


func _process(delta: float) -> void:
	_sprite_nuit.modulate.a = Temps.obscurite()
	_camera.offset = _avance + Impact.decalage()   # le tremblement de l'écran s'ajoute (fiche impact.md)
	# Perché : la vue s'élargit doucement (en 0,5 s) ; au sol, elle revient.
	var zoom_cible := 1.0 / Reglages.val("refuge", "zoom") if _refuge_etape == "perche" else 1.0
	_camera.zoom = _camera.zoom.move_toward(Vector2.ONE * zoom_cible, delta / 0.5 * absf(1.0 - 1.0 / Reglages.val("refuge", "zoom")))
	_animer_torches()
	_animer_eclaboussures(delta)
	_animer_poussiere(delta)
	_surveiller_instinct(delta)
	for copeau in _copeaux:
		copeau.age += delta
		copeau.vitesse.y += 90.0 * delta
		copeau.pos += copeau.vitesse * delta
	_copeaux = _copeaux.filter(func(c): return c.age < 0.5)
	for message in _messages:
		message.age += delta
	_messages = _messages.filter(func(m): return m.age < DUREE_MESSAGE)
	_indications.queue_redraw()


## Le plus proche, à portée, de ce avec quoi on peut agir : objets à récolter (groupe « recoltables »)
## et autres (groupe « interactifs » : feux, baluchon). Ce qui est devant le héros passe en premier.
func _chercher_cible() -> Node2D:
	# Un objet (ou l'eau) cliqué : c'est lui, tant qu'on tient le clic (qui tient Action) et qu'il est là.
	if _clic_cible != null or _clic_eau != Vector2.INF:
		if Input.is_action_pressed("action") and (_clic_eau != Vector2.INF or (is_instance_valid(_clic_cible) and _clic_cible.get("disponible"))):
			return _clic_cible   # null pour l'eau : c'est alors _chercher_eau qui la donne
		_clic_cible = null
		_clic_eau = Vector2.INF
	var devant := {"bas": Vector2.DOWN, "haut": Vector2.UP, "cote": Vector2.LEFT if _sprite_jour.flip_h else Vector2.RIGHT}[regard] as Vector2
	var meilleur: Node2D = null
	var meilleur_score := INF
	var candidats := get_tree().get_nodes_in_group("recoltables") + get_tree().get_nodes_in_group("interactifs")
	for noeud in candidats:
		var objet := noeud as Node2D
		if not objet.get("disponible"):
			continue
		var ecart := objet.global_position - global_position
		if ecart.length() > PORTEE_RECOLTE:
			continue
		var score := ecart.length() - 6.0 * ecart.normalized().dot(devant)
		if score < meilleur_score:
			meilleur_score = score
			meilleur = objet
	return meilleur


## Un point d'eau à portée : devant le héros d'abord, puis sur les côtés ; dans le gué, à ses pieds.
func _chercher_eau() -> Vector2:
	if zone == null:
		return Vector2.INF
	if _clic_eau != Vector2.INF:
		return _clic_eau
	if dans_gue:
		return global_position
	var devant := {"bas": Vector2.DOWN, "haut": Vector2.UP, "cote": Vector2.LEFT if _sprite_jour.flip_h else Vector2.RIGHT}[regard] as Vector2
	for direction in [devant, Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]:
		var point: Vector2 = global_position + direction * 10.0
		if zone.lettre(point) in ["~", "n", "o", "g"]:
			return point
	return Vector2.INF


## Clic ou toucher sur le monde (fiche docs/fiches/clic_objets.md) ; `ecran` : la position à l'écran.
## Renvoie « portee » (l'objet, ou l'eau, sera la cible d'Action tant qu'on tient), « loin » (hors de portée)
## ou « rien » (sol vide, ou le héros ne peut rien faire : dans la cabane, perché, en roulade).
func clic_monde(ecran: Vector2) -> String:
	if zone == null or _cabane != null or _refuge != null or _roulade_reste > 0.0:
		return "rien"
	var point := get_viewport().get_canvas_transform().affine_inverse() * ecran
	var objet := _objet_sous(point)
	var eau: bool = objet == null and zone.lettre(point) in ["~", "n", "o", "g"]
	if objet == null and not eau:
		return "rien"
	var vise: Vector2 = objet.global_position if objet else point
	# L'eau se vise au bord : on accepte un peu plus loin (elle est à côté du héros, pas sous ses pieds).
	if vise.distance_to(global_position) > PORTEE_RECOLTE + (8.0 if eau else 0.0):
		return "loin"
	_clic_cible = objet
	_clic_eau = point if eau else Vector2.INF
	var vers := vise - global_position
	if absf(vers.x) > absf(vers.y):   # il se tourne vers ce qu'il a cliqué
		regard = "cote"
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.flip_h = vers.x < 0.0
	elif vers.y != 0.0:
		regard = "bas" if vers.y > 0.0 else "haut"
	return "portee"


func trop_loin() -> void:
	_afficher_message("Trop loin", ABRICOT)


## L'objet dont l'image est sous ce point du monde (le plus proche du héros s'il y en a plusieurs), ou null.
## L'image : une boîte autour du pied, aussi haute que l'icône « main » de l'objet ; la cabane, toute sa façade.
func _objet_sous(point: Vector2) -> Node2D:
	var meilleur: Node2D = null
	for noeud in get_tree().get_nodes_in_group("recoltables") + get_tree().get_nodes_in_group("interactifs"):
		var objet := noeud as Node2D
		if not objet.get("disponible"):
			continue
		var hauteur: float = objet.get("hauteur") if objet.get("hauteur") != null else 12.0
		var boite := Rect2(objet.global_position + Vector2(-10, -hauteur - 8), Vector2(20, hauteur + 12))
		if objet is Cabane:
			boite = Rect2(objet.global_position + Vector2(-26, -62), Vector2(52, 66))
		if boite.has_point(point) and (meilleur == null \
				or objet.global_position.distance_to(global_position) < meilleur.global_position.distance_to(global_position)):
			meilleur = objet
	return meilleur


func _pres_d_un_feu() -> bool:
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.protege(global_position):
			return true
	return false


## Récolte progressive : tant qu'on tient Action sans bouger, le temps avance (penché, puis accroupi).
## Au bout de la durée de la source (objets.json, duree_s), l'objet est ramassé. Lâcher ou bouger : annulé.
func _recolter(delta: float) -> void:
	velocity = Vector2.ZERO
	bruit = Bruit.IMMOBILE
	if not Input.is_action_pressed("action") or Commandes.direction() != Vector2.ZERO or not _recolte.disponible:
		if Commandes.direction() == Vector2.ZERO and _recolte.disponible:
			_afficher_message("Reste appuyé", ABRICOT)   # lâché trop tôt : sans ce mot, rien ne dit qu'il faut tenir
		_annuler_recolte()
		return
	_recolte_temps += delta
	var duree := _duree_recolte()
	var pose := "penche_" if _recolte_temps < duree / 2.0 else "ramasse_"
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play(pose + regard)
	if _recolte_temps >= duree:
		var objet := _recolte
		_recolte = null
		_ramasser(objet)


func _commencer_maintien(cible: Node2D, duree: float, long: Callable) -> void:
	_maintien = cible
	_maintien_temps = 0.0
	_maintien_duree = duree
	_maintien_long = long


## Action tenue sur un feu ou un établi : lâchée avant la durée, c'est un appui court (cible.interagir()) ;
## tenue jusqu'au bout (le cercle se remplit), on fait l'action longue. Bouger : annulé.
func _maintenir(delta: float) -> void:
	velocity = Vector2.ZERO
	bruit = Bruit.IMMOBILE
	# Au feu, avec plusieurs choix : gauche / droite choisissent (haut / bas annulent) ; sinon, bouger annule.
	var bouge := Commandes.direction() != Vector2.ZERO
	if _choix_feu.size() > 1:
		bouge = absf(Commandes.direction().y) > 0.5
		var sens := int(Input.is_action_just_pressed("droite")) - int(Input.is_action_just_pressed("gauche"))
		if sens != 0:
			_choisir_au_feu((_choix_i + sens + _choix_feu.size()) % _choix_feu.size())
	if bouge or not is_instance_valid(_maintien):
		_maintien = null
		_choix_feu = []
		_maintien_suite = false
		return
	if not Input.is_action_pressed("action"):
		_ramasse = DUREE_RAMASSE
		var cible := _maintien
		_maintien = null
		_choix_feu = []
		if _maintien_suite:
			_maintien_suite = false   # on arrête de cuire : ce qui est cuit reste cuit
			return
		cible.interagir()
		return
	_maintien_temps += delta
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play(("ramasse_" if not _choix_feu.is_empty() else "penche_") + regard)
	if _maintien_temps >= _maintien_duree:
		_maintien = null
		_ramasse = DUREE_RAMASSE
		_maintien_suite = false
		_maintien_long.call()


## Appui court à la rivière, avec une gourde à remplir : on boit, ou, si on n'a plus soif, la gourde se remplit.
func interagir() -> void:
	if EtatJoueur.soif >= EtatJoueur.JAUGE_MAX - 1.0:   # (elle baisse un peu à chaque instant)
		EtatJoueur.remplir_gourde(eau_propre())
	else:
		EtatJoueur.boire(eau_propre())


## L'eau devant lui est-elle propre ? Oui sous terre : les bassins de la Gueule sont froids et clairs
## (fiche docs/fiches/gueule.md) ; la rivière, elle, peut rendre malade.
func eau_propre() -> bool:
	return zone != null and zone.sous_terre()


# --- Au feu : torche, cuisson, gourde (fiche docs/fiches/cuisine_soins.md) ----------------------------------------

## Ce qu'on peut faire à un feu allumé avec ce qu'on a : allumer une torche, cuire, faire bouillir la gourde.
func _choses_au_feu() -> Array:
	var liste := []
	if EtatJoueur.peut_allumer_torche():
		liste.append({"type": "torche", "icone": "torche_eteinte"})
	return liste + EtatJoueur.choses_au_feu()


func _commencer_au_feu(feu: Node2D) -> void:
	_feu_choix = feu
	_choix_feu = _choses_au_feu()
	_choisir_au_feu(clampi(_choix_i, 0, _choix_feu.size() - 1))


## Choisit une chose au feu : le cercle repart de zéro, avec la durée de cette chose.
func _choisir_au_feu(i: int) -> void:
	_choix_i = i
	var duree := {"torche": Reglages.val("torche", "allumer_s"), "cuire": Reglages.val("cuisine", "cuire_s"),
		"bouillir": Reglages.val("cuisine", "bouillir_s")}[_choix_feu[i].type] as float
	_commencer_maintien(_feu_choix, duree, _fini_au_feu)


## Le cercle est plein : la torche s'allume, l'eau bout, ou un morceau est cuit ; tant qu'on tient Action et qu'il
## reste du cru, le morceau suivant commence.
func _fini_au_feu() -> void:
	var choix: Dictionary = _choix_feu[_choix_i]
	match choix.type:
		"torche":
			EtatJoueur.allumer_torche()
		"bouillir":
			EtatJoueur.bouillir_gourde()
		"cuire":
			var encore: bool = EtatJoueur.cuire(choix.entree) and Input.is_action_pressed("action") \
				and EtatJoueur.quantite(choix.entree.cru) >= int(choix.entree.nombre) \
				and is_instance_valid(_feu_choix) and _feu_choix.allume
			if encore:
				_ramasse = 0.0
				_choisir_au_feu(_choix_i)
				_maintien_suite = true
				return
	_choix_feu = []


## Les cases de la rangée de choix, au-dessus du feu (en coordonnées du monde).
func _rect_choix(i: int) -> Rect2:
	var centre := _feu_choix.global_position - Vector2(0, float(_feu_choix.get("hauteur")) + 5)
	return Rect2(centre + Vector2(-_choix_feu.size() * 9 + i * 18, -28), Vector2(17, 17))


## Tactile : toucher une case de la rangée la choisit (le doigt sur le bouton Action continue de tenir).
func _input(evenement: InputEvent) -> void:
	if _choix_feu.size() > 1 and _maintien and evenement is InputEventScreenTouch and evenement.pressed:
		var point: Vector2 = get_canvas_transform().affine_inverse() * evenement.position
		for i in _choix_feu.size():
			if _rect_choix(i).has_point(point):
				_choisir_au_feu(i)
				get_viewport().set_input_as_handled()
				return


## Appelée par le sac (bouton « Poser ») : un fantôme de l'objet suit le héros, 1 case devant lui.
func commencer_pose(id: String) -> void:
	_pose_id = id
	_pose_relachee = false   # l'appui qui a fermé le sac ne doit pas poser aussitôt : il faut d'abord lâcher Action


## La case où l'objet serait posé : 1 case devant le héros.
func case_de_pose() -> Vector2i:
	var devant := _direction_regard()
	return zone.case_de(global_position + Vector2(0, -6) + devant * 16.0)


## La pelle en main, Action sur rien : on creuse une fosse à pieux sur la case devant (tenir Action 4 s ; il faut
## 4 bâtons taillés dans le sac). Fiche docs/fiches/pieges.md.
func _commencer_fosse() -> void:
	var batons := int(Reglages.val("pieges", "fosse_batons"))
	if EtatJoueur.quantite("baton_taille") < batons:
		_afficher_message("Une fosse : il faut %d bâtons taillés" % batons, ABRICOT)
		return
	var case := case_de_pose()
	if not Piege.peut_poser(zone, case):
		_afficher_message("Pas ici", ABRICOT)
		return
	var fosse := zone.poser_piege("fosse", case)
	fosse.chantier = true
	_commencer_maintien(fosse, Reglages.val("pieges", "fosse_creuser_s"), fosse.maintien_fini)


## Le plan de cabane : la case de sa porte (le milieu du bord avant), pour que les 3 × 3 cases soient devant le héros.
func case_de_cabane() -> Vector2i:
	var case := case_de_pose()
	match regard:
		"bas":
			return case + Vector2i(0, 2)
		"cote":
			return case + Vector2i(-1 if _sprite_jour.flip_h else 1, 1)
	return case


func _poser() -> void:
	if _pose_id == "plan_cabane":
		var case_cabane := case_de_cabane()
		if is_instance_valid(zone.cabane):
			_afficher_message("Tu as déjà une cabane", ABRICOT)
			return
		if not zone.peut_poser_cabane(case_cabane) or not EtatJoueur.retirer_objet(_pose_id, 1):
			_afficher_message("Pas ici : il faut 3 × 3 cases libres", ABRICOT)
			return
		zone.poser_cabane(case_cabane)
		_afficher_message("Plan de cabane posé", SABLE)
		_pose_id = ""
		_ramasse = DUREE_RAMASSE
		return
	var case := case_de_pose()
	if Piege.est_piege(_pose_id):
		if not Piege.peut_poser(zone, case) or not EtatJoueur.retirer_objet(_pose_id, 1):
			_afficher_message("Pas ici", ABRICOT)
			return
		zone.poser_piege(_pose_id, case)
		_afficher_message("%s posé" % Reglages.objet(_pose_id).get("nom", _pose_id).capitalize(), SABLE)
		_pose_id = ""
		_ramasse = DUREE_RAMASSE
		return
	if not zone.case_libre(case) and not (_pose_id == "feu_de_camp" and zone.plancher_libre(case)):
		_afficher_message("Pas ici", ABRICOT)
		return
	if not EtatJoueur.retirer_objet(_pose_id, 1):
		_pose_id = ""
		return
	zone.poser(_pose_id, case)
	_afficher_message("%s posé" % Reglages.objet(_pose_id).get("nom", _pose_id).capitalize(), SABLE)
	_pose_id = ""
	_ramasse = DUREE_RAMASSE


## Un établi tout près (l'onglet « Établi » du sac n'apparaît qu'à côté d'un établi) ; null sinon.
func etabli_proche() -> Node2D:
	for etabli in get_tree().get_nodes_in_group("etablis"):
		if etabli.global_position.distance_to(global_position) < 28.0:
			return etabli
	return null


## Appelée par le sac (onglet « Fabriquer ») : il s'accroupit et commence la recette.
func commencer_fabrication(recette: Dictionary) -> void:
	if _refuge or not EtatJoueur.peut_fabriquer(recette):
		return
	_annuler_recolte()
	_fabrication = recette
	_fabrication_temps = 0.0
	regard = "haut" if recette.get("etabli", false) else "bas"   # à l'établi : face à lui (de dos pour nous)
	_sprite_jour.flip_h = false
	_sprite_nuit.flip_h = false


## Accroupi, il bricole : la barre se remplit. Bouger annule (frapper, rouler, être touché aussi : _annuler_recolte).
func _fabriquer(delta: float) -> void:
	velocity = Vector2.ZERO
	bruit = Bruit.IMMOBILE
	if Commandes.direction() != Vector2.ZERO:
		_fabrication = {}
		return
	_fabrication_temps += delta
	var a_l_etabli: bool = _fabrication.get("etabli", false)
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("travaille_haut" if a_l_etabli else "fabrique_bas")
	if a_l_etabli and randf() < delta * 3.0:   # un copeau saute de temps en temps
		_copeaux.append({"pos": global_position + Vector2(randf_range(-6, 6), -16), "age": 0.0,
			"vitesse": Vector2(randf_range(-25, 25), randf_range(-35, -15))})
	if _fabrication_temps >= float(_fabrication.duree_s):
		var recette := _fabrication
		_fabrication = {}
		_ramasse = DUREE_RAMASSE
		EtatJoueur.fabriquer(recette)


## Tient-il une torche allumée ? (les loups gardent leurs distances.)
func torche_allumee() -> bool:
	return EtatJoueur.main_torche_allumee() != ""


## Ce qu'il tient dans ses mains (torche, bâton taillé) : placé selon la direction et la main (derrière lui
## de profil pour la main du fond), la flamme qui danse ; le halo la nuit, qui rétrécit et vacille à la fin.
func _animer_torches() -> void:
	var sens: String = regard
	if regard == "cote":
		sens = "gauche" if _sprite_jour.flip_h else "droite"
	var leve := _sprite_jour.position   # suit le sprite (il monte quand il grimpe)
	for main in _torches:
		var torche: Sprite2D = _torches[main]
		var tenu: Dictionary = EtatJoueur.mains[main]
		var dessin: String = Reglages.objet(tenu.get("id", "")).get("tenu", "")   # objets.json : le dessin tenu
		torche.visible = dessin != "" and _refuge_etape != "perche" and _cabane == null
		if not torche.visible:
			continue
		var allumee: bool = tenu.get("allumee", false)
		if dessin == "torche":
			torche.texture = load("res://assets/sprites/objets/torche/torche_%s.png" % ("allumee" if allumee else "eteinte"))
		else:
			if dessin.begins_with("outils/arc") and _bande_temps >= 0.0:
				dessin += "_bande"   # l'arc bandé, la flèche encochée
			torche.texture = load("res://assets/sprites/objets/%s.png" % dessin)
		torche.flip_h = dessin.begins_with("outils/arc") and sens == "gauche"   # l'arc bombe vers l'avant
		torche.hframes = 3 if allumee else 1
		torche.frame = (Time.get_ticks_msec() / 120) % 3 if allumee else 0
		var place: Array = MAINS_ARC[sens] if dessin.begins_with("outils/arc") else MAINS_TORCHE[sens][main]
		var tenu_y := float(Reglages.objet(tenu.get("id", "")).get("tenu_y", 0))
		torche.position = leve + Vector2(int(place[0]) - 11, -19 + tenu_y)
		move_child(torche, 0 if place[1] else get_child_count() - 1)   # derrière ou devant les sprites du héros
	_halo_grotte.enabled = Temps.sous_terre
	var main_allumee := EtatJoueur.main_torche_allumee()
	_lumiere_torche.enabled = main_allumee != "" and _cabane == null
	if main_allumee == "":
		return
	var reste: float = EtatJoueur.mains[main_allumee].reste
	var fin := clampf(reste / Reglages.val("torche", "fin_s"), 0.0, 1.0)   # 1 = vive ; vers 0 = elle va s'éteindre
	var vacille := 0.1 if fin >= 1.0 else 0.35 * randf()
	var halo := float(Reglages.objet(EtatJoueur.mains[main_allumee].id).get("halo_cases", 2.5))
	_lumiere_torche.texture_scale = halo * 16.0 * 2.0 / 64.0 * lerpf(0.5, 1.0, fin)
	_lumiere_torche.energy = Temps.obscurite() * (0.9 - vacille + 0.1 * sin(Time.get_ticks_msec() / 110.0))
	_lumiere_torche.position = (point_vise() - global_position) if _refuge else leve + Vector2(0, -14)


func _duree_recolte() -> float:
	return float(_recolte.gain().get("duree_s", 0.5))


func _annuler_recolte() -> void:
	_recolte = null
	_recolte_temps = 0.0
	_maintien = null
	_fabrication = {}


func _ramasser(objet: Recoltable) -> void:
	var gain := objet.gain()
	if objet.recolter():
		_ramasse = DUREE_RAMASSE
		if not gain.has("donne"):
			return   # plusieurs objets (le dépeçage) : le message vient d'EtatJoueur
		var fiche := Reglages.objet(gain.donne)
		var nom: String = fiche.get("nom", gain.donne) if int(gain.quantite) == 1 else fiche.get("pluriel", gain.donne)
		_afficher_message("+%d %s" % [int(gain.quantite), nom], PAPIER)
	else:
		_afficher_message("Sac plein", ABRICOT)


func _afficher_message(texte: String, couleur: Color) -> void:
	for ancien in _messages:
		ancien.pos.y -= 9.0   # les messages d'avant montent d'une ligne : deux à la suite restent lisibles
	_messages.append({"texte": texte, "pos": global_position + Vector2(0, -20), "age": 0.0, "couleur": couleur})


## Icône « main » qui flotte au-dessus de l'objet à ramasser ; messages qui montent et s'effacent.
func _dessiner_indications() -> void:
	var flotte: float = round(sin(Time.get_ticks_msec() / 250.0))   # petit mouvement de haut en bas
	if _refuge:
		pass   # perché : pas d'icône main
	elif not _fabrication.is_empty():
		# La barre de fabrication au-dessus de sa tête (papier sur fond encre) ; torche : des étincelles.
		var part_fab := clampf(_fabrication_temps / float(_fabrication.duree_s), 0.0, 1.0)
		var coin := (global_position + Vector2(-8, -27)).round()
		_indications.draw_rect(Rect2(coin, Vector2(16, 3)), Color("2A2620", 0.8))
		_indications.draw_rect(Rect2(coin + Vector2(1, 1), Vector2(roundi(14 * part_fab), 1)), PAPIER)
		if Reglages.objet(_fabrication.donne).get("tenu", "") == "torche":
			for i in 3:
				if randf() < 0.5:
					var etincelle := global_position + Vector2(randf_range(-9, 9), randf_range(-7, -1))
					_indications.draw_rect(Rect2(etincelle.round(), Vector2.ONE), ABRICOT if randf() < 0.5 else SABLE)
	elif _maintien:
		if not _choix_feu.is_empty() and is_instance_valid(_feu_choix):
			_dessiner_au_feu()
		var centre_feu := (_maintien.global_position - Vector2(0, float(_maintien.get("hauteur")) + 5)).round()
		if not _choix_feu.is_empty() and _choix_feu[_choix_i].type != "torche":
			centre_feu.y -= 8   # au-dessus du morceau sur la broche
		var part_feu := clampf(_maintien_temps / _maintien_duree, 0.0, 1.0)
		_indications.draw_arc(centre_feu, 4.0, 0.0, TAU, 16, Color(PAPIER, 0.3), 1.0)
		_indications.draw_arc(centre_feu, 4.0, -PI / 2.0, -PI / 2.0 + TAU * part_feu, 16, PAPIER, 1.0)
	elif _recolte:
		# Le cercle de récolte : un fond léger, et l'arc papier qui se remplit (part du haut, sens horaire).
		var centre := (_recolte.global_position - Vector2(0, _recolte.hauteur + 5)).round()
		var part := clampf(_recolte_temps / maxf(_duree_recolte(), 0.01), 0.0, 1.0)   # (une flèche : sans attente)
		_indications.draw_arc(centre, 4.0, 0.0, TAU, 16, Color(PAPIER, 0.3), 1.0)
		_indications.draw_arc(centre, 4.0, -PI / 2.0, -PI / 2.0 + TAU * part, 16, PAPIER, 1.0)
	elif _cible and _ramasse <= 0.0:
		var pos := _cible.global_position - Vector2(4, float(_cible.get("hauteur")) + 9 + flotte)
		_indications.draw_texture(_icone_main, pos.round())
	elif _point_eau != Vector2.INF and _ramasse <= 0.0:
		# Au-dessus de la tête dans le gué ; sinon, poussée un peu plus loin vers l'eau pour ne pas cacher le héros.
		var pos := global_position - Vector2(4, 30 + flotte)
		if _point_eau != global_position:
			pos = _point_eau + (_point_eau - global_position).normalized() * 6.0 - Vector2(4, 12 + flotte)
		_indications.draw_texture(_icone_main, pos.round())
	if _pose_id != "":
		# Le fantôme de l'objet à poser : clair si la place est libre, teinté abricot sinon.
		var case := case_de_pose()
		var libre := zone.case_libre(case) or (_pose_id == "feu_de_camp" and zone.plancher_libre(case))
		var image: Texture2D = IMAGE_ETABLI if _pose_id == "etabli" else IMAGE_FOYER
		var decalage := Vector2(-14, -18) if _pose_id == "etabli" else Vector2(-10, -13)
		if _pose_id == "plan_cabane":
			case = case_de_cabane()
			libre = zone.peut_poser_cabane(case)
			image = IMAGE_PLAN
			decalage = Vector2(-26, -76)   # (l'origine de la cabane est au bas de la case, 2 px sous le pied)
		if Piege.est_piege(_pose_id):
			libre = Piege.peut_poser(zone, case)
			image = load("res://assets/sprites/decors/pieges/%s.png" % ("machoires_ouvertes" if _pose_id == "machoires" else _pose_id + "_arme"))
			decalage = Vector2(-8, 1 - image.get_height())
		var teinte := Color(1, 1, 1, 0.55) if libre else Color(1.0, 0.55, 0.3, 0.55)
		_indications.draw_texture(image, zone.pied_de(case) + decalage, teinte)
	for copeau in _copeaux:
		_indications.draw_rect(Rect2(copeau.pos.round(), Vector2.ONE), copeau.get("couleur", SABLE))
	if _frappe_faite and _frappe_reste > Reglages.val("frappe", "duree") / 3.0:
		# La traînée du coup : un arc papier de 1 px devant lui, le temps de l'image 2.
		var angle := _direction_regard().angle()
		var rayon := EtatJoueur.portee_frappe_cases() * 16.0 * 0.8
		_indications.draw_arc(global_position + Vector2(0, -7), rayon, angle - 1.0, angle + 1.0, 9, PAPIER, 1.0)
	if _alerte > 0.0:   # le « ! » de l'instinct, au-dessus de la tête
		Texte.dessiner(_indications, "!", (point_vise() + Vector2(-1, -20 - flotte)).round(), ABRICOT)
	for message in _messages:
		var avance: float = message.age / DUREE_MESSAGE
		var opacite := clampf((DUREE_MESSAGE - message.age) / 0.4, 0.0, 1.0)
		var largeur := Texte.largeur(message.texte)
		var pos: Vector2 = message.pos + Vector2(-largeur / 2.0, -12.0 * avance)
		Texte.dessiner(_indications, message.texte, pos, Color(message.couleur, opacite))


## Au feu : la broche en travers du feu avec le morceau qui cuit (ou la gourde) ; s'il y a plusieurs choix, la rangée
## d'icônes au-dessus (cadres papier, le choisi bordé d'abricot).
func _dessiner_au_feu() -> void:
	var choix: Dictionary = _choix_feu[_choix_i]
	var feu := _feu_choix.global_position
	if choix.type != "torche":
		_indications.draw_texture(IMAGE_BROCHE, (feu + Vector2(-12, -20)).round())
		_indications.draw_texture_rect(Inventaire.icone_objet(choix.icone), Rect2((feu + Vector2(-4, -23)).round(), Vector2(8, 8)), false)
	if _choix_feu.size() < 2:
		return
	for i in _choix_feu.size():
		var rect := _rect_choix(i)
		rect.position = rect.position.round()
		_indications.draw_rect(rect, PAPIER)
		_indications.draw_rect(Rect2(rect.position + Vector2(0.5, 0.5), rect.size - Vector2.ONE), ABRICOT if i == _choix_i else Color("2A2620"), false, 1.0)
		_indications.draw_texture(Inventaire.icone_objet(_choix_feu[i].icone), rect.position + Vector2(1, 1))


## Dans le gué, à chaque pas, quelques gouttes sautent et retombent.
func _animer_eclaboussures(delta: float) -> void:
	_prochaine_eclaboussure -= delta
	if dans_gue and velocity.length() > 4.0 and _prochaine_eclaboussure <= 0.0:
		_prochaine_eclaboussure = 0.25
		for i in 3:
			_gouttes.append({"pos": Vector2(randf_range(-4, 4), -2), "age": 0.0,
				"vitesse": Vector2(randf_range(-14, 14), randf_range(-28, -16))})
	for goutte in _gouttes:
		goutte.age += delta
		goutte.vitesse.y += 90.0 * delta   # elles retombent
		goutte.pos += goutte.vitesse * delta
	_gouttes = _gouttes.filter(func(g): return g.age < 0.45)
	_eau.queue_redraw()


func _dessiner_eau() -> void:
	if dans_gue:
		# L'eau couvre le bas des jambes, avec une petite ligne d'écume qui ondule.
		_eau.draw_rect(Rect2(-6, -3, 12, 3), EAU_CLAIRE)
		var decalage := int(Time.get_ticks_msec() / 250) % 2
		for x in range(-6, 6):
			if (x + decalage) % 2 == 0:
				_eau.draw_rect(Rect2(x, -3, 1, 1), ECUME)
	for goutte in _gouttes:
		_eau.draw_rect(Rect2(goutte.pos.round(), Vector2(1, 1)), ECUME)


func _animer(entree: Vector2, bouge: bool, court: bool) -> void:
	if entree != Vector2.ZERO:
		# En diagonale, le profil l'emporte.
		if absf(entree.x) >= absf(entree.y):
			regard = "cote"
			_sprite_jour.flip_h = entree.x < 0
			_sprite_nuit.flip_h = entree.x < 0
		elif entree.y > 0:
			regard = "bas"
		else:
			regard = "haut"
	var nom := ("repos_" if not bouge else ("course_" if court else "marche_")) + regard
	for sprite in [_sprite_jour, _sprite_nuit]:
		if sprite.animation != nom:
			sprite.play(nom)
	# Course : une bouffée de poussière à chaque appui (images 0 et 3), derrière le pied.
	var image := _sprite_jour.frame
	if nom.begins_with("course_") and image != _derniere_image and image in [0, 3]:
		var arriere := -velocity.normalized() * 3.0
		_bouffees.append({"pos": global_position + arriere, "age": 0.0, "sens": 1.0 if image == 0 else -1.0})
	_derniere_image = image if nom.begins_with("course_") else -1
	_bruit_de_pas(bouge, court)


## Un bruit de pas chaque fois qu'un pied touche le sol : la 1re image de l'animation et celle du milieu
## (la marche de face a 4 images, de profil 6, la course 6). Fiche docs/fiches/sons.md
## Pas pendant la roulade, perché dans un arbre-refuge, ni dans la cabane.
func _bruit_de_pas(bouge: bool, court: bool) -> void:
	if not bouge or _roulade_reste > 0.0 or _refuge_etape != "" or _cabane != null:
		_image_pas = -1
		return
	var image := _sprite_jour.frame
	var nombre := _sprite_jour.sprite_frames.get_frame_count(_sprite_jour.animation)
	if image != _image_pas and image % (nombre / 2) == 0:
		Sons.jouer("pas_" + surface_sous(), Reglages.val("sons", "pas_course_db") if court else 0.0)
	_image_pas = image


## Le sol sous les pieds, pour le bruit des pas : "pierre" (grotte), "eau" (gué), "terre" (chemin ou berge),
## sinon "herbe". Les berges ne sont pas une lettre de la carte (le sol les peint tout seul) : une case d'eau
## juste à côté suffit.
func surface_sous() -> String:
	if zone == null:
		return "herbe"
	if zone.sous_terre():
		return "pierre"
	if dans_gue:
		return "eau"
	if zone.lettre(global_position) == ":":
		return "terre"
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if zone.lettre(global_position + Vector2(dx, dy) * 16.0) in Sol.EAUX:
				return "terre"
	return "herbe"


## Dash : appui sur la touche EN COURANT (Courir maintenu + déplacement), recharge finie,
## et ni affaibli, ni dans le gué, ni en train de ramasser.
func _peut_dasher() -> bool:
	return Input.is_action_just_pressed("dash") and _en_train_de_courir() \
		and _dash_recharge <= 0.0 and _ramasse <= 0.0 and not dans_gue and not EtatJoueur.est_affaibli()


## Un geste vif, qui fait s'éteindre les lucioles (fiche docs/fiches/gueule.md) : il court (ou dashe), ou il frappe
## (frapper, casser une pierre, couper). Marcher, rouler ou récolter ne les effraie pas.
func geste_vif() -> bool:
	return EtatJoueur.en_course or _dash_reste > 0.0 or _frappe_reste > 0.0


## Course : Courir maintenu et une direction.
func _en_train_de_courir() -> bool:
	return Input.is_action_pressed("courir") and Commandes.direction() != Vector2.ZERO


## Roulade : la même touche en marchant (ou immobile) ; mêmes interdits que le dash.
func _peut_rouler() -> bool:
	return Input.is_action_just_pressed("dash") and not _en_train_de_courir() \
		and _roulade_recharge <= 0.0 and _ramasse <= 0.0 and _dash_reste <= 0.0 \
		and not dans_gue and not EtatJoueur.est_affaibli()


## La direction du regard, en vecteur.
func _direction_regard() -> Vector2:
	return {"bas": Vector2.DOWN, "haut": Vector2.UP, "cote": Vector2.LEFT if _sprite_jour.flip_h else Vector2.RIGHT}[regard]


func _commencer_roulade() -> void:
	_annuler_recolte()
	# En marchant : dans le sens de la marche (il se tourne) ; immobile : là où il regarde.
	var entree := Commandes.direction()
	if entree != Vector2.ZERO:
		_animer(entree, true, false)
	_dash_direction = entree.normalized() if entree != Vector2.ZERO else _direction_regard()
	_roulade_reste = Reglages.val("roulade", "duree")
	_releve_reste = Reglages.val("roulade", "releve")
	_roulade_recharge = Reglages.val("roulade", "recharge") + _roulade_reste + _releve_reste
	EtatJoueur.modifier_jauges(0.0, -Reglages.val("roulade", "cout_faim"), -Reglages.val("roulade", "cout_soif"))
	EtatJoueur.invulnerable = true
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("roulade_" + regard)
	_bouffee_simple()


## Pendant la roulade : il avance à vitesse constante (distance / durée), invulnérable.
## Puis le relevé : la dernière image (il se relève), sans bouger.
func _rouler(delta: float) -> void:
	if _roulade_reste > 0.0:
		velocity = _dash_direction * Reglages.val("roulade", "distance") / Reglages.val("roulade", "duree")
		move_and_slide()
		bruit = Bruit.MARCHE
		_roulade_reste -= delta
		if _roulade_reste <= 0.0:
			EtatJoueur.invulnerable = _invuln_reste > 0.0
			_bouffee_simple()
			for sprite in [_sprite_jour, _sprite_nuit]:
				sprite.pause()
				sprite.frame = 5   # il se relève
		return
	velocity = Vector2.ZERO
	bruit = Bruit.IMMOBILE
	_releve_reste = maxf(_releve_reste - delta, 0.0)


## Frappe : touche Frapper, recharge finie, pas en train de ramasser (la roulade et le dash passent avant).
func _peut_frapper() -> bool:
	return Input.is_action_just_pressed("frapper") and _frappe_recharge <= 0.0 and _ramasse <= 0.0


func _commencer_frappe() -> void:
	_annuler_recolte()
	EtatJoueur.arreter_soin()   # frapper arrête le bandage (fiche docs/fiches/cuisine_soins.md)
	var entree := Commandes.direction()
	if entree != Vector2.ZERO:
		_animer(entree, false, false)   # il se tourne vers où on pousse
	velocity = Vector2.ZERO
	_frappe_reste = Reglages.val("frappe", "duree")
	_frappe_recharge = _frappe_reste + EtatJoueur.recharge_frappe()   # la lance est plus lente
	_frappe_faite = false
	_coup_bruyant = false
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("frappe_" + regard)


## Pendant le coup : il ne bouge pas. Le coup touche une fois, quand le bâton s'abat (image 2 sur 3).
func _frapper(delta: float) -> void:
	velocity = Vector2.ZERO
	bruit = Bruit.COURSE if _coup_bruyant else Bruit.MARCHE   # un coup sur un arbre s'entend de loin
	_frappe_reste -= delta
	if not _frappe_faite and _frappe_reste <= Reglages.val("frappe", "duree") * 2.0 / 3.0:
		_frappe_faite = true
		_toucher()
	if _frappe_reste <= 0.0:
		_frappe_reste = 0.0
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play("repos_" + regard)


## L'arc (fiche docs/fiches/arc.md) : tenir Frapper le bande (il ne marche plus, mais se tourne avec les
## flèches ou le joystick) ; relâcher tire. Sans flèche dans le sac : « Plus de flèches ».
func _utiliser_arc(arc: Dictionary, delta: float) -> void:
	velocity = Vector2.ZERO
	if _tir_reste > 0.0:
		_tir_reste -= delta   # juste après le tir : le bruit du tir (selon l'arc)
		bruit = _tir_bruit
		return
	if _bande_temps < 0.0:
		if EtatJoueur.quantite("fleche") == 0:
			_afficher_message("Plus de flèches", ABRICOT)
			_frappe_recharge = 0.5
			return
		_annuler_recolte()
		_bande_temps = 0.0
	bruit = Bruit.IMMOBILE   # bander ne fait pas de bruit
	var entree := Commandes.direction()
	if entree != Vector2.ZERO:
		_animer(entree, false, false)   # il se tourne sans avancer
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("repos_" + regard)
	_bande_temps += delta
	if not Input.is_action_pressed("frapper"):
		_tirer(arc)


## Le tir : une flèche part du sac. Bandé à fond : la portée et les dégâts de l'arc ; trop tôt : moins.
## L'aide à la visée la dirige vers une bête visible presque dans l'axe.
func _tirer(arc: Dictionary) -> void:
	var a_fond := _bande_temps >= float(arc.bande_s)
	_bande_temps = -1.0
	_tir_reste = Reglages.val("arc", "tir_s")
	_tir_bruit = Bruit.MARCHE if arc.bruit == "marche" else Bruit.IMMOBILE
	_frappe_recharge = _tir_reste
	if not EtatJoueur.retirer_objet("fleche", 1):
		return
	var portee := float(arc.portee_cases) * 16.0 * (1.0 if a_fond else Reglages.val("arc", "trop_tot_portee"))
	var fleche := Fleche.new()
	fleche.zone = zone
	fleche.portee = portee
	fleche.degats = float(arc.degats) if a_fond else Reglages.val("arc", "trop_tot_degats")
	fleche.depuis = global_position
	fleche.sens = _direction_regard()
	var visee := viser(fleche.sens, portee)
	if visee:
		fleche.sens = (visee.global_position - global_position).normalized()
	fleche.position = global_position + fleche.sens * 6.0
	get_parent().add_child(fleche)


## L'aide à la visée : la bête touchable la plus proche, à portée, à moins de 25° de l'axe, et visible (la
## nuit : dans la lumière d'un feu ou tout près).
func viser(sens: Vector2, portee: float) -> Node2D:
	var meilleur: Node2D = null
	for n in get_tree().get_nodes_in_group("frappables"):
		if not Fleche.peut_toucher(n):
			continue
		var vers: Vector2 = n.global_position - global_position
		if vers.length() > portee or vers.length() < 1.0:
			continue
		if absf(sens.angle_to(vers)) > deg_to_rad(Reglages.val("arc", "aide_degres")):
			continue
		if Temps.phase == "nuit" and vers.length() > Reglages.val("arc", "nuit_vue_cases") * 16.0 \
				and not get_tree().get_nodes_in_group("feux").any(func(f): return f.protege(n.global_position)):
			continue
		if meilleur == null or vers.length() < meilleur.global_position.distance_to(global_position):
			meilleur = n
	return meilleur


## Ce que le coup atteint : tout ce qui est dans le groupe « frappables », devant lui (un arc de 140°),
## à portée. Chacun décide de ce qui lui arrive (fonction recevoir_frappe). Ce qui est collé à lui
## (l'oiseau qui pique sur sa tête) est touché quelle que soit la direction.
func _toucher() -> void:
	var portee := EtatJoueur.portee_frappe_cases() * 16.0   # 2 cases avec le bâton taillé
	var touche := false   # la pelle a frappé une souche
	var plus_proche := INF   # distance de la chose la plus proche que le coup atteint
	var refus := ""          # si c'est un rocher sans le bon outil : ce qu'il faut
	var devant := _direction_regard()
	for cible in get_tree().get_nodes_in_group("frappables"):
		var vers: Vector2 = cible.global_position - global_position
		var rayon: float = cible.get("rayon_frappe") if cible.get("rayon_frappe") != null else 4.0
		if vers.length() - rayon > portee:
			continue
		if vers.length() > 12.0 and absf(devant.angle_to(vers)) > deg_to_rad(70):
			continue
		var etait_souche: bool = cible is Arbre and cible.etat in ["souche", "pousse"]
		var frappe_utile: bool = cible.recevoir_frappe()
		var refus_ici: String = cible.refus_frappe() if cible is Rocher and not frappe_utile else ""
		if (frappe_utile or refus_ici != "") and vers.length() < plus_proche:
			plus_proche = vers.length()
			refus = refus_ici
		if frappe_utile:
			Impact.frappe(cible, global_position)   # recul, arrêt sur image, morceaux, son (fiche impact.md)
			if etait_souche and EtatJoueur.tient("pelle"):
				touche = true   # la pelle a servi sur la souche : on ne creuse pas en plus
			# Bruit fort : hache sur un arbre, pioche ou pic sur la pierre ; la pelle sur une souche : bruit moyen.
			if cible is Rocher or (cible is Arbre and cible.etat in ["arbre", "chute"]):
				_coup_bruyant = true
	if not touche and EtatJoueur.tient("pelle"):
		_creuser()
	# Un rocher, sans le bon outil : choc sourd et message. Pas si le coup a touché quelque chose de plus proche, si la
	# pelle creuse, ni quand une bête menace (fiche docs/fiches/pioche_pelle.md).
	elif refus != "" and EtatJoueur.instinct < Reglages.val("instinct", "seuil_alerte"):
		Sons.jouer("pierre", -8.0)
		_afficher_message(refus, ABRICOT)


## La pelle, sans souche frappée : on creuse la case devant (même si le coup secoue un arbre voisin) (fiche docs/fiches/pioche_pelle.md). Des mottes sautent.
func _creuser() -> void:
	var case := case_de_pose()
	if not zone.creuser(case):
		return
	var centre := zone.pied_de(case) - Vector2(0, 5)
	for i in 4:
		_copeaux.append({"pos": centre + Vector2(randf_range(-3, 3), 0), "age": 0.0, "couleur": Color("6E4A38"),
			"vitesse": Vector2(randf_range(-25, 25), randf_range(-35, -15))})


## Perché (ou en train de grimper / de redescendre) : les loups et l'ours ne peuvent pas l'atteindre.
## Dans la cabane (fiche docs/fiches/cabane.md) : ni les loups ni l'ours ne l'atteignent ou ne l'entendent.
func dans_cabane() -> bool:
	return _cabane != null


## Entre dans la cabane : il disparaît (devant la porte), le panneau s'ouvre.
func entrer_cabane(cabane: Cabane) -> void:
	_cabane = cabane
	position = cabane.porte()
	velocity = Vector2.ZERO
	_pose_id = ""
	_maintien = null
	_recolte = null
	regard = "bas"
	_montrer_corps(false)
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	if inventaire and inventaire.ouvert:
		inventaire.ouvert = false
		inventaire.visible = false
	var panneau := get_tree().get_first_node_in_group("panneau_cabane")
	if panneau:
		panneau.ouvrir(cabane)


## Ressort devant la porte.
func sortir_cabane() -> void:
	if _cabane == null:
		return
	position = _cabane.porte()
	_cabane = null
	_montrer_corps(true)
	_ramasse = DUREE_RAMASSE   # l'appui qui l'a fait sortir ne doit pas agir aussitôt dehors
	var panneau := get_tree().get_first_node_in_group("panneau_cabane")
	if panneau:
		panneau.fermer()


func _montrer_corps(oui: bool) -> void:
	_sprite_jour.visible = oui
	_sprite_nuit.visible = oui
	_poussiere.visible = oui
	_eau.visible = oui
	_forme.set_deferred("disabled", not oui)   # les bêtes ne se cognent pas à un héros invisible


func est_perche() -> bool:
	return _refuge != null


## Le point que visent l'oiseau et le « ! » : sa tête, au sol ou dans l'arbre.
func point_vise() -> Vector2:
	if _refuge and _refuge_etape == "perche":
		return _refuge.global_position + ArbreRefuge.SIEGE + Vector2(0, -6)
	return global_position + Vector2(0, -10)


## Grimper : il se place au pied du tronc et monte.
func _commencer_montee(arbre: ArbreRefuge) -> void:
	_annuler_recolte()
	_refuge = arbre
	_refuge_etape = "monte"
	_refuge_reste = Reglages.val("refuge", "montee_s")
	position = arbre.position + Vector2(0, 6)   # juste devant le tronc
	velocity = Vector2.ZERO
	regard = "haut"
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.flip_h = false
		sprite.play("grimpe_haut")


## Monter, rester perché, redescendre. Pendant tout ce temps il ne bouge pas (sa position reste au pied) :
## seul son sprite monte le long du tronc ; perché, il est caché et c'est l'arbre qui le dessine assis.
func _gerer_refuge(delta: float) -> void:
	velocity = Vector2.ZERO
	bruit = Bruit.IMMOBILE
	EtatJoueur.en_course = false
	var hauteur_siege := ArbreRefuge.SIEGE.y - 6.0 + 3.0   # du pied du héros au siège (il est 6 px devant l'arbre)
	match _refuge_etape:
		"monte":
			_refuge_reste -= delta
			var avance := 1.0 - maxf(_refuge_reste, 0.0) / Reglages.val("refuge", "montee_s")
			_placer_sprites(hauteur_siege * avance)
			if _refuge_reste <= 0.0:
				_refuge_etape = "perche"
				_montrer_sprites(false)
				_refuge.montrer_heros(true)
		"perche":
			if Input.is_action_just_pressed("action") or Commandes.direction() != Vector2.ZERO:
				_refuge_etape = "descend"
				_refuge_reste = Reglages.val("refuge", "descente_s")
				_refuge.montrer_heros(false)
				_montrer_sprites(true)
				for sprite in [_sprite_jour, _sprite_nuit]:
					sprite.play("grimpe_haut")
		"descend":
			_refuge_reste -= delta
			_placer_sprites(hauteur_siege * maxf(_refuge_reste, 0.0) / Reglages.val("refuge", "descente_s"))
			if _refuge_reste <= 0.0:
				_quitter_refuge()
	# La caméra se recentre sur lui, en haut de l'arbre.
	var vers := Vector2(0, hauteur_siege) if _refuge_etape == "perche" else Vector2.ZERO
	_avance = _avance.lerp(vers, 4.0 * delta)


func _quitter_refuge() -> void:
	if _refuge:
		_refuge.montrer_heros(false)
	_refuge = null
	_refuge_etape = ""
	_placer_sprites(0.0)
	_montrer_sprites(true)
	regard = "bas"
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("repos_bas")


func _placer_sprites(hauteur: float) -> void:
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.position.y = hauteur


func _montrer_sprites(oui: bool) -> void:
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.visible = oui


## Une petite bouffée de poussière au pied (pas dans l'eau).
func _bouffee_simple() -> void:
	if zone != null and zone.lettre(global_position) in ["~", "n", "o", "g"]:
		return
	_bouffees.append({"pos": global_position, "age": 0.0, "sens": 0.0})


func _commencer_dash() -> void:
	_annuler_recolte()
	var entree := Commandes.direction()
	_dash_direction = entree.normalized()
	_dash_reste = Reglages.val("dash", "duree")
	_dash_recharge = Reglages.val("dash", "recharge") + _dash_reste
	EtatJoueur.modifier_jauges(0.0, -Reglages.val("dash", "cout_faim"), -Reglages.val("dash", "cout_soif"))
	_animer(_dash_direction, true, true)   # pour qu'il se tourne dans le sens du dash
	_grosse_bouffee()
	_prochain_fantome = 0.0


## Pendant le dash : vitesse constante (distance / durée), pose « en l'air » de la course, fantômes et traits.
func _dasher(delta: float) -> void:
	velocity = _dash_direction * Reglages.val("dash", "distance") / Reglages.val("dash", "duree")
	move_and_slide()
	bruit = Bruit.COURSE
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.play("course_" + regard)
		sprite.pause()
		sprite.frame = 2   # l'image « en l'air »
	_prochain_fantome -= delta
	if _prochain_fantome <= 0.0:
		_prochain_fantome = Reglages.val("dash", "duree") / 3.0   # 3 fantômes par dash
		_fantomes.append({"pos": global_position, "age": 0.0, "flip": _sprite_jour.flip_h,
			"texture": _sprite_jour.sprite_frames.get_frame_texture(_sprite_jour.animation, 2)})
	for i in 2:
		var cote := _dash_direction.orthogonal() * randf_range(-6, 6)
		_traits.append({"pos": global_position + cote + Vector2(0, randf_range(-12, -2)), "age": 0.0,
			"longueur": randf_range(4, 9), "direction": _dash_direction})
	_dash_reste -= delta
	if _dash_reste <= 0.0:
		_dash_reste = 0.0
		velocity = _dash_direction * Reglages.val("heros", "vitesse_course") * 0.5
		_grosse_bouffee()
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play()


## Une grosse bouffée de poussière au pied (pas dans l'eau).
func _grosse_bouffee() -> void:
	if zone != null and zone.lettre(global_position) in ["~", "n", "o", "g"]:
		return
	_bouffees.append({"pos": global_position, "age": 0.0, "sens": 0.0, "gros": true})


func _animer_poussiere(delta: float) -> void:
	for bouffee in _bouffees:
		bouffee.age += delta
	_bouffees = _bouffees.filter(func(b): return b.age < DUREE_POUSSIERE)
	for fantome in _fantomes:
		fantome.age += delta
	_fantomes = _fantomes.filter(func(f): return f.age < DUREE_FANTOME)
	for trait_vitesse in _traits:
		trait_vitesse.age += delta
	_traits = _traits.filter(func(t): return t.age < DUREE_TRAIT)
	_poussiere.queue_redraw()


## Derrière le héros : fantômes et traits du dash, puis bouffées de poussière (3 grains, ou 8 pour une grosse)
## qui s'écartent, montent un peu et s'effacent.
func _dessiner_poussiere() -> void:
	for fantome in _fantomes:
		var texture: Texture2D = fantome.texture
		var taille := texture.get_size()
		var coin: Vector2 = (fantome.pos - global_position + Vector2(0, -9) - taille / 2.0).round()
		var largeur := -taille.x if fantome.flip else taille.x   # largeur négative : image retournée
		var cadre := Rect2(coin + (Vector2(taille.x, 0) if fantome.flip else Vector2.ZERO), Vector2(largeur, taille.y))
		_poussiere.draw_texture_rect(texture, cadre, false, Color(PAPIER, 0.55 * (1.0 - fantome.age / DUREE_FANTOME)))
	for trait_vitesse in _traits:
		var debut: Vector2 = trait_vitesse.pos - global_position
		var fin: Vector2 = debut - trait_vitesse.direction * trait_vitesse.longueur
		_poussiere.draw_line(debut.round(), fin.round(), Color(PAPIER, 0.7 * (1.0 - trait_vitesse.age / DUREE_TRAIT)), 1.0)
	for bouffee in _bouffees:
		var t: float = bouffee.age / DUREE_POUSSIERE
		var centre: Vector2 = bouffee.pos - global_position + Vector2(0, -1 - 2.0 * t)
		var couleur := Color(SABLE, 0.8 * (1.0 - t))
		var grains := [Vector2(-1 - 2.0 * t, 0), Vector2(1 + 2.0 * t, 0), Vector2(bouffee.sens * t, -1 - t)]
		if bouffee.get("gros", false):
			grains += [Vector2(-3 - 4.0 * t, -1), Vector2(3 + 4.0 * t, -1), Vector2(-2 - 2.0 * t, -2 - t),
				Vector2(2 + 2.0 * t, -2 - t), Vector2(0, -3 - 2.0 * t)]
		for decalage in grains:
			_poussiere.draw_rect(Rect2((centre + decalage).round(), Vector2.ONE), couleur)


## Touché par un loup ou l'ours (fiche docs/fiches/impact.md) : il perd `degats` de vie,
## recule de `distance` pixels dans `sens`, puis reste sonné un instant. Le coup de l'ours le fait tomber
## (`tombe`) : il est allongé, puis se relève. Ensuite il est invulnérable un instant (pas deux coups d'affilée).
## Renvoie false s'il était invulnérable (le coup ne compte pas).
func recevoir_coup(degats: float, sens: Vector2, distance: float, tombe := false) -> bool:
	if EtatJoueur.invulnerable:
		return false
	EtatJoueur.arreter_soin()
	EtatJoueur.modifier_jauges(-degats)
	if distance > 0.0:
		projeter(sens, distance)
	var reglage: Dictionary = Reglages.donnees.get("impact", {}).get("heros", {})
	if _refuge:
		_sonne_reste = 0.0   # perché : pas sonné, il reste dans l'arbre
		tombe = false
	elif tombe:
		_sonne_reste = reglage.get("au_sol_s", 0.8) + reglage.get("releve_s", 0.15)
	else:
		_sonne_reste = reglage.get("sonne_s", 0.3)
	_au_sol = tombe
	_invuln_reste = _projection_reste + _sonne_reste + reglage.get("invulnerable_s", 0.6)
	EtatJoueur.invulnerable = true
	if tombe:
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play("tombe_" + regard)
			sprite.pause()
			sprite.frame = 0
	Impact.heros_touche(self, tombe)
	return true


## À terre : il se baisse pendant le recul, reste allongé, puis se relève (les 4 images de « tombe »).
func _animer_chute() -> void:
	var releve: float = Reglages.donnees.get("impact", {}).get("heros", {}).get("releve_s", 0.15)
	var image := 0
	if _projection_reste <= 0.0:
		image = 1 if _sonne_reste > releve else 3
	for sprite in [_sprite_jour, _sprite_nuit]:
		sprite.frame = image


## Fin du coup : il reprend la main.
func _se_remettre() -> void:
	_sonne_reste = 0.0
	if _au_sol:
		_au_sol = false
		for sprite in [_sprite_jour, _sprite_nuit]:
			sprite.play("repos_" + regard)


## Il recule de `distance` pixels dans `sens`, en 0,15 s (les obstacles l'arrêtent).
func projeter(sens: Vector2, distance: float) -> void:
	_annuler_recolte()
	_projection_reste = 0.15
	velocity = sens.normalized() * distance / _projection_reste
	_dash_reste = 0.0
	_roulade_reste = 0.0
	_releve_reste = 0.0


## Instinct : un « ! » bref quand il passe le seuil d'alerte (une fois), et la tête tournée vers l'animal à l'arrêt.
func _surveiller_instinct(delta: float) -> void:
	_alerte = maxf(_alerte - delta, 0.0)
	if EtatJoueur.instinct >= Reglages.val("instinct", "seuil_alerte") and _alerte_armee:
		_alerte = 1.0
		_alerte_armee = false
	elif EtatJoueur.instinct < Reglages.val("instinct", "seuil_reset"):
		_alerte_armee = true
	# Immobile et inquiet, il tourne la tête vers l'animal qui le menace (fiche docs/fiches/instinct.md).
	if EtatJoueur.instinct >= Reglages.val("instinct", "seuil_alerte") and velocity.length() < 4.0 \
			and _ramasse <= 0.0 and _dash_reste <= 0.0 and _roulade_reste <= 0.0 and _releve_reste <= 0.0 and _frappe_reste <= 0.0 \
			and _refuge == null:
		var instinct := get_tree().get_first_node_in_group("instinct") as Instinct
		if instinct and instinct.direction != Vector2.ZERO:
			_regarder_vers(instinct.direction)


## Tourne le héros (sans bouger) vers une direction : le profil l'emporte en diagonale, comme en marchant.
func _regarder_vers(vers: Vector2) -> void:
	if absf(vers.x) >= absf(vers.y):
		regard = "cote"
		_sprite_jour.flip_h = vers.x < 0
		_sprite_nuit.flip_h = vers.x < 0
	else:
		regard = "bas" if vers.y > 0 else "haut"
	for sprite in [_sprite_jour, _sprite_nuit]:
		if sprite.animation != "repos_" + regard:
			sprite.play("repos_" + regard)


func _creer_sprite(variante: String) -> AnimatedSprite2D:
	var images := SpriteFrames.new()
	for nom in ANIMATIONS:
		var planche: Texture2D = load("res://assets/sprites/heros/%s/heros_%s.png" % [variante, nom])
		images.add_animation(nom)
		images.set_animation_speed(nom, 1.0 / ANIMATIONS[nom])
		for i in planche.get_width() / 16:
			var case := AtlasTexture.new()
			case.atlas = planche
			case.region = Rect2(i * 16, 0, 16, planche.get_height())
			images.add_frame(nom, case)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = images
	sprite.offset = Vector2(0, -9)  # les pieds (bas de la case de 18 px) sur l'origine
	sprite.play("repos_bas")
	return sprite


## Distance (en pixels) à laquelle les animaux d'une espèce entendent le héros, selon qu'il est
## immobile, qu'il marche ou qu'il court. `espece` = section de reglages.json ("lapin", "oiseaux"…).
## Caché dans des herbes hautes (le cerf le repère moins bien).
func dans_herbes_hautes() -> bool:
	for herbes in get_tree().get_nodes_in_group("herbes_hautes"):
		if herbes.visible and herbes.contient(global_position):
			return true
	return false


func portee_bruit(espece: String) -> float:
	var cle: String = ["alerte_immobile", "alerte_marche", "alerte_course"][bruit]
	return Reglages.val(espece, cle) * 16.0
