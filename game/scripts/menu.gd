extends Node2D
## Menu principal : la forêt qui vit en fond (zone sans héros, caméra qui glisse), le titre et les boutons.
## Deux pages : l'accueil (Continuer / Nouvelle partie / Paramètres / Quitter), puis le choix de la difficulté.
## Clavier : haut / bas pour choisir, Entrée ou Action pour valider. Souris et tactile : toucher le bouton.
## Fiche : docs/fiches/menu_principal.md

const Principal := preload("res://scripts/main.gd")   # pour reprendre ses teintes du jour et de la nuit
const ENCRE := Color("2A2620")
const PAPIER := Color("F9F6EF")
const SABLE := Color("E3CD8B")
const ABRICOT := Color("F0BE86")
const LARGEUR_BOUTON := 96
const HAUTEUR_BOUTON := 14
const ECART := 4          # entre deux boutons
const HAUT_BOUTONS := 70  # où commence le premier bouton (depuis le haut de l'écran)
const TITRE := preload("res://assets/interface/titre.png")   # fiche docs/fiches/titre.md (art/outils/generer_titre.py)
const ECHELLE_TITRE := 2  # le titre est dessiné 2 fois plus grand (pixels nets)
const HAUT_TITRE := 4
const LUMIERE := Color("A7B067")

## Une phrase par difficulté, tirée des réglages de game/data/difficulte.json (à changer avec eux).
const EXPLICATIONS := {
	"facile": "En mourant, tu gardes la moitié du sac. L'eau ne rend pas malade.",
	"moyen": "En mourant, ton sac t'attend là où tu es tombé.",
	"difficile": "En mourant, ton sac est perdu. Malus plus fort, eau risquée.",
}

var _lumiere: CanvasModulate
var _interface: Node2D             # dessine le titre et les boutons (sur un calque à part, non teinté)
var _parametres: FenetreParametres
var _page := "accueil"             # "accueil" ou "difficulte"
var _choisi := 0                   # bouton choisi au clavier
var _confirmer := 0.0              # > 0 : « Nouvelle partie » touché une fois alors qu'il y a une sauvegarde


func _ready() -> void:
	Sons.ambiance_active = true   # forêt, nuit ou grotte en fond (fiche docs/fiches/sons.md)
	EtatJoueur.en_jeu = false   # faim et soif ne bougent pas pendant le menu
	var zone := Zone.new()
	zone.decor = true
	add_child(zone)
	for nom in Zone.ZONES:
		CacheSol.preparer(nom)   # pendant qu'on regarde le menu, le sol des zones se dessine en arrière-plan
	_lumiere = CanvasModulate.new()
	_lumiere.add_to_group("lumiere_monde")
	add_child(_lumiere)
	var calque := CanvasLayer.new()
	add_child(calque)
	_interface = Node2D.new()
	_interface.draw.connect(_dessiner)
	calque.add_child(_interface)
	# Ajoutée en dernier : par-dessus tout, et elle reçoit les touches en premier quand elle est ouverte.
	_parametres = FenetreParametres.new()
	_parametres.dans_menu = true
	calque.add_child(_parametres)


func _process(delta: float) -> void:
	CacheSol.ranger()
	var couleur := Color.WHITE.lerp(Principal.TEINTE_NUIT, Temps.facteur_nuit)
	_lumiere.color = couleur.lerp(couleur * Principal.TEINTE_CHAUDE, Temps.chaleur * 0.7)
	_confirmer = maxf(_confirmer - delta, 0.0)
	_interface.queue_redraw()


## Les boutons de la page affichée : { "cle", "nom" }.
func _boutons() -> Array:
	if _page == "difficulte":
		return [
			{"cle": "facile", "nom": "Facile"}, {"cle": "moyen", "nom": "Moyen"},
			{"cle": "difficile", "nom": "Difficile"}, {"cle": "retour", "nom": "Retour"},
		]
	var liste := []
	if Sauvegarde.partie_existe():
		liste.append({"cle": "continuer", "nom": "Continuer"})
	liste.append({"cle": "nouvelle", "nom": "Nouvelle partie"})
	liste.append({"cle": "parametres", "nom": "Paramètres"})
	if not Parametres.est_mobile() and OS.get_name() != "Web":
		liste.append({"cle": "quitter", "nom": "Quitter"})
	return liste


func _rect_bouton(index: int) -> Rect2:
	var ecran := get_viewport_rect().size
	var x := roundi((ecran.x - LARGEUR_BOUTON) / 2.0)
	return Rect2(x, HAUT_BOUTONS + index * (HAUTEUR_BOUTON + ECART), LARGEUR_BOUTON, HAUTEUR_BOUTON)


func _input(evenement: InputEvent) -> void:
	if _parametres.ouvert:
		return   # la fenêtre Paramètres s'occupe des touches
	var boutons := _boutons()
	if evenement is InputEventScreenTouch and evenement.pressed:
		for i in boutons.size():
			if _rect_bouton(i).has_point(evenement.position):
				_choisi = i
				_valider(boutons[i].cle)
				return
	elif evenement.is_action_pressed("haut"):
		_choisi = posmod(_choisi - 1, boutons.size())
	elif evenement.is_action_pressed("bas"):
		_choisi = posmod(_choisi + 1, boutons.size())
	elif evenement.is_action_pressed("entree") or evenement.is_action_pressed("action"):
		_valider(boutons[_choisi].cle)
	elif _page == "difficulte" and evenement.is_action_pressed("parametres"):
		_aller("accueil", 0)   # Échap : retour


