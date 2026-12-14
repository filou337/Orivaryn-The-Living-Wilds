class_name Zone
extends Node2D
## Construit une zone à partir d'une carte texte (la Lisière : game/data/zone_test.txt ; la Gueule :
## game/data/zone_gueule.txt) : sol composé par Sol (ou SolGrotte sous terre), arbres, rochers, animaux, héros.
## Une seule zone existe à la fois : en changeant de zone, la scène principale garde l'état de celle qu'on quitte
## (Zone.etat_zone) et construit l'autre. Fiche docs/fiches/passage_grotte.md
##
## Tout ce qui doit passer devant / derrière (héros, arbres, animaux) est rangé dans `_monde`,
## dont les enfants sont triés par leur position Y (y_sort_enabled).

const CASE := 16
## Les zones du jeu : leur carte, si elles sont sous terre, et où mène leur entrée « E ».
const ZONES := {
	"lisiere": {"carte": "res://data/zone_test.txt", "sous_terre": false, "entree_vers": "gueule"},
	"gueule": {"carte": "res://data/zone_gueule.txt", "sous_terre": true, "entree_vers": "lisiere"},
}

## Le héros marche dans l'entrée « E » : la scène principale fait le fondu et change de zone.
signal passage(vers: String)

## Donnés par la scène principale avant d'ajouter la zone :
var nom := "lisiere"
var etat_depart := {}    # l'état de la zone à remettre (feux, récoltes…) ; vide : la zone telle que sur la carte
var arrivee = null       # null : au point de réapparition ; "entree" : devant l'entrée ; un Vector2 : à cette place

## Les lignes de la carte, une lettre par case.
var carte: Array[String] = []
## Endroits où des oiseaux peuvent se poser (en pixels).
var points_oiseaux: Array[Vector2] = []

var _monde: Node2D
var _heros: Heros
var _depart := Vector2.ZERO
var _baluchon: Baluchon   # le baluchon laissé à la dernière mort (null : aucun)
## Ce que le joueur a posé (établis, feux) : case (Vector2i) → le nœud. Fiche docs/fiches/etabli.md
var _poses := {}
## Vrai pour le fond du menu principal : pas de héros, pas de sauvegarde lue, une caméra qui glisse seule.
var decor := false
var _camera_decor: Camera2D
var _chemins: AStarGrid2D   # les cases où Mitis peut marcher, pour trouver un chemin (préparé au premier besoin)
## Cases libérées (rocher cassé, souche arrachée) : on y passe, on peut y poser. Fiche docs/fiches/pioche_pelle.md
var _liberees := {}
var _sol: Node2D             # les marques au sol (trous, tas de terre), sous tout le reste
var _trous := {}             # case → le trou (MarqueSol)
var _creuse_case := Vector2i(-1, -1)   # la case qu'on est en train de creuser, et les coups déjà donnés
var _creuse_coups := 0
## La cabane du joueur (une seule ; null : aucune). Fiche docs/fiches/cabane.md
var cabane: Cabane
var _case_entree := Vector2i(-1, -1)   # la case de l'ouverture « E » (aucune : -1, -1)
var _passage_arme := false             # vrai quand le héros s'est éloigné de l'entrée : il peut y repasser


func sous_terre() -> bool:
	return ZONES[nom].sous_terre


