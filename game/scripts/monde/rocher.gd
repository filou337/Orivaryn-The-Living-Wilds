class_name Rocher
extends StaticBody2D
## Un rocher : caillou, rocher moyen, gros rocher ou affleurement de silex.
## Le gros rocher devient à moitié transparent quand le héros est derrière (cachette).
## Fiche : docs/fiches/rocher.md — images : assets/sprites/decors/rochers/
##
## Pioche (fiche docs/fiches/pioche_pelle.md) : rocher moyen 4 coups, gros 8 → pierres (+ silex), il reste des éclats,
## la case devient libre, il ne revient pas. Pic : un affleurement de silex donne 1 silex par coup, 3 au plus,
## puis se reforme en 2 jours.
##
## L'origine est au pied du rocher (bas de l'image).

const OPACITE_DERRIERE := 0.45
## Sa matière pour le poids des coups (fiche docs/fiches/impact.md, section « impact » de reglages.json).
const matiere := "rocher"

## Réglages de chaque sorte : image(s), collision (Vector2.ZERO = aucune), cachette ou non.
const SORTES := {
	"caillou": {"images": ["caillou_1", "caillou_2", "caillou_3"], "collision": Vector2.ZERO, "cachette": false},
	"moyen": {"images": ["rocher_moyen_1", "rocher_moyen_2"], "collision": Vector2(12, 5), "cachette": false},
	"gros": {"images": ["gros_rocher"], "collision": Vector2(26, 8), "cachette": true},
	"silex": {"images": ["silex"], "collision": Vector2(11, 5), "cachette": false},
	# Rocher dans l'eau : l'eau bloque déjà le passage ; 2 images de remous qui alternent.
	"eau": {"images": ["../eau/rocher_eau"], "collision": Vector2.ZERO, "cachette": false, "remous": true},
}
const DUREE_IMAGE_REMOUS := 0.6

var sorte := "moyen"

var _sprite: Sprite2D
var _temps := 0.0
var _forme: CollisionShape2D
var casse := false                # rocher cassé à la pioche : il ne reste que des éclats
var rayon_frappe := 8.0           # pour la frappe du héros : le coup l'atteint un peu avant son pied
var _coups := 0
var _silex_reste := -1            # silex : ce qu'il peut encore donner (-1 : pas encore entamé)
var _silex_reforme_a := 0.0       # silex épuisé : moment (Temps.total) où il se reforme
var _secousse := 0.0
var _eclats_vol: Array[Dictionary] = []   # petits éclats qui sautent à chaque coup { pos, vitesse, age, couleur }


func _init(quelle_sorte := "moyen") -> void:
	sorte = quelle_sorte


func _ready() -> void:
	var reglages: Dictionary = SORTES[sorte]
	# Variante choisie selon la position : toujours la même au même endroit.
	var images: Array = reglages.images
	var numero := absi(int(position.x) * 7 + int(position.y) * 13) % images.size()
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/decors/rochers/%s.png" % images[numero])
	_sprite.centered = false
	if reglages.get("remous", false):
		_sprite.hframes = 2
	_sprite.offset = Vector2(-_sprite.texture.get_width() / _sprite.hframes / 2.0, -_sprite.texture.get_height())
	add_child(_sprite)
	var taille: Vector2 = reglages.collision
	if taille != Vector2.ZERO:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = taille
		forme.shape = rectangle
		forme.position = Vector2(0, -taille.y / 2)
		add_child(forme)
		_forme = forme
	set_process(reglages.cachette or reglages.get("remous", false) or sorte in ["moyen", "gros", "silex"])
	if sorte in ["moyen", "gros", "silex"]:
		add_to_group("frappables")
		rayon_frappe = {"moyen": 7.0, "gros": 12.0, "silex": 6.0}[sorte]
	if sorte == "caillou":
		add_child(Recoltable.new("caillou", 6))  # les cailloux se ramassent à la main


func _process(delta: float) -> void:
	_animer_coups(delta)
	if sorte == "silex" and _silex_reste == 0 and Temps.total >= _silex_reforme_a:
		_silex_reste = -1   # il s'est reformé
	if casse or not SORTES[sorte].cachette and not SORTES[sorte].get("remous", false):
		return
	if SORTES[sorte].get("remous", false):
		_temps += delta
		_sprite.frame = int(_temps / DUREE_IMAGE_REMOUS) % 2
		return
	var cible := 1.0
	var heros := get_tree().get_first_node_in_group("heros") as Node2D
	if heros and heros.position.y < position.y:
		var taille := _sprite.texture.get_size()
		var zone := Rect2(position + Vector2(-taille.x / 2, -taille.y), taille)
		if zone.has_point(heros.position + Vector2(0, -6)):
			cible = OPACITE_DERRIERE
	_sprite.modulate.a = move_toward(_sprite.modulate.a, cible, 3.0 * delta)


func _r(cle: String) -> float:
	return Reglages.val("outils", cle)


## Pour la sauvegarde (zone.gd) : un nom unique (sa place sur la carte).
func identifiant() -> String:
	return "rocher@%d,%d" % [position.x, position.y]