func _valider(cle: String) -> void:
	match cle:
		"continuer":
			get_tree().change_scene_to_file("res://scenes/main.tscn")   # la zone relit la reprise ou la sauvegarde
		"nouvelle":
			if Sauvegarde.partie_existe() and _confirmer <= 0.0:
				_confirmer = 3.0   # « Sûr ? Toucher encore » : la sauvegarde sera effacée
				return
			_confirmer = 0.0
			_aller("difficulte", 1)   # « Moyen » choisi d'avance
		"parametres":
			_parametres.ouvrir()
		"quitter":
			get_tree().quit()
		"retour":
			_aller("accueil", 0)
		"facile", "moyen", "difficile":
			Sauvegarde.nouvelle_partie(get_tree(), cle)


func _aller(page: String, choisi: int) -> void:
	_page = page
	_choisi = choisi


func _dessiner() -> void:
	var ecran := get_viewport_rect().size
	# Le titre (image dessinée), agrandi ×2, puis « — HUSHWILD — » et les lucioles.
	var taille_titre := TITRE.get_size() * ECHELLE_TITRE
	var coin_titre := Vector2(roundf((ecran.x - taille_titre.x) / 2.0), HAUT_TITRE)
	_interface.draw_texture_rect(TITRE, Rect2(coin_titre, taille_titre), false)
	var sous_titre := "Hushwild"
	var x_sous := roundf((ecran.x - Texte.largeur(sous_titre)) / 2.0)
	var y_sous := HAUT_TITRE + taille_titre.y + 1
	Texte.dessiner(_interface, sous_titre, Vector2(x_sous, y_sous), SABLE)
	for cote in [-1, 1]:   # un trait de chaque côté : encre (épaisseur) puis sable
		var debut := Vector2(x_sous - 4, y_sous + 3) if cote == -1 else Vector2(x_sous + Texte.largeur(sous_titre) + 4, y_sous + 3)
		var bout := debut + Vector2(14 * cote, 0)
		_interface.draw_line(debut + Vector2(0, 1), bout + Vector2(0, 1), ENCRE, 1.0)
		_interface.draw_line(debut, bout, SABLE, 1.0)
	_dessiner_lucioles(Rect2(coin_titre, taille_titre))
	# Les boutons : papier, contour encre ; celui qui est choisi en abricot.
	var boutons := _boutons()
	_choisi = clampi(_choisi, 0, boutons.size() - 1)
	for i in boutons.size():
		var rect := _rect_bouton(i)
		var attente: bool = boutons[i].cle == "nouvelle" and _confirmer > 0.0
		_interface.draw_rect(rect, ABRICOT if attente or i == _choisi else Color(PAPIER, 0.85))
		_interface.draw_rect(Rect2(rect.position + Vector2(0.5, 0.5), rect.size - Vector2.ONE), ENCRE, false, 1.0)
		var nom: String = "Sûr ? Toucher encore" if attente else boutons[i].nom
		Texte.dessiner(_interface, nom, rect.position + Vector2(roundi((rect.size.x - Texte.largeur(nom)) / 2.0), 4), ENCRE, false)
	# Page difficulté : une phrase sous les boutons pour la difficulté choisie.
	if _page == "difficulte" and _choisi < 3:
		var phrase: String = EXPLICATIONS[boutons[_choisi].cle]
		var y := _rect_bouton(boutons.size()).position.y + 2
		Texte.dessiner(_interface, phrase, Vector2(roundf((ecran.x - Texte.largeur(phrase)) / 2.0), y), PAPIER)


## Lucioles : des points vert lumière qui flottent doucement autour du titre en s'allumant et s'éteignant.
## 4 discrètes le jour, 10 la nuit (selon Temps.facteur_nuit). Chacune suit sa propre courbe (son numéro
## décale les vitesses), donc pas besoin de les garder en mémoire.
func _dessiner_lucioles(zone: Rect2) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var nombre := roundi(lerpf(4, 10, Temps.facteur_nuit))
	var force := lerpf(0.45, 1.0, Temps.facteur_nuit)
	var autour := zone.grow(10)
	for i in nombre:
		var graine := float(i) * 1.618
		var x := autour.position.x + fposmod(graine * 37.0 + t * (2.0 + i % 3), autour.size.x)
		var y := autour.position.y + autour.size.y * (0.5 + 0.45 * sin(t * (0.4 + 0.07 * i) + graine * 5.0))
		var eclat := 0.5 + 0.5 * sin(t * (1.1 + 0.13 * i) + graine * 3.0)   # s'allume et s'éteint
		if eclat < 0.15:
			continue
		var point := Vector2(x, y).round()
		_interface.draw_rect(Rect2(point - Vector2(1, 1), Vector2(3, 3)), Color(LUMIERE, 0.25 * eclat * force))   # halo
		_interface.draw_rect(Rect2(point, Vector2.ONE), Color(SABLE.lerp(LUMIERE, 0.5), eclat * force))


## En quittant la scène (ou le jeu) : on attend les dessins du sol encore en cours (voir CacheSol).
func _exit_tree() -> void:
	CacheSol.attendre_tout()
	Sons.ambiance_active = false