func _ready() -> void:
	_lire_carte()
	if not decor:
		Temps.sous_terre = sous_terre()
	if sous_terre():
		var sol_grotte := SolGrotte.new()
		sol_grotte.construire(nom, carte)
		add_child(sol_grotte)
	else:
		var sol := Sol.new()
		sol.construire(nom, carte)
		add_child(sol)
		var riviere := Riviere.new()
		riviere.zone = self
		add_child(riviere)
	add_to_group("zone")
	add_child(Traces.new())   # les empreintes de Mitis : sur le sol, sous tout le reste
	_sol = Node2D.new()
	add_child(_sol)
	_monde = Node2D.new()
	_monde.y_sort_enabled = true
	add_child(_monde)
	var murs := StaticBody2D.new()
	add_child(murs)

	var depart := Vector2(taille() / 2)
	var bords_luisants: Array[Vector2i] = []
	for y in carte.size():
		for x in carte[y].length():
			var pied := Vector2(x * CASE + 8, y * CASE + 14)  # là où « posent les pieds » d'un objet
			if y == 0:
				pied.y += CASE  # arbres du bord haut : un peu plus bas, sinon leur feuillage sort de la carte
			var bord := x == 0 or y == 0 or x == largeur() - 1 or y == carte.size() - 1
			if bord or carte[y][x] in ["~", "n", "o", "#"]:  # l'eau et la roche bloquent ; le gué "g" se traverse
				_ajouter_mur(murs, Rect2(x * CASE, y * CASE, CASE, CASE))
			if not bord and carte[y][x] in ["T", "t", "B", "b", "P", "p", "S", "s"] and (x * 7 + y * 13) % 3 == 0:
				# Brindilles au pied d'un arbre sur trois environ (toujours les mêmes arbres).
				_placer(Brindilles.new(), pied + Vector2(9 if (x + y) % 2 == 0 else -9, 3))
			match carte[y][x]:
				"T":
					_placer_arbre("chene", "grand", pied, not bord)
				"A":
					_placer(ArbreRefuge.new(), pied)   # fiche docs/fiches/arbre_refuge.md
				"t":
					_placer_arbre("chene", "petit", pied, not bord)
				"B":
					_placer_arbre("bouleau", "grand", pied, not bord)
				"b":
					_placer_arbre("bouleau", "petit", pied, not bord)
				"P":
					_placer_arbre("pin", "grand", pied, not bord)
				"p":
					_placer_arbre("pin", "petit", pied, not bord)
				"S":
					_placer_arbre("saule", "grand", pied, not bord)
				"s":
					_placer_arbre("saule", "petit", pied, not bord)
				"R":
					_placer(Rocher.new("moyen"), pied)
				"G":
					_placer(Rocher.new("gros"), pied + Vector2(8, 0))  # 2 × 2 cases : la lettre est la case en bas à gauche
				"X":
					_placer(Rocher.new("silex"), pied)
				"c":
					_placer(Rocher.new("caillou"), pied)
				",":
					_placer(Brindilles.new(), pied)
				"u":
					_placer(Buisson.new(), pied)
				"F":
					var feu := FeuDeCamp.new()
					feu.zone = self
					_placer(feu, pied)
				"h":
					_placer(HerbesHautes.new(), Vector2(x * CASE + 8, y * CASE + CASE))
				"=":
					_placer(Buche.new(false), pied + Vector2(8, 2))  # 2 cases : la lettre est la case de gauche
				"&":
					_placer(Buche.new(true), pied + Vector2(8, 2))
				"r":
					_placer(Roseaux.new(), Vector2(x * CASE + 8, y * CASE + CASE))
				"o":
					_placer(Rocher.new("eau"), pied + Vector2(0, 2))
				"W":
					var meute := Meute.new()   # la tanière d'une meute de loups (fiche docs/fiches/loup.md)
					meute.zone = self
					_placer(meute, pied)
				"m":
					# un morceau du muret de l'ancien enclos, dessiné selon ses voisins (fiche docs/fiches/muret.md)
					var m := func(dx: int, dy: int) -> bool:
						return y + dy >= 0 and y + dy < carte.size() and x + dx >= 0 and x + dx < carte[y + dy].length() \
							and carte[y + dy][x + dx] == "m"
					_placer(Muret.new(m.call(0, -1), m.call(0, 1), m.call(-1, 0), m.call(1, 0), x * 7 + y * 13), pied)
				"Y":
					var troupeau := Troupeau.new()   # les moutons de l'enclos (fiche docs/fiches/mouton.md)
					troupeau.zone = self
					_placer(troupeau, pied)
				"U":
					var ours := Ours.new()   # le coin d'un ours brun (fiche docs/fiches/ours.md)
					ours.zone = self
					_placer(ours, pied)
				"D":
					var harde := Harde.new()   # un cerf et 1 ou 2 biches (fiche docs/fiches/cerf.md)
					harde.zone = self
					_placer(harde, pied)
				"L":
					var lapin := Lapin.new()
					lapin.zone = self
					_placer(lapin, pied)
				"O":
					points_oiseaux.append(pied)
				"M":
					# La couche de Mitis, au fond de la Gueule : elle y dort le jour (fiche docs/fiches/gueule.md).
					var couche := CoucheMitis.new()
					couche.position = pied - Vector2(0, 2)
					_sol.add_child(couche)
					var mitis := Mitis.new()
					mitis.zone = self
					_placer(mitis, pied)
				"@":
					depart = pied
				"k":
					_placer(ChampignonGrotte.new("pied_pale"), pied)   # fiche docs/fiches/gueule.md
				"l":
					_placer(ChampignonGrotte.new("luisant"), pied)
				"*":
					_placer(Lucioles.new(), pied)   # une nuée de lucioles farouches (fiche docs/fiches/gueule.md)
				"i":
					_placer(Stalagmite.new(false), pied)
				"I":
					_placer(Stalagmite.new(true), pied)
				"%":
					bords_luisants.append(Vector2i(x, y))   # le bassin qui touche cette case luit (voir plus bas)
				"E":
					# L'entrée de la Gueule (fiche docs/fiches/passage_grotte.md). Dehors : un amas rocheux de 3 × 2 cases,
					# l'ouverture en bas au milieu ; les 5 autres cases bloquent. Dedans : l'ouverture dans le mur du bas.
					_case_entree = Vector2i(x, y)
					_placer(EntreeGrotte.new(sous_terre()), pied)
					if not sous_terre():
						for case in [Vector2i(x - 1, y), Vector2i(x + 1, y), Vector2i(x - 1, y - 1), Vector2i(x, y - 1), Vector2i(x + 1, y - 1)]:
							_ajouter_mur(murs, Rect2(case.x * CASE, case.y * CASE, CASE, CASE))
	for bord in bords_luisants:
		var bassin := _bassin_touchant(bord)
		if not bassin.is_empty():
			_sol.add_child(BassinLuisant.new(bassin))
	for i in 0 if sous_terre() else 2:  # deux groupes d'oiseaux au plus en même temps (aucun sous terre)
		var groupe := GroupeOiseaux.new()
		groupe.zone = self
		_monde.add_child(groupe)
	if not sous_terre() and _case_entree.x >= 0:
		# Dehors, Mitis n'a plus de cachette : la nuit, elle rôde autour de l'entrée de la Gueule
		# (fiche docs/fiches/passage_grotte.md). Elle part de la case devant l'ouverture.
		var mitis := Mitis.new()
		mitis.zone = self
		_placer(mitis, point_d_arrivee())
	if depart == Vector2(taille() / 2) and _case_entree.x >= 0:
		depart = point_d_arrivee()   # pas de « @ » (la grotte) : on part de devant l'entrée

	if decor:
		_camera_decor = Camera2D.new()
		_camera_decor.limit_right = int(taille().x)
		_camera_decor.limit_bottom = int(taille().y)
		_camera_decor.position = taille() / 2
		add_child(_camera_decor)
		return
	var heros := Heros.new()
	_heros = heros
	_depart = depart
	heros.position = depart
	heros.zone = self
	_monde.add_child(heros)
	heros.limiter_camera(taille())
	if not etat_depart.is_empty():
		_charger(etat_depart)
	if arrivee is Vector2:
		heros.position = arrivee
	elif arrivee == "entree":
		heros.position = point_d_arrivee()
		heros.regard = "haut" if sous_terre() else "bas"
	elif not etat_depart.is_empty():
		heros.position = point_de_reapparition()
	# (sinon : une partie neuve, il reste au point de départ « @ »)
	_passage_arme = case_de(heros.position) != _case_entree and \
		heros.position.distance_to(pied_de(_case_entree)) > CASE * 1.5


