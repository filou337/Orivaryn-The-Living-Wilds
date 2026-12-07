extends CanvasLayer
## Le poids des coups (fiche docs/fiches/impact.md). Réglages : section « impact » de reglages.json.
## - Impact.frappe(cible, depuis) : le héros vient de toucher `cible` (qui donne sa matière : variable `matiere`,
##   par exemple "loup", "arbre") : recul, arrêt sur image, tremblement, flash, morceaux, son.
## - Impact.heros_touche(heros, tombe) : le héros est touché : arrêt, tremblement fort, flash, bord rouge, son.
## - Impact.decalage() : le tremblement de l'écran, que la caméra du héros ajoute à sa position.
## Un même coup qui touche deux cibles ne fige le jeu et ne fait trembler l'écran qu'une fois (la plus forte).
## C'est un CanvasLayer (un calque au-dessus du jeu) : le bord rouge n'est pas assombri la nuit.

const ROUGE := Color("A8473A")   # rouge brique, palette maîtresse
const FLASH := preload("res://scripts/effets/flash.gdshader")

var _arret_demande := 0.0     # arrêt sur image demandé pendant cette image (le plus long)
var _jeton := 0               # chaque arrêt a son numéro : seul le dernier remet le temps en marche
var _tremble_px := 0.0
var _tremble_reste := 0.0
var _bord_reste := 0.0
var _bord: Control
var _poussees: Array[Dictionary] = []   # reculs en cours { noeud, vitesse, reste }


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	_bord = Control.new()
	_bord.mouse_filter = Control.MOUSE_FILTER_IGNORE   # il laisse passer les doigts et la souris
	_bord.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bord.draw.connect(_dessiner_bord)
	add_child(_bord)


func _r(cle: String) -> float:
	return Reglages.val("impact", cle)


func _profil(matiere: String) -> Dictionary:
	return Reglages.donnees.get("impact", {}).get("cibles", {}).get(matiere, {})


## Le héros a touché `cible` (en frappant depuis le point `depuis`).
## `de_loin` (une flèche) : ni arrêt sur image ni tremblement.
func frappe(cible: Node2D, depuis: Vector2, de_loin := false) -> void:
	var matiere = cible.get("matiere")
	if matiere == null:
		return
	var p := _profil(matiere)
	if p.is_empty():
		return
	var sens := (cible.global_position - depuis).normalized()
	if p.get("recul_cases", 0.0) > 0.0:
		reculer(cible, sens, p.recul_cases * 16.0)
	if not de_loin:
		arreter(p.get("arret_s", 0.0))
		trembler(p.get("tremble_px", 0.0), p.get("tremble_s", 0.0))
	if p.get("flash_s", 0.0) > 0.0:
		flasher(cible, p.flash_s)
	if p.has("morceaux"):
		Morceaux.lancer(cible.get_parent(), cible.global_position + Vector2(0, -6), p.morceaux,
			Color(p.get("couleur", "F9F6EF")), int(p.get("nombre", 3)))
	Sons.jouer(p.get("son", ""))


## Le héros est touché (par Mitis, un loup, l'ours, l'oiseau). L'ours le fait tomber (`fort`).
func heros_touche(heros: Node2D, fort: bool) -> void:
	arreter(_rh("arret_s"))
	trembler(_rh("tremble_px_ours") if fort else _rh("tremble_px"), _rh("tremble_s"))
	flasher(heros, _rh("flash_s"))
	_bord_reste = _rh("bord_s")
	Morceaux.lancer(heros.get_parent(), heros.global_position, "poussiere", Color("B3AC9E"), 4)
	Sons.jouer("chair_fort")


func _rh(cle: String) -> float:
	return float(Reglages.donnees.get("impact", {}).get("heros", {}).get(cle, 0.0))


## Arrêt sur image : le jeu se fige `duree` secondes (le temps du jeu est mis à 0).
func arreter(duree: float) -> void:
	_arret_demande = maxf(_arret_demande, duree)


