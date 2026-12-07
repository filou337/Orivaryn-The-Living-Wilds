class_name Piege
extends Node2D
## Un piège posé au sol (fiche docs/fiches/pieges.md) : « collet », « assommoir », « fosse » ou « machoires ».
## - collet, assommoir : chaque nuit, près d'un coin à lapins, une chance d'en prendre un (on le ramasse : 1 viande
##   crue) ; loups et ours les évitent, mais la nuit ils mangent le lapin pris ; mouton ou cerf qui passe
##   déclenche l'assommoir ;
## - fosse, mâchoires : une bête (loup, cerf, ours ; un lapin dans les mâchoires) qui passe dessus est prise et
##   retenue ; un appât (viande crue) attire loups et ours la nuit. Le héros qui court tombe dans la fosse.
## Action (appui court) : ramasser, réarmer, poser l'appât, remettre les pieux. Tenir Action 1 s : le reprendre.
## Posé dans la couche du sol de la zone (sous tout le reste). Réglages : section « pieges » de reglages.json.

const IMAGES := "res://assets/sprites/decors/pieges/%s.png"
const APPAT := preload("res://assets/sprites/decors/pieges/appat.png")

var id := "collet"
var zone: Zone
var declenche := false       # assommoir tombé, fosse aux pieux cassés, mâchoires fermées
var prise := ""              # « lapin » : un lapin pris, à ramasser
var appat := false           # une viande crue posée dessus (fosse, mâchoires)
var usure := 0               # mâchoires : prises déjà faites
var chantier := false        # la fosse en train d'être creusée (le héros tient Action)
var hauteur := 8.0           # l'icône « main » au-dessus
var _prise_a := -1.0         # cette nuit, quand le lapin sera pris (-1 : pas cette nuit)
var _nuit_vue := false
var _bete: Node2D            # la bête retenue (null : aucune)
var _retenue := 0.0          # temps restant de la retenue
var _depuis_prise := 0.0     # depuis combien de temps elle est retenue
var _prochaine_morsure := 0.0
var _sprite: Sprite2D
var _appat: Sprite2D

var disponible: bool:        # le héros peut le viser avec Action (pas pendant qu'on creuse la fosse)
	get:
		return not chantier


static func est_piege(quel_id: String) -> bool:
	return quel_id == "fosse" or Reglages.objet(quel_id).get("piege", false)


## Peut-on poser un piège sur cette case ? Une case libre, pas sur un chemin, pas près de l'enclos.
static func peut_poser(quelle_zone: Zone, case: Vector2i) -> bool:
	var pied := quelle_zone.pied_de(case)
	if not quelle_zone.case_libre(case) or quelle_zone.lettre(pied) == ":":
		return false
	for troupeau in quelle_zone.get_tree().get_nodes_in_group("troupeaux"):
		if troupeau.enclos().distance_to(pied) < 3 * 16:
			return false
	return true


static func nouveau(quelle_zone: Zone, quel_id: String, point: Vector2) -> Piege:
	var piege := Piege.new()
	piege.zone = quelle_zone
	piege.id = quel_id
	piege.position = point
	return piege


## Le piège qui porte un appât, le plus proche de ce point, à moins de `cases` cases ; la nuit seulement.
static func appat_proche(depuis_noeud: Node2D) -> Piege:
	if Temps.phase != "nuit":
		return null
	var meilleur: Piege = null
	for p in depuis_noeud.get_tree().get_nodes_in_group("pieges"):
		var d: float = p.global_position.distance_to(depuis_noeud.global_position)
		if p.appat and not p.declenche and p._bete == null and d < Reglages.val("pieges", "appat_cases") * 16.0:
			if meilleur == null or d < meilleur.global_position.distance_to(depuis_noeud.global_position):
				meilleur = p
	return meilleur


func _r(cle: String) -> float:
	return Reglages.val("pieges", cle)


func _ready() -> void:
	add_to_group("pieges")
	add_to_group("interactifs")
	process_priority = 100   # après les bêtes : la bête retenue reste bien sur le piège
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_appat = Sprite2D.new()
	_appat.texture = APPAT
	_appat.position = Vector2(0, -4)
	add_child(_appat)
	_montrer()


## L'image selon l'état (dessins de art/outils/generer_pieges.py), posée sur ses pieds.
func _montrer() -> void:
	var nom := ""
	match id:
		"collet":
			nom = "collet_pris" if prise != "" else "collet_arme"
		"assommoir":
			nom = "assommoir_pris" if prise != "" else ("assommoir_tombe" if declenche else "assommoir_arme")
		"fosse":
			nom = "fosse_cassee" if declenche else "fosse_armee"
		_:
			nom = "machoires_fermees" if declenche or _bete else "machoires_ouvertes"
	_sprite.texture = load(IMAGES % nom)
	_sprite.offset = Vector2(0, -_sprite.texture.get_height() / 2.0 + 1.0)
	_sprite.visible = not chantier
	_appat.visible = appat