## Devant l'entrée : une case au-dessus de l'ouverture dans la grotte, une case en dessous dehors.
func point_d_arrivee() -> Vector2:
	return pied_de(_case_entree) + Vector2(0, -CASE if sous_terre() else CASE)


## Le passage : il faut s'être éloigné de plus d'une case de l'entrée, puis marcher dans l'ouverture.
func _surveiller_entree() -> void:
	if _case_entree.x < 0 or _heros == null or not EtatJoueur.en_vie:
		return
	var case := case_de(_heros.position)
	if not _passage_arme:
		_passage_arme = _heros.position.distance_to(pied_de(_case_entree)) > CASE * 1.5
	elif case == _case_entree and not _heros.est_perche() and not _heros.dans_cabane():
		_passage_arme = false
		passage.emit(ZONES[nom].entree_vers)


## La mort (appelée par la scène principale, écran noir) : les objets perdus vont dans un baluchon au lieu
## de la mort (l'ancien baluchon est perdu, même s'il était dans l'autre zone), puis le héros se remet.
## Ensuite la scène principale change de zone si le dernier feu est ailleurs, et appelle revenir_au_feu.
## Fiche : docs/fiches/mort_reapparition.md
func mourir() -> void:
	var laisse := EtatJoueur.vider_sac_a_la_mort()
	if is_instance_valid(_baluchon):
		_baluchon.queue_free()
	_baluchon = null
	for autre in Sauvegarde.zones.values():   # un seul baluchon dans tout le monde
		autre.erase("baluchon")
	if not laisse.is_empty():
		_baluchon = Baluchon.new(laisse)
		_placer(_baluchon, _heros.position)
	EtatJoueur.reapparaitre()


## Après la mort : le héros revient au dernier feu (de cette zone), puis on sauvegarde.
func revenir_au_feu() -> void:
	_heros.position = point_de_reapparition()
	_heros.velocity = Vector2.ZERO
	sauvegarder()   # sinon, en quittant le jeu, on retrouverait la partie d'avant la mort