## Ce qu'il faut sauvegarder ({} : rien n'a changé).
func etat() -> Dictionary:
	if casse:
		return {"casse": true}
	if sorte == "silex" and _silex_reste >= 0:
		return {"silex_reste": _silex_reste, "reforme_a": _silex_reforme_a}
	return {}


func restaurer(donnees: Dictionary) -> void:
	if donnees.get("casse", false):
		_casser()
	elif donnees.has("silex_reste"):
		_silex_reste = int(donnees.silex_reste)
		_silex_reforme_a = float(donnees.reforme_a)


## Frappé : pioche sur un rocher, pic sur le silex ; sinon rien (false).
func recevoir_frappe() -> bool:
	if casse:
		return false
	if sorte == "silex" and EtatJoueur.tient("pic"):
		if _silex_reste == 0:
			EtatJoueur.message.emit("Plus de silex ici", Color("B3AC9E"))
			_coup(Color("6A645A"))
			return true
		if _silex_reste < 0:
			_silex_reste = int(_r("silex_max"))
		_silex_reste -= 1
		if _silex_reste == 0:
			_silex_reforme_a = Temps.total + _r("silex_jours") * Temps.duree_jour()
		_coup(Color("F0BE86"))   # une étincelle
		EtatJoueur.donner_ou_deposer({"silex": 1}, position + Vector2(0, 8), get_parent())
		return true
	if sorte in ["moyen", "gros"] and EtatJoueur.tient("pioche"):
		_coup(Color("B3AC9E"))
		_coups += 1
		if _coups >= int(_r("coups_gros_rocher" if sorte == "gros" else "coups_rocher_moyen")):
			var gains := {"pierre": int(_r("pierres_gros" if sorte == "gros" else "pierres_moyen"))}
			if sorte == "gros":
				gains["silex"] = int(_r("silex_gros"))
			EtatJoueur.donner_ou_deposer(gains, position + Vector2(0, 8), get_parent())
			_casser()
		return true
	return false


## L'outil qu'il faut (message au héros qui le frappe avec autre chose), ou "" s'il est déjà cassé.
func refus_frappe() -> String:
	return "" if casse else "Il faut un pic" if sorte == "silex" else "Il faut une pioche"


## Un coup : il tremble, des éclats sautent ; le bruit (les oiseaux s'envolent) comme la hache.
func _coup(couleur: Color) -> void:
	_secousse = 0.25
	for i in 4:
		_eclats_vol.append({"pos": Vector2(randf_range(-4, 4), -6), "age": 0.0, "couleur": couleur if i < 2 else Color("8A8378"),
			"vitesse": Vector2(randf_range(-30, 30), randf_range(-40, -15))})
	for groupe in get_tree().get_nodes_in_group("oiseaux_poses"):
		if groupe.global_position.distance_to(global_position) < _r("oiseaux_cases") * 16.0:
			groupe._s_envoler(global_position)


## Cassé : le rocher disparaît, des éclats restent au sol, la case est libérée (pour toujours).
func _casser() -> void:
	casse = true
	_sprite.texture = load("res://assets/sprites/decors/sol/eclats.png")
	_sprite.offset = Vector2(-8, -6)
	_sprite.modulate.a = 1.0
	z_index = -1   # sous le héros
	if _forme:
		_forme.set_deferred("disabled", true)
	var zone := get_tree().get_first_node_in_group("zone")
	if zone:
		# Le gros rocher est posé 8 px à droite de sa lettre (il fait 2 cases) : on libère la case de la lettre.
		zone.liberer(zone.case_de(position + Vector2(-8 if sorte == "gros" else 0, -4)))
	queue_redraw()


func _animer_coups(delta: float) -> void:
	if _secousse > 0.0:
		_secousse = maxf(_secousse - delta, 0.0)
		_sprite.position.x = roundf(sin(_secousse * 70.0)) if _secousse > 0.0 and not casse else 0.0
	if _eclats_vol.is_empty():
		return
	for eclat in _eclats_vol:
		eclat.age += delta
		eclat.vitesse.y += 90.0 * delta
		eclat.pos += eclat.vitesse * delta
	_eclats_vol = _eclats_vol.filter(func(e): return e.age < 0.5)
	queue_redraw()


## Récolté (cailloux seulement) : il disparaît, puis repousse plus tard.
func quand_recolte() -> void:
	visible = false


func quand_repousse() -> void:
	visible = true


## Ombre au sol, sous le rocher.
func _draw() -> void:
	for eclat in _eclats_vol:
		draw_rect(Rect2(eclat.pos.round(), Vector2.ONE), eclat.couleur)
	var rayon := {"caillou": 0.0, "moyen": 8.0, "gros": 16.0, "silex": 7.0, "eau": 0.0}[sorte] as float
	if rayon > 0.0 and not casse:
		draw_colored_polygon(Decor.ellipse(Vector2(0, -1), rayon, rayon * 0.25), Color("2A2620", 0.3))
