class_name PanneauCabane
extends Node2D
## Le panneau papier quand le héros est dans sa cabane (fiche docs/fiches/cabane.md).
## À gauche, la petite vue de côté de l'intérieur (la fenêtre montre le ciel du moment, le feu de la cheminée, le
## héros assis) ; à droite, de gros boutons : Dormir (la nuit), Coffre, Allumer / Nourrir le feu (cheminée),
## Allumer une torche, Sortir. Clavier : haut / bas pour choisir, Action pour appuyer. Tactile : toucher le bouton.
## Le coffre : le sac (8 places) et le coffre (16) côte à côte ; choisir une place puis Action (ou la toucher deux
## fois) la fait passer de l'un à l'autre. « Retour » revient aux boutons.

const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const GRIS := Color("8A8378")
const MARGE := 6
const VIGNETTE := Vector2(112, 56)
const FENETRE := Rect2(14, 12, 16, 14)   # le carreau de la fenêtre, dans la vignette (le ciel y est peint)
const FOYER := Vector2(98, 44)           # le bas du feu de la cheminée, dans la vignette
const ASSIS := Vector2(44, 50)           # les pieds du héros assis, dans la vignette
const BOUTON := Vector2(84, 16)
const ECART := 3
const CASE := 20
const COLONNES := 4

var ouvert := false

var _cabane: Cabane
var _choisi := 0          # bouton choisi (clavier, survol)
var _coffre := false      # le coffre est ouvert
var _place := 0           # coffre : 0 à 7 le sac, 8 à 23 le coffre, 24 « Retour »
var _attente := true      # il faut lâcher Action avant qu'elle serve (l'appui qui a fait entrer)
var _dort := false
# Cuire à la cheminée (fiche docs/fiches/cuisine_soins.md) : la liste des choix, puis la cuisson en cours.
var _choix_cuire := false
var _cuisson: Dictionary = {}   # { type, icone, entree } ; vide : on ne cuit pas
var _cuisson_temps := 0.0
var _voile: ColorRect     # le noir du sommeil
var _images := {}


func _ready() -> void:
	visible = false
	add_to_group("panneau_cabane")
	for nom in ["interieur", "interieur_cheminee"]:
		_images[nom] = load("res://assets/sprites/decors/cabane/%s.png" % nom)
	_images.assis_jour = load("res://assets/sprites/heros/jour/heros_assis_bas.png")
	_images.assis_nuit = load("res://assets/sprites/heros/nuit/heros_assis_bas.png")
	_images.flammes = load("res://assets/sprites/decors/feu/flammes_vif.png")
	_images.broche = load("res://assets/sprites/decors/feu/broche.png")
	_voile = ColorRect.new()
	_voile.color = Color(ENCRE, 0.0)
	_voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voile.visible = false
	add_child(_voile)
	EtatJoueur.inventaire_change.connect(queue_redraw)


## Appelée par le héros quand il entre.
func ouvrir(cabane: Cabane) -> void:
	_cabane = cabane
	ouvert = true
	visible = true
	_coffre = false
	_choisi = 0
	_attente = true
	_choix_cuire = false
	_cuisson = {}


func fermer() -> void:
	ouvert = false
	_cuisson = {}
	_choix_cuire = false
	visible = _dort   # (le noir du sommeil finit son fondu)
	_coffre = false


## L'échelle : celle de l'interface (« Grande » : × 2), si le panneau tient dans l'écran.
func _echelle() -> float:
	var ecran := get_viewport_rect().size
	var taille := _taille()
	return float(mini(Parametres.echelle_interface(), maxi(1, floori(minf(ecran.x / taille.x, ecran.y / taille.y)))))


func _taille() -> Vector2:
	if _coffre:
		return Vector2(MARGE * 3 + 2 * _largeur_grille(), MARGE * 2 + 9 + 4 * (CASE + 2) + 10 + BOUTON.y)
	var rangees := maxi(5, _boutons().size()) if is_instance_valid(_cabane) else 5
	return Vector2(MARGE * 3 + VIGNETTE.x + BOUTON.x, MARGE * 2 + 9 + maxf(VIGNETTE.y, rangees * (BOUTON.y + ECART)))


func _largeur_grille() -> int:
	return COLONNES * CASE + (COLONNES - 1) * 2