## Devant la porte de la cabane si elle est finie (fiche docs/fiches/cabane.md) ; sinon juste devant le dernier
## feu allumé ou nourri ; s'il n'y en a pas : le point de départ (@).
func point_de_reapparition() -> Vector2:
	if is_instance_valid(cabane) and cabane.finie():
		return cabane.porte()
	for feu in get_tree().get_nodes_in_group("feux"):
		if feu.identifiant == EtatJoueur.dernier_feu and EtatJoueur.zone_feu == nom:
			return feu.position + Vector2(0, 14)
	return _depart


## Sauvegarde des feux (et de la mort) : l'état de cette zone, celui des autres (gardé en mémoire), le joueur
## et l'heure. Une reprise plus ancienne ne sert plus.
func sauvegarder() -> void:
	Sauvegarde.zones[nom] = etat_zone()
	Sauvegarde.ecrire(Sauvegarde.partie(nom))
	Sauvegarde.effacer_reprise()
	EtatJoueur.message.emit("Partie sauvegardée", Color("E3CD8B"))


## Reprise (le téléphone interrompt le jeu, ou on ferme la fenêtre) : la même chose, plus la place du héros,
## dans un fichier à part. Rien pendant la mort : c'est la sauvegarde de la mort qui comptera.
## Fiche : docs/fiches/mort_reapparition.md (sauvegarde d'interruption)
func sauvegarder_reprise() -> void:
	if _heros == null or not EtatJoueur.en_vie:
		return
	Sauvegarde.zones[nom] = etat_zone()
	var donnees := Sauvegarde.partie(nom)
	donnees["heros"] = {"x": _heros.position.x, "y": _heros.position.y}
	Sauvegarde.ecrire(donnees, Sauvegarde.CHEMIN_REPRISE)


## Tout ce qui doit être gardé de cette zone (feux, objets récoltés, baluchon…), et quand on l'a quittée.
## Une copie : elle ne bouge plus quand la zone change (ni quand elle disparaît).
func etat_zone() -> Dictionary:
	var feux := {}
	for feu in get_tree().get_nodes_in_group("feux"):
		feux[feu.identifiant] = feu.etat()
	var recoltes := {}
	for objet in get_tree().get_nodes_in_group("recoltables"):
		if not objet.disponible:
			recoltes[objet.identifiant()] = objet.etat()
	var arbres := {}   # les arbres coupés (souche, pousse, repoussés, arrachés) : quand, à quelle taille
	var rochers := {}  # les rochers cassés, les affleurements de silex entamés
	for chose in get_tree().get_nodes_in_group("frappables"):
		if chose is Arbre and chose.coupe_a >= 0.0:
			arbres[chose.identifiant()] = {"coupe_a": chose.coupe_a, "taille": chose.taille_coupee,
				"arrachee": chose.etat == "arrachee"}
		elif chose is Rocher and not chose.etat().is_empty():
			rochers[chose.identifiant()] = chose.etat()
	var poses := []
	for case in _poses:
		poses.append({"id": "etabli" if _poses[case] is Etabli else "feu_de_camp", "x": case.x, "y": case.y})
	var troupeau := {}
	var leurs := get_tree().get_first_node_in_group("troupeaux")
	if leurs:
		troupeau = leurs.etat()
	# La chasse (fiche docs/fiches/chasse.md) : les bêtes tuées ou parties, les corps et les os.
	var faune := {}
	for groupe in ["meutes", "ours", "hardes"]:
		var bete := get_tree().get_first_node_in_group(groupe)
		if bete:
			faune[groupe] = bete.etat_sauve()
	var corps := []
	for c in get_tree().get_nodes_in_group("corps"):
		corps.append(c.etat())
	var fleches := []
	for f in get_tree().get_nodes_in_group("fleches"):
		fleches.append(f.etat())
	var pieges := []
	for p in get_tree().get_nodes_in_group("pieges"):
		if not p.chantier:
			pieges.append(p.etat())
	var la_cabane = null
	if is_instance_valid(cabane):
		la_cabane = cabane.etat()
	var baluchon = null
	if is_instance_valid(_baluchon):
		baluchon = {"x": _baluchon.position.x, "y": _baluchon.position.y, "contenu": _baluchon.contenu}
	return {
		"quitte_a": Temps.total,
		"feux": feux,
		"recoltes": recoltes,
		"baluchon": baluchon,
		"poses": poses,
		"arbres": arbres,
		"rochers": rochers,
		"troupeau": troupeau,
		"faune": faune,
		"corps": corps,
		"fleches": fleches,
		"pieges": pieges,
		"cabane": la_cabane,
	}.duplicate(true)