func _simple() -> bool:
	return id == "collet" or id == "assommoir"


func _process(delta: float) -> void:
	if chantier:
		var heros := get_tree().get_first_node_in_group("heros")
		if heros == null or heros.get("_maintien") != self:
			queue_free()   # il a lâché ou bougé : pas de fosse
		return
	if _simple():
		_nuit_des_lapins()
		_voler_la_prise()
		_declencher_l_assommoir()
	else:
		if _bete:
			_retenir(delta)
		elif not declenche:
			_prendre_une_bete()
	if id == "fosse":
		_fosse_et_heros()


## Collet, assommoir : à la tombée de la nuit, près d'un coin à lapins, une chance d'en prendre un, à un moment
## de la nuit.
func _nuit_des_lapins() -> void:
	var nuit := Temps.phase == "nuit"
	if nuit and not _nuit_vue:
		_nuit_vue = true
		if not declenche and prise == "" and _lapins_proches() and randf() < _r("lapin_chance"):
			_prise_a = Temps.total + randf_range(0.1, 0.8) * Reglages.val("temps", "nuit_s")
	elif not nuit:
		_nuit_vue = false
	if _prise_a >= 0.0 and Temps.total >= _prise_a:
		_prise_a = -1.0
		if not declenche and prise == "":
			prise = "lapin"
			declenche = id == "assommoir"
			_clac()
			_montrer()


func _lapins_proches() -> bool:
	for n in get_tree().get_nodes_in_group("frappables"):
		if n is Lapin and n.maison().distance_to(global_position) < _r("lapin_cases") * 16.0:
			return true
	return false


## La nuit, un loup ou l'ours tout près mange le lapin pris (le piège reste armé).
func _voler_la_prise() -> void:
	if prise == "" or Temps.phase != "nuit":
		return
	for n in get_tree().get_nodes_in_group("frappables"):
		if (n is Loup or n is Ours) and n.visible and n.global_position.distance_to(global_position) < _r("vol_cases") * 16.0:
			prise = ""
			declenche = false
			_montrer()
			return


## Un mouton ou un cerf qui passe sur l'assommoir armé le fait tomber, sans mal.
func _declencher_l_assommoir() -> void:
	if id != "assommoir" or declenche or prise != "":
		return
	for n in get_tree().get_nodes_in_group("frappables"):
		if (n is Mouton or n is Cerf) and n.visible and n.global_position.distance_to(global_position) < _r("prise_px"):
			declenche = true
			_clac()
			_montrer()
			return


## Fosse, mâchoires armées : la bête qui passe dessus est prise (Mitis et les moutons, jamais).
func _prendre_une_bete() -> void:
	for n in get_tree().get_nodes_in_group("frappables"):
		var bonne: bool = n is Loup or n is Cerf or n is Ours or (n is Lapin and id == "machoires")
		if not bonne or not n.visible or n.global_position.distance_to(global_position) > _r("prise_px"):
			continue
		appat = false   # mangé
		declenche = true
		_clac()
		if n is Lapin:
			n.etre_pris()
			prise = "lapin"
			_montrer()
			return
		_bete = n
		_retenue = _r("fosse_retenue_s") if id == "fosse" else _r("machoires_retenue_s")
		_depuis_prise = 0.0
		_prochaine_morsure = 1.0
		n.retenu = true
		n.etre_pris()
		if id == "fosse":
			_blesser(_r("fosse_degats"))
		else:
			usure += 1
		_montrer()
		return


## La bête retenue : elle reste sur le piège et se débat (tremble) ; les mâchoires mordent chaque seconde ; l'ours
## les casse au bout de 3 s. À la fin, elle est libérée (elle fuit, l'ours charge).
func _retenir(delta: float) -> void:
	if not is_instance_valid(_bete) or not _bete.visible:
		_finir_retenue()   # tuée (son corps est là) ou partie
		return
	_retenue -= delta
	_depuis_prise += delta
	_bete.global_position = global_position + Vector2(randi_range(-1, 1) if fmod(_depuis_prise, 0.2) < 0.1 else 0, 0)
	if id == "machoires":
		_prochaine_morsure -= delta
		if _prochaine_morsure <= 0.0:
			_prochaine_morsure = 1.0
			_blesser(_r("machoires_degats_s"))
			if not is_instance_valid(_bete):
				_finir_retenue()
				return
		if _bete is Ours and _depuis_prise >= _r("machoires_ours_s"):
			_finir_retenue()
			_casser()
			return
	if _retenue <= 0.0:
		_finir_retenue()