## Les boutons du moment, dans l'ordre.
func _boutons() -> Array:
	if not _cuisson.is_empty():
		return ["Arrêter"]
	if _choix_cuire:
		return _options_cuire().keys() + ["Retour"]
	var liste := []
	if Temps.phase == "nuit":
		liste.append("Dormir")
	liste.append("Coffre")
	if _cabane.a_cheminee():
		liste.append("Nourrir le feu" if _cabane.feu_allume else "Allumer le feu")
		if _cabane.feu_allume and not EtatJoueur.choses_au_feu().is_empty():
			liste.append("Cuire")
		if _cabane.feu_allume and EtatJoueur.peut_allumer_torche():
			liste.append("Allumer une torche")
	liste.append("Sortir")
	return liste


## Ce qu'on peut cuire (ou faire bouillir) : { « nom du bouton » : le choix }.
func _options_cuire() -> Dictionary:
	var options := {}
	for choix in EtatJoueur.choses_au_feu():
		if choix.type == "bouillir":
			options["Bouillir l'eau"] = choix
		else:
			var nom := str(Reglages.objet(choix.entree.donne).get("nom", choix.entree.donne))
			options[nom[0].to_upper() + nom.substr(1)] = choix   # « Viande grillée »
	return options


func _rect_bouton(i: int) -> Rect2:
	return Rect2(Vector2(MARGE * 2 + VIGNETTE.x, MARGE + 9 + i * (BOUTON.y + ECART)), BOUTON)


func _coin_place(i: int) -> Vector2:
	var grille := 0 if i < 8 else 1
	var j := i if i < 8 else i - 8
	return Vector2(MARGE + grille * (_largeur_grille() + MARGE) + (j % COLONNES) * (CASE + 2), MARGE + 9 + (j / COLONNES) * (CASE + 2))


func _rect_retour() -> Rect2:
	var taille := _taille()
	return Rect2(Vector2(taille.x - MARGE - BOUTON.x, taille.y - MARGE - BOUTON.y), BOUTON)


func _process(_delta: float) -> void:
	var ecran := get_viewport_rect().size
	_voile.size = ecran
	_voile.position = Vector2.ZERO
	if not ouvert or not is_instance_valid(_cabane):
		if ouvert:
			fermer()
		return
	scale = Vector2.ONE * _echelle()
	position = ((ecran - _taille() * scale.x) / 2.0).round()
	_voile.size = ecran / scale.x
	_voile.position = -position / scale.x
	_choisi = clampi(_choisi, 0, _boutons().size() - 1)
	queue_redraw()
	if not Input.is_action_pressed("action"):
		_attente = false
	_cuire(_delta)
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	if _dort or (inventaire and inventaire.ouvert):
		return   # le sac ouvert : Action y sert (manger…)
	if _coffre:
		_clavier_coffre()
		return
	if Input.is_action_just_pressed("haut"):
		_choisi = (_choisi - 1 + _boutons().size()) % _boutons().size()
	if Input.is_action_just_pressed("bas"):
		_choisi = (_choisi + 1) % _boutons().size()
	if Input.is_action_just_pressed("action") and not _attente:
		_appuyer(_boutons()[_choisi])


func _clavier_coffre() -> void:
	if Input.is_action_just_pressed("action") and not _attente:
		if _place == 24:
			_coffre = false
		else:
			_deplacer(_place)
		return
	if _place == 24:
		if Input.is_action_just_pressed("haut"):
			_place = 4
		return
	var grille := 0 if _place < 8 else 8
	var j := _place - grille
	var rangees := 2 if grille == 0 else 4
	if Input.is_action_just_pressed("gauche"):
		if j % COLONNES == 0 and grille == 8:
			_place = mini(j / COLONNES, 1) * COLONNES + COLONNES - 1   # vers le sac
		else:
			_place = grille + j - (1 if j % COLONNES > 0 else 0)
	if Input.is_action_just_pressed("droite"):
		if j % COLONNES == COLONNES - 1 and grille == 0:
			_place = 8 + (j / COLONNES) * COLONNES   # vers le coffre
		else:
			_place = grille + j + (1 if j % COLONNES < COLONNES - 1 else 0)
	if Input.is_action_just_pressed("haut") and j >= COLONNES:
		_place -= COLONNES
	if Input.is_action_just_pressed("bas"):
		_place = 24 if j / COLONNES == rangees - 1 else _place + COLONNES