## Remet la zone dans l'état gardé (le joueur et l'heure, eux, sont remis par la scène principale).
## Les feux laissés allumés ont continué de brûler pendant qu'on était ailleurs.
func _charger(donnees: Dictionary) -> void:
	if donnees.is_empty():
		return
	var absent := maxf(Temps.total - float(donnees.get("quitte_a", Temps.total)), 0.0)
	for pose in donnees.get("poses", []):   # avant les feux : un feu posé reprend ensuite son état
		poser(pose.id, Vector2i(int(pose.x), int(pose.y)))
	var rochers: Dictionary = donnees.get("rochers", {})
	for rocher in get_tree().get_nodes_in_group("frappables"):
		if rocher is Rocher and rochers.has(rocher.identifiant()):
			rocher.restaurer(rochers[rocher.identifiant()])
	var arbres: Dictionary = donnees.get("arbres", {})
	for arbre in get_tree().get_nodes_in_group("frappables"):
		if arbre is Arbre and arbres.has(arbre.identifiant()):
			arbre.restaurer(arbres[arbre.identifiant()])
	var troupeau: Dictionary = donnees.get("troupeau", {})
	var leurs := get_tree().get_first_node_in_group("troupeaux")
	if leurs and not troupeau.is_empty():
		leurs.restaurer(troupeau)
	var faune: Dictionary = donnees.get("faune", {})
	for groupe in faune:
		var bete := get_tree().get_first_node_in_group(groupe)
		if bete:
			bete.restaurer(faune[groupe])
	for c in donnees.get("corps", []):
		if c is Dictionary and float(c.get("fin_a", 0.0)) > Temps.total:
			_monde.add_child(Corps.depuis(c))
	for f in donnees.get("fleches", []):
		if f is Dictionary and float(f.get("fin_a", 0.0)) > Temps.total:
			_monde.add_child(FlechePlantee.depuis(f))
	for p in donnees.get("pieges", []):
		if p is Dictionary:
			_sol.add_child(Piege.depuis(self, p))
	var la_cabane = donnees.get("cabane")
	if la_cabane is Dictionary:
		_ajouter_cabane(Cabane.depuis(self, la_cabane))
	var feux: Dictionary = donnees.get("feux", {})
	for feu in get_tree().get_nodes_in_group("feux"):
		if feux.has(feu.identifiant):
			feu.restaurer(feux[feu.identifiant])
			feu.passer_temps(absent)
	var recoltes: Dictionary = donnees.get("recoltes", {})
	for objet in get_tree().get_nodes_in_group("recoltables"):
		if recoltes.has(objet.identifiant()):
			objet.restaurer(recoltes[objet.identifiant()])
	var baluchon = donnees.get("baluchon")
	if baluchon is Dictionary:
		var contenu: Array = baluchon.get("contenu", [])
		for objet in contenu:
			objet.quantite = int(objet.quantite)
		_baluchon = Baluchon.new(contenu)
		_placer(_baluchon, Vector2(baluchon.x, baluchon.y))
	if is_instance_valid(cabane):
		cabane.passer_temps(absent)


## Menu : la caméra va et vient lentement d'un bord à l'autre de la carte (un aller-retour en 2 minutes),
## en ondulant un peu de haut en bas.
func _process(_delta: float) -> void:
	_surveiller_entree()
	if _camera_decor == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var ecran := get_viewport_rect().size
	var marge_x := maxf(taille().x - ecran.x, 0.0) / 2.0
	var marge_y := maxf(taille().y - ecran.y, 0.0) / 2.0
	_camera_decor.position = taille() / 2 + Vector2(-cos(t * TAU / 120.0) * marge_x, sin(t * TAU / 47.0) * marge_y * 0.6)


func largeur() -> int:
	return carte[0].length() if carte.size() > 0 else 0


func taille() -> Vector2:
	return Vector2(largeur() * CASE, carte.size() * CASE)


## La lettre de la carte à cet endroit (en pixels). "#" hors de la carte.
func lettre(position_px: Vector2) -> String:
	var x := floori(position_px.x / CASE)
	var y := floori(position_px.y / CASE)
	if y < 1 or y >= carte.size() - 1 or x < 1 or x >= largeur() - 1:
		return "#"
	return carte[y][x]