func trembler(pixels: float, duree: float) -> void:
	if pixels <= 0.0:
		return
	_tremble_px = maxf(_tremble_px if _tremble_reste > 0.0 else 0.0, pixels)
	_tremble_reste = maxf(_tremble_reste, duree)


## Le décalage de la caméra dû au tremblement : des pixels entiers (pas de flou), nul si le joueur l'a coupé.
func decalage() -> Vector2:
	if _tremble_reste <= 0.0 or not Parametres.val("tremblement"):
		return Vector2.ZERO
	return Vector2(randi_range(-1, 1), randi_range(-1, 1)) * roundf(_tremble_px)


## La cible devient blanche puis reprend ses couleurs. Ses images (AnimatedSprite2D, Sprite2D) reçoivent le
## petit programme du flash (scripts/effets/flash.gdshader), sauf si elles en ont déjà un.
func flasher(cible: Node, duree: float) -> void:
	for enfant in cible.get_children():
		if not (enfant is AnimatedSprite2D or enfant is Sprite2D):
			continue
		if enfant.material == null:
			var programme := ShaderMaterial.new()
			programme.shader = FLASH
			enfant.material = programme
		if not (enfant.material is ShaderMaterial and enfant.material.shader == FLASH):
			continue
		enfant.material.set_shader_parameter("flash", 1.0)
		var t := enfant.create_tween()
		t.tween_interval(duree * 0.6)
		t.tween_property(enfant.material, "shader_parameter/flash", 0.0, duree * 0.4)


## La cible recule de `distance` pixels en 0,1 s, sans traverser ce qui bloque (arbres, eau, murets).
func reculer(cible: Node2D, sens: Vector2, distance: float) -> void:
	_poussees.append({"noeud": cible, "vitesse": sens * distance / 0.1, "reste": 0.1})


func _physics_process(delta: float) -> void:
	for p in _poussees:
		p.reste -= delta
		var noeud = p.noeud
		if not is_instance_valid(noeud):
			continue
		var suivant: Vector2 = noeud.global_position + p.vitesse * delta
		var zone = noeud.get("zone")
		var libre := true
		if zone != null:
			libre = zone.praticable_mitis(suivant) if noeud.is_in_group("mitis") else zone.est_praticable(suivant)
		if libre:
			noeud.global_position = suivant
		else:
			p.reste = 0.0
	_poussees = _poussees.filter(func(p): return p.reste > 0.0 and is_instance_valid(p.noeud))


func _process(delta: float) -> void:
	# Un arrêt sur image demandé pendant cette image : on fige le temps du jeu. Le minuteur qui le remet en
	# marche ignore ce temps figé (sinon il ne finirait jamais).
	if _arret_demande > 0.0:
		var duree := _arret_demande
		_arret_demande = 0.0
		if Engine.time_scale > 0.0:
			Engine.time_scale = 0.0
			_jeton += 1
			get_tree().create_timer(duree, true, false, true).timeout.connect(_reprendre.bind(_jeton))
		return
	var reel := delta if Engine.time_scale > 0.0 else 0.0
	_tremble_reste = maxf(_tremble_reste - reel, 0.0)
	if _bord_reste > 0.0:
		_bord_reste = maxf(_bord_reste - reel, 0.0)
		_bord.queue_redraw()


## Fin de l'arrêt sur image : le temps du jeu reprend (seulement pour le dernier arrêt lancé).
func _reprendre(jeton: int) -> void:
	if jeton == _jeton:
		Engine.time_scale = 1.0


## Le bord rouge : un cadre de 6 pixels qui s'efface vers l'intérieur, de moins en moins visible.
func _dessiner_bord() -> void:
	if _bord_reste <= 0.0:
		return
	var force := _bord_reste / maxf(_rh("bord_s"), 0.01)
	var taille := _bord.size
	for i in 6:
		var couleur := ROUGE
		couleur.a = 0.75 * force * (1.0 - i / 6.0)
		draw_cadre(Rect2(Vector2(i, i), taille - Vector2(i, i) * 2.0), couleur)


func draw_cadre(rect: Rect2, couleur: Color) -> void:
	_bord.draw_rect(rect, couleur, false, 1.0)