## Le piège blesse la bête comme un coup du héros (avec les dégâts du piège, sans surprise : elle est retenue).
func _blesser(degats: float) -> void:
	EtatJoueur.degats_force = degats
	_bete.recevoir_frappe()
	EtatJoueur.degats_force = -1.0
	if is_instance_valid(_bete):
		Impact.flasher(_bete, 0.08)


func _finir_retenue() -> void:
	var bete := _bete
	_bete = null
	if is_instance_valid(bete):
		bete.retenu = false
		bete.etre_libere()
	if id == "machoires" and usure >= int(_r("machoires_usure")):
		_casser()
		return
	_montrer()


func _casser() -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.global_position.distance_to(global_position) < _r("clac_cases") * 16.0:
		EtatJoueur.message.emit("Les mâchoires sont cassées", Color("F0BE86"))
	queue_free()


## Le « clac » : on l'entend de près.
func _clac() -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.global_position.distance_to(global_position) < _r("clac_cases") * 16.0:
		Sons.jouer("bois")


## La fosse et le héros : en marchant, il la contourne ; en courant, il tombe dedans et en ressort.
func _fosse_et_heros() -> void:
	var heros := get_tree().get_first_node_in_group("heros") as Heros
	if heros == null or heros.est_perche() or heros.dans_cabane():
		return
	var centre := global_position + Vector2(0, -4)
	var ecart := heros.global_position - centre
	if ecart.length() >= 7.0:
		return
	var sens := ecart.normalized() if ecart.length() > 0.5 else Vector2.DOWN
	if EtatJoueur.en_course:
		heros.recevoir_coup(_r("chute_degats"), Vector2.ZERO, 0.0, true)
	heros.global_position = centre + sens * 7.0


## Action, appui court : ramasser le lapin, réarmer, poser l'appât, remettre des pieux.
func interagir() -> void:
	if chantier:
		queue_free()   # lâché trop tôt : pas de fosse
		return
	if _bete:
		return
	if prise == "lapin":
		if not EtatJoueur.ajouter_objet("viande_crue"):
			EtatJoueur.message.emit("Sac plein", Color("F0BE86"))
			return
		EtatJoueur.message.emit("+1 viande crue", Color("F9F6EF"))
		prise = ""
		declenche = false
	elif declenche and id == "fosse":
		var batons := int(_r("fosse_batons"))
		if not EtatJoueur.retirer_objet("baton_taille", batons):
			EtatJoueur.message.emit("Il faut %d bâtons taillés" % batons, Color("F0BE86"))
			return
		declenche = false
		EtatJoueur.message.emit("Pieux remis", Color("E3CD8B"))
	elif declenche:
		declenche = false
		EtatJoueur.message.emit("Piège réarmé", Color("E3CD8B"))
	elif not _simple() and not appat and EtatJoueur.retirer_objet("viande_crue", 1):
		appat = true
		EtatJoueur.message.emit("Appât posé", Color("E3CD8B"))
	else:
		EtatJoueur.message.emit("Tenir Action pour le reprendre", Color("B3AC9E"))
	_montrer()


## Tenir Action : la fosse en chantier est creusée ; sinon le piège revient au sac (la fosse : ses bâtons s'ils
## sont intacts, et le trou est rebouché ; l'appât et la prise reviennent aussi).
func maintien_fini() -> void:
	if chantier:
		if not EtatJoueur.retirer_objet("baton_taille", int(_r("fosse_batons"))):
			queue_free()
			return
		chantier = false
		EtatJoueur.message.emit("Fosse à pieux creusée", Color("E3CD8B"))
		_montrer()
		return
	if _bete:
		return
	var rendu := {}
	if id == "fosse":
		if not declenche:
			rendu["baton_taille"] = int(_r("fosse_batons"))
	else:
		rendu[id] = 1
	if appat or prise == "lapin":
		rendu["viande_crue"] = int(appat) + int(prise == "lapin")
	EtatJoueur.donner_ou_deposer(rendu, global_position, get_parent())
	queue_free()


## Pour la sauvegarde.
func etat() -> Dictionary:
	return {"id": id, "x": position.x, "y": position.y, "declenche": declenche, "prise": prise, "appat": appat,
		"usure": usure}


static func depuis(quelle_zone: Zone, donnees: Dictionary) -> Piege:
	var piege := nouveau(quelle_zone, String(donnees.get("id", "collet")),
		Vector2(float(donnees.get("x", 0.0)), float(donnees.get("y", 0.0))))
	piege.declenche = bool(donnees.get("declenche", false))
	piege.prise = String(donnees.get("prise", ""))
	piege.appat = bool(donnees.get("appat", false))
	piege.usure = int(donnees.get("usure", 0))
	return piege