## Un animal peut-il aller là ? (ni eau, ni gué, ni arbre, ni rocher, ni bûche, ni bord)
func est_praticable(position_px: Vector2) -> bool:
	var gauche := position_px - Vector2(CASE, 0)
	if lettre(gauche) in ["=", "&"] or lettre(gauche) == "G" and not _liberees.has(case_de(gauche)):
		return false  # moitié droite d'une bûche ou d'un gros rocher pas encore cassé
	var case := case_de(position_px)
	if case.y == 1 and not sous_terre():
		return false  # la rangée du haut : les troncs des arbres du bord y sont plantés
	if not sous_terre() and _case_entree.x >= 0 and case != _case_entree and \
			absi(case.x - _case_entree.x) <= 1 and case.y - _case_entree.y in [-1, 0]:
		return false  # l'amas rocheux de l'entrée de la Gueule (3 × 2 cases, l'ouverture en bas au milieu)
	if _poses.has(case_de(position_px)):
		return false  # un établi ou un feu posé par le joueur
	if is_instance_valid(cabane) and cabane.bloque() and cabane.couvre(case_de(position_px)):
		return false  # les murs de la cabane
	if _liberees.has(case_de(position_px)):
		return true   # rocher cassé, souche arrachée
	return not lettre(position_px) in ["#", "~", "A", "T", "t", "B", "b", "P", "p", "S", "s", "R", "G", "X", "=", "&", "g", "n", "o", "u", "F", "m", "i", "I"]


## La case (sur la grille de la carte) qui contient ce point.
func case_de(position_px: Vector2) -> Vector2i:
	return Vector2i(floori(position_px.x / CASE), floori(position_px.y / CASE))


## Le pied d'un objet posé sur cette case (comme les objets de la carte).
func pied_de(case: Vector2i) -> Vector2:
	return Vector2(case.x * CASE + 8, case.y * CASE + 14)


## Peut-on poser un établi ou un feu sur cette case ? Herbe, terre ou chemin, rien dessus (fiche docs/fiches/etabli.md).
func case_libre(case: Vector2i) -> bool:
	if is_instance_valid(cabane) and cabane.couvre(case):
		return false   # la cabane (même en chantier) : on ne pose rien dessus (sauf un feu sur le plancher, voir Heros)
	var centre := Vector2(case.x * CASE + 8, case.y * CASE + 8)
	if not est_praticable(centre) or lettre(centre) in ["h", "r", "c", ",", "L", "M"]:
		return false
	# Rien de solide ni de récoltable à cet endroit (brindilles, branches tombées, baluchon, autre objet…).
	var forme := RectangleShape2D.new()
	forme.size = Vector2(14, 10)
	var requete := PhysicsShapeQueryParameters2D.new()
	requete.shape = forme
	requete.transform = Transform2D(0.0, pied_de(case) - Vector2(0, 4))
	for trouve in get_world_2d().direct_space_state.intersect_shape(requete):
		if not trouve.collider is Heros:
			return false
	for groupe in ["recoltables", "interactifs"]:
		for objet in get_tree().get_nodes_in_group(groupe):
			if objet.global_position.distance_to(pied_de(case)) < 10.0:
				return false
	return true


## Pose un objet « à poser » (« etabli » ou « feu_de_camp ») sur une case. Renvoie le nœud posé.
func poser(id: String, case: Vector2i) -> Node2D:
	var objet: Node2D
	if id == "etabli":
		objet = Etabli.new()
		objet.zone = self
	else:
		objet = FeuDeCamp.new()
		objet.zone = self
		objet.pose = true
	_placer(objet, pied_de(case))
	_poses[case] = objet
	if _chemins:
		_chemins.set_point_solid(case, true)
	return objet


## Le plan de cabane (fiche docs/fiches/cabane.md) : la case donnée est celle du milieu, au bord avant ;
## les 9 cases doivent être libres, et la case devant la porte praticable (sinon on ne pourrait pas entrer).
func peut_poser_cabane(case: Vector2i) -> bool:
	if is_instance_valid(cabane):
		return false
	var devant_porte := pied_de(case + Vector2i.DOWN) - Vector2(0, 6)
	if not est_praticable(devant_porte) or lettre(devant_porte) == "#":
		return false
	var enclos := get_tree().get_first_node_in_group("troupeaux") as Node2D
	for dy in range(-2, 1):
		for dx in range(-1, 2):
			var c := case + Vector2i(dx, dy)
			if not case_libre(c) or lettre(Vector2(c.x * CASE + 8, c.y * CASE + 8)) == ":":
				return false
			if enclos and enclos.global_position.distance_to(pied_de(c)) < 4 * CASE:
				return false
	return true


func poser_cabane(case: Vector2i) -> Cabane:
	var nouvelle := Cabane.nouvelle(self, case)
	_ajouter_cabane(nouvelle)
	return nouvelle


func _ajouter_cabane(nouvelle: Cabane) -> void:
	cabane = nouvelle
	_monde.add_child(nouvelle)
	cabane_changee()