func _input(evenement: InputEvent) -> void:
	if not ouvert or _dort or not is_instance_valid(_cabane):
		return
	var inventaire := get_tree().get_first_node_in_group("inventaire")
	if inventaire and inventaire.ouvert:
		return
	var touche: bool = evenement is InputEventScreenTouch and evenement.pressed
	if not touche and not evenement is InputEventMouseMotion:
		return
	var point: Vector2 = (evenement.position - position) / scale.x
	if _coffre:
		if touche and _rect_retour().has_point(point):
			_coffre = false
			get_viewport().set_input_as_handled()
			return
		for i in 24:
			if Rect2(_coin_place(i), Vector2(CASE, CASE)).has_point(point):
				if touche and _place == i:
					_deplacer(i)   # deuxième toucher sur la même place : elle passe de l'autre côté
				_place = i
				if touche:
					get_viewport().set_input_as_handled()
				return
		return
	var liste := _boutons()
	for i in liste.size():
		if _rect_bouton(i).has_point(point):
			_choisi = i
			if touche:
				_appuyer(liste[i])
				get_viewport().set_input_as_handled()
			return


func _appuyer(bouton: String) -> void:
	var heros := get_tree().get_first_node_in_group("heros")
	match bouton:
		"Dormir":
			_dormir()
		"Coffre":
			_coffre = true
			_place = 0
		"Allumer le feu", "Nourrir le feu":
			_cabane.feu_action()
		"Allumer une torche":
			EtatJoueur.allumer_torche()
		"Cuire":
			_choix_cuire = true
			_choisi = 0
		"Retour":
			_choix_cuire = false
			_choisi = 0
		"Arrêter":
			_cuisson = {}
			_choisi = 0
		"Sortir":
			if heros:
				heros.sortir_cabane()
		_:
			var options := _options_cuire()
			if _choix_cuire and options.has(bouton):
				_cuisson = options[bouton]
				_cuisson_temps = 0.0
				_choix_cuire = false
				_choisi = 0


## La cuisson à la cheminée : un morceau toutes les cuire_s, jusqu'à « Arrêter », plus de cru, ou le feu éteint ;
## l'eau de la gourde bout en bouillir_s.
func _cuire(delta: float) -> void:
	if _cuisson.is_empty():
		return
	if not _cabane.feu_allume:
		_cuisson = {}
		return
	_cuisson_temps += delta
	var duree := Reglages.val("cuisine", "bouillir_s" if _cuisson.type == "bouillir" else "cuire_s")
	if _cuisson_temps < duree:
		return
	_cuisson_temps = 0.0
	if _cuisson.type == "bouillir":
		EtatJoueur.bouillir_gourde()
		_cuisson = {}
		return
	var entree: Dictionary = _cuisson.entree
	if not EtatJoueur.cuire(entree) or EtatJoueur.quantite(entree.cru) < int(entree.nombre):
		_cuisson = {}


## Une place passe du sac au coffre, ou du coffre au sac (toute la pile).
func _deplacer(i: int) -> void:
	if i < 8:
		var place: Dictionary = EtatJoueur.sac[i]
		if place.is_empty():
			return
		if not _ranger_au_coffre(place):
			EtatJoueur.message.emit("Coffre plein", ABRICOT)
			return
		EtatJoueur.sac[i] = {}
		EtatJoueur.inventaire_change.emit()
	elif i < 24:
		var place: Dictionary = _cabane.coffre[i - 8]
		if place.is_empty():
			return
		if not EtatJoueur.ajouter_place(place.duplicate()):
			EtatJoueur.message.emit("Sac plein", ABRICOT)
			return
		_cabane.coffre[i - 8] = {}
		queue_redraw()


## Range une place dans le coffre : sur les piles du même objet, puis dans les places vides. Tout ou rien.
func _ranger_au_coffre(place: Dictionary) -> bool:
	var coffre := _cabane.coffre
	if EtatJoueur.est_unique(place):   # une torche, une gourde : une place à elle
		for j in coffre.size():
			if coffre[j].is_empty():
				coffre[j] = place.duplicate()
				return true
		return false
	var pile := int(Reglages.objet(place.id).get("pile_max", 20))
	var libre := 0
	for p in coffre:
		libre += pile if p.is_empty() else (pile - int(p.quantite) if p.id == place.id and not EtatJoueur.est_unique(p) else 0)
	if libre < int(place.quantite):
		return false
	var reste := int(place.quantite)
	for passage in 2:
		for j in coffre.size():
			if reste == 0:
				break
			if passage == 0 and not coffre[j].is_empty() and coffre[j].id == place.id and not EtatJoueur.est_unique(coffre[j]):
				var ajout := mini(reste, pile - int(coffre[j].quantite))
				coffre[j].quantite = int(coffre[j].quantite) + ajout
				reste -= ajout
			elif passage == 1 and coffre[j].is_empty():
				var ajout := mini(reste, pile)
				coffre[j] = {"id": place.id, "quantite": ajout}
				reste -= ajout
	return true


## Dormir (la nuit) : fondu au noir, réveil à l'aube ; faim et soif baissent, la vie remonte (toute, si le feu de
## la cheminée brûle) ; la partie est sauvegardée.
func _dormir() -> void:
	if Temps.phase != "nuit":
		return
	_dort = true
	_voile.visible = true
	var fondu := create_tween()
	fondu.tween_property(_voile, "color:a", 1.0, 1.0)
	fondu.tween_callback(_se_reveiller)
	fondu.tween_interval(0.8)
	fondu.tween_property(_voile, "color:a", 0.0, 1.0)
	fondu.tween_callback(func():
		_dort = false
		_voile.visible = false
		visible = ouvert)


func _se_reveiller() -> void:
	var aube := Reglages.val("temps", "jour_s") + Reglages.val("temps", "crepuscule_s") + Reglages.val("temps", "nuit_s")
	var saute := aube - Temps.secondes
	if saute <= 0.0:
		return
	var feu := is_instance_valid(_cabane) and _cabane.feu_allume
	Temps.secondes = aube
	Temps.total += saute
	if is_instance_valid(_cabane):
		_cabane.passer_temps(saute)
	for feu_de_camp in get_tree().get_nodes_in_group("feux"):
		if feu_de_camp.allume:
			feu_de_camp.combustible -= saute   # (à 0 ou moins, il s'éteint à l'image suivante)
	var vie := EtatJoueur.vie_max if feu else Reglages.val("cabane", "dormir_vie")
	EtatJoueur.modifier_jauges(vie, -Reglages.val("cabane", "dormir_faim"), -Reglages.val("cabane", "dormir_soif"))
	EtatJoueur.message.emit("Réveil à l'aube", SABLE)
	var zone := get_tree().get_first_node_in_group("zone")
	if zone:
		zone.sauvegarder()


func _draw() -> void:
	if not ouvert or not is_instance_valid(_cabane):
		return
	var taille := _taille()
	draw_rect(Rect2(Vector2.ZERO, taille), Color(PAPIER, 0.96))
	draw_rect(Rect2(Vector2(0.5, 0.5), taille - Vector2.ONE), ENCRE, false, 1.0)
	if _coffre:
		_dessiner_coffre(taille)
		return
	Texte.dessiner(self, "Ta cabane", Vector2(MARGE, MARGE - 1), ENCRE, false)
	_dessiner_vignette(Vector2(MARGE, MARGE + 9))
	var liste := _boutons()
	for i in liste.size():
		var rect := _rect_bouton(i)
		draw_rect(rect, ABRICOT if i == _choisi else Color(SABLE, 0.6))
		draw_rect(Rect2(rect.position + Vector2(0.5, 0.5), rect.size - Vector2.ONE), ENCRE, false, 1.0)
		Texte.dessiner(self, liste[i], rect.position + Vector2(5, 5), ENCRE, false)