## La cabane a changé d'étape : avec les murs, Mitis ne peut plus passer par ses cases.
func cabane_changee() -> void:
	if _chemins == null or not is_instance_valid(cabane):
		return
	for dy in range(-2, 1):
		for dx in range(-1, 2):
			var c := cabane.case_avant + Vector2i(dx, dy)
			if _chemins.is_in_boundsv(c):
				_chemins.set_point_solid(c, not praticable_mitis(Vector2(c.x * CASE + 8, c.y * CASE + 8)))


func retirer_cabane() -> void:
	if not is_instance_valid(cabane):
		return
	var ancienne := cabane
	cabane = null
	ancienne.queue_free()
	if _chemins:
		for dy in range(-2, 1):
			for dx in range(-1, 2):
				var c := ancienne.case_avant + Vector2i(dx, dy)
				if _chemins.is_in_boundsv(c):
					_chemins.set_point_solid(c, not praticable_mitis(Vector2(c.x * CASE + 8, c.y * CASE + 8)))


## Un feu de camp posé sur le plancher de cette cabane ?
func feu_sur(la_cabane: Cabane) -> bool:
	for case in _poses:
		if _poses[case] is FeuDeCamp and la_cabane.couvre(case):
			return true
	return false


## Un feu de camp peut-il se poser sur cette case du plancher (sol ou charpente, rien d'autre dessus) ?
func plancher_libre(case: Vector2i) -> bool:
	return is_instance_valid(cabane) and cabane.etape >= Cabane.SOL and not cabane.bloque() \
		and cabane.couvre(case) and not _poses.has(case) and case != cabane.case_avant


func couche_sol() -> Node2D:
	return _sol


func monde() -> Node2D:
	return _monde


func ajouter_au_monde(objet: Node2D) -> void:
	_monde.add_child(objet)


## Pose un piège (fiche docs/fiches/pieges.md) dans la couche du sol : on peut marcher dessus.
func poser_piege(id: String, case: Vector2i) -> Piege:
	var piege := Piege.nouveau(self, id, pied_de(case))
	_sol.add_child(piege)
	return piege


## Une case libérée (rocher cassé, souche arrachée) : on peut y marcher et y poser.
func liberer(case: Vector2i) -> void:
	_liberees[case] = true
	if _chemins:
		_chemins.set_point_solid(case, false)
		var droite := case + Vector2i(1, 0)   # la moitié droite d'un gros rocher se libère avec lui
		if _chemins.is_in_boundsv(droite):
			_chemins.set_point_solid(droite, not praticable_mitis(pied_de(droite) - Vector2(0, 6)))


## Une marque au sol (« trou », « tas_terre ») qui s'en va après ce nombre de jours.
func marquer(image: String, point: Vector2, jours: float) -> MarqueSol:
	var marque := MarqueSol.new(image, jours)
	marque.position = point
	_sol.add_child(marque)
	return marque


## Un coup de pelle sur le sol, à cette case. Renvoie false si on ne peut pas creuser là (eau, objet, trou).
## Au 3e coup sur la même case : un trou (1 jour) ; argile près de l'eau, sinon parfois un ver.
func creuser(case: Vector2i) -> bool:
	if is_instance_valid(_trous.get(case)) or not case_libre(case):
		return false
	if case != _creuse_case:
		_creuse_case = case
		_creuse_coups = 0
	_creuse_coups += 1
	if _creuse_coups < int(Reglages.val("outils", "coups_trou")):
		return true
	_creuse_case = Vector2i(-1, -1)
	var centre := Vector2(case.x * CASE + 8, case.y * CASE + 9)
	_trous[case] = marquer("trou", centre, Reglages.val("outils", "trou_jours"))
	if eau_proche(case, int(Reglages.val("outils", "eau_argile_cases"))):
		EtatJoueur.donner_ou_deposer({"argile": 1}, centre, _monde)
	elif randf() < Reglages.val("outils", "chance_ver"):
		EtatJoueur.donner_ou_deposer({"ver": 1}, centre, _monde)
	else:
		EtatJoueur.message.emit("Rien", Color("B3AC9E"))
	return true


## De l'eau (rivière, gué) à moins de `rayon` cases ?
func eau_proche(case: Vector2i, rayon: int) -> bool:
	for dy in range(-rayon, rayon + 1):
		for dx in range(-rayon, rayon + 1):
			var y := case.y + dy
			var x := case.x + dx
			if y >= 0 and y < carte.size() and x >= 0 and x < largeur() and carte[y][x] in ["~", "n", "g", "o"]:
				return true
	return false