## La petite vue de côté : le ciel derrière la fenêtre, l'intérieur, le feu, le héros assis, l'ombre de la nuit.
func _dessiner_vignette(coin: Vector2) -> void:
	var nuit := Temps.facteur_nuit
	var ciel := Color("8FB0A4").lerp(Color("2E3A4A"), nuit).lerp(ABRICOT, Temps.chaleur * 0.5)
	draw_rect(Rect2(coin + FENETRE.position, FENETRE.size), ciel)
	if nuit > 0.5:
		draw_rect(Rect2(coin + Vector2(24, 15), Vector2.ONE), PAPIER)   # une étoile
	var cheminee := _cabane.a_cheminee()
	draw_texture(_images["interieur_cheminee" if cheminee else "interieur"], coin)
	var feu := cheminee and _cabane.feu_allume
	if feu:
		var image := (Time.get_ticks_msec() / 120) % 4
		draw_texture_rect_region(_images.flammes, Rect2(coin + FOYER - Vector2(6, 16), Vector2(12, 16)),
			Rect2(image * 12, 0, 12, 16))
	if feu and not _cuisson.is_empty():
		# La broche au-dessus du feu, le morceau dessus ; un petit cercle qui se remplit.
		draw_texture(_images.broche, coin + FOYER + Vector2(-12, -18))
		draw_texture_rect(Inventaire.icone_objet(_cuisson.icone), Rect2(coin + FOYER + Vector2(-4, -21), Vector2(8, 8)), false)
		var duree := Reglages.val("cuisine", "bouillir_s" if _cuisson.type == "bouillir" else "cuire_s")
		var centre := coin + FOYER + Vector2(0, -30)
		draw_arc(centre, 4.0, 0.0, TAU, 16, Color(PAPIER, 0.4), 1.0)
		draw_arc(centre, 4.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(_cuisson_temps / duree, 0.0, 1.0), 16, PAPIER, 1.0)
	draw_rect(Rect2(coin, VIGNETTE), Color(0.08, 0.09, 0.16, 0.4 * nuit))   # la pièce s'assombrit la nuit
	if feu:   # la lueur du feu : des cercles de plus en plus petits
		for r in range(60, 10, -10):
			draw_set_transform(coin + FOYER, 0.0, Vector2(1.0, 0.66))
			draw_circle(Vector2.ZERO, r, Color(ABRICOT, 0.06 * maxf(nuit, 0.3)))
		draw_set_transform(Vector2.ZERO)
	var pieds := coin + ASSIS - Vector2(8, 18)
	draw_texture(_images.assis_jour, pieds)
	draw_texture(_images.assis_nuit, pieds, Color(1, 1, 1, nuit))   # les cheveux de nuit, en fondu
	draw_rect(Rect2(coin + Vector2(0.5, 0.5), VIGNETTE - Vector2.ONE), ENCRE, false, 1.0)


func _dessiner_coffre(taille: Vector2) -> void:
	Texte.dessiner(self, "Sac", Vector2(MARGE, MARGE - 1), ENCRE, false)
	Texte.dessiner(self, "Coffre", Vector2(MARGE * 2 + _largeur_grille(), MARGE - 1), ENCRE, false)
	for i in 24:
		var place: Dictionary = EtatJoueur.sac[i] if i < 8 else _cabane.coffre[i - 8]
		var coin := _coin_place(i)
		draw_rect(Rect2(coin, Vector2(CASE, CASE)), Color(SABLE, 0.45))
		draw_rect(Rect2(coin + Vector2(0.5, 0.5), Vector2(CASE - 1, CASE - 1)), ABRICOT if i == _place else ENCRE, false, 1.0)
		if place.is_empty():
			continue
		draw_texture(Inventaire.icone_objet(EtatJoueur.icone(place)), coin + Vector2(2, 2))
		if EtatJoueur.est_unique(place):
			Inventaire.dessiner_reste(self, place, coin + Vector2(3, CASE - 4), CASE - 6)
		else:
			var nombre := str(place.quantite)
			Texte.dessiner(self, nombre, coin + Vector2(CASE - 1 - Texte.largeur(nombre), CASE - 7), PAPIER)
	# Sous le sac : le nom de la place choisie et ce que fait Action.
	var choisie: Dictionary = {} if _place >= 24 else (EtatJoueur.sac[_place] if _place < 8 else _cabane.coffre[_place - 8])
	if not choisie.is_empty():
		var nom: String = Reglages.objet(choisie.id).get("nom", choisie.id)
		Texte.dessiner(self, nom, Vector2(MARGE, MARGE + 9 + 2 * (CASE + 2) + 2), ENCRE, false)
		Texte.dessiner(self, "Action : vers le coffre" if _place < 8 else "Action : vers le sac",
			Vector2(MARGE, MARGE + 9 + 2 * (CASE + 2) + 11), GRIS, false)
	var retour := _rect_retour()
	draw_rect(retour, ABRICOT if _place == 24 else Color(SABLE, 0.6))
	draw_rect(Rect2(retour.position + Vector2(0.5, 0.5), retour.size - Vector2.ONE), ENCRE, false, 1.0)
	Texte.dessiner(self, "Retour", retour.position + Vector2(5, 5), ENCRE, false)