## Retire un objet posé (démonté).
func retirer_pose(objet: Node2D) -> void:
	var case := case_de(objet.position)
	_poses.erase(case)
	if _chemins:
		_chemins.set_point_solid(case, not praticable_mitis(Vector2(case.x * CASE + 8, case.y * CASE + 8)))
	objet.queue_free()


## Mitis peut-elle aller là ? Comme un animal, mais l'eau ne l'arrête pas (fiche docs/fiches/mitis.md).
func praticable_mitis(position_px: Vector2) -> bool:
	if lettre(position_px) in ["~", "n", "g"]:
		return true
	return est_praticable(position_px)


## Un chemin pour Mitis, de `de` à `vers`, qui contourne arbres et rochers : une liste de points (centres des cases).
## AStarGrid2D (outil de Godot) cherche le plus court chemin de case en case. Vide si aucun chemin.
func chemin_mitis(de: Vector2, vers: Vector2) -> PackedVector2Array:
	if _chemins == null:
		_preparer_chemins()
	var depart := Vector2i(floori(de.x / CASE), floori(de.y / CASE))
	var arrivee := _case_libre_proche(Vector2i(floori(vers.x / CASE), floori(vers.y / CASE)))
	if not _chemins.is_in_boundsv(depart) or arrivee == Vector2i(-1, -1):
		return PackedVector2Array()
	# Sa propre case peut être marquée bloquée (elle est au bord d'un arbre) : on la libère le temps du calcul.
	var depart_bloque := _chemins.is_point_solid(depart)
	_chemins.set_point_solid(depart, false)
	var chemin := _chemins.get_point_path(depart, arrivee)
	_chemins.set_point_solid(depart, depart_bloque)
	return chemin


## La case elle-même si Mitis peut y aller, sinon une voisine libre (le héros peut se tenir au pied d'un arbre).
func _case_libre_proche(case: Vector2i) -> Vector2i:
	for decalage in [Vector2i.ZERO, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP,
			Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		var voisine: Vector2i = case + decalage
		if _chemins.is_in_boundsv(voisine) and not _chemins.is_point_solid(voisine):
			return voisine
	return Vector2i(-1, -1)


func _preparer_chemins() -> void:
	_chemins = AStarGrid2D.new()
	_chemins.region = Rect2i(0, 0, largeur(), carte.size())
	_chemins.cell_size = Vector2(CASE, CASE)
	_chemins.offset = Vector2(CASE / 2.0, CASE / 2.0)   # les points du chemin sont au centre des cases
	_chemins.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES   # pas de coin coupé
	_chemins.update()
	for y in carte.size():
		for x in largeur():
			var centre := Vector2(x * CASE + CASE / 2.0, y * CASE + CASE / 2.0)
			_chemins.set_point_solid(Vector2i(x, y), not praticable_mitis(centre))


func _lire_carte() -> void:
	carte = lire_carte(nom)


## Les lignes de la carte d'une zone (fichier texte de game/data/), sans les commentaires.
static func lire_carte(nom_zone: String) -> Array[String]:
	var lignes: Array[String] = []
	var texte := FileAccess.get_file_as_string(ZONES[nom_zone].carte)
	for ligne in texte.split("\n"):
		# Commentaire : « # » suivi d'une espace (les lignes de roche de la grotte, elles, commencent par « # »).
		if ligne.strip_edges() != "" and not ligne.begins_with("# "):
			lignes.append(ligne.strip_edges())
	return lignes


## Un arbre ; « coupable » : la hache peut l'abattre (pas ceux du bord de la carte). Fiche docs/fiches/hache.md
func _placer_arbre(espece: String, taille_arbre: String, pied: Vector2, coupable: bool) -> void:
	var arbre := Arbre.new(espece, taille_arbre)
	arbre.coupable = coupable
	_placer(arbre, pied)


## Les cases d'eau (« ~ ») du bassin qui touche cette case : on part des voisines et on s'étend d'eau en eau.
func _bassin_touchant(bord: Vector2i) -> Array[Vector2i]:
	var cases: Array[Vector2i] = []
	var pile: Array[Vector2i] = [bord]
	var vu := {bord: true}
	while not pile.is_empty():
		var c: Vector2i = pile.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if vu.has(n) or n.y < 0 or n.y >= carte.size() or n.x < 0 or n.x >= largeur() or carte[n.y][n.x] != "~":
				continue
			vu[n] = true
			cases.append(n)
			pile.append(n)
	return cases


func _placer(objet: Node2D, pied: Vector2) -> void:
	objet.position = pied
	_monde.add_child(objet)


func _ajouter_mur(murs: StaticBody2D, rect: Rect2) -> void:
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	forme.shape = rectangle
	forme.position = rect.get_center()
	murs.add_child(forme)
