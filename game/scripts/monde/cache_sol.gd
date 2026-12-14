class_name CacheSol
## Les images du sol de chaque zone, dessinées une seule fois par partie lancée, puis gardées en mémoire.
##
## Pourquoi : dessiner le sol pixel par pixel prend environ 1 s sur PC (plus sur téléphone), pour la Lisière comme
## pour la Gueule. Avant, on le refaisait à chaque passage par l'entrée de la grotte : écran noir prolongé.
## Maintenant :
## - la zone où l'on commence est dessinée tout de suite (il faut bien la montrer) ;
## - les autres zones sont dessinées EN ARRIÈRE-PLAN dès le lancement (un « fil » de travail à part, pendant que
##   le jeu tourne : WorkerThreadPool de Godot), voir preparer() ;
## - au passage, on reprend les images déjà faites (si le dessin n'est pas tout à fait fini, on attend la fin).
##
## Le dessin ne dépend que de la carte (le hasard est toujours le même pour une case donnée) : les images gardées
## sont donc toujours justes. Ce qui change en jouant (trous creusés, etc.) est dessiné par-dessus, à part.

## nom de zone → les images du sol (rempli par le dessin, en arrière-plan ou non)
static var _images := {}
## nom de zone → numéro de la tâche en arrière-plan pas encore attendue
static var _taches := {}


## Lance le dessin du sol de cette zone en arrière-plan, s'il n'est pas déjà fait ou en cours.
static func preparer(nom: String) -> void:
	if _images.has(nom):
		return
	var resultat: Array[Image] = []
	_images[nom] = resultat   # la tâche remplit ce tableau ; on ne le lit qu'une fois la tâche finie
	var carte := Zone.lire_carte(nom)
	var sous_terre: bool = Zone.ZONES[nom].sous_terre
	_taches[nom] = WorkerThreadPool.add_task(func(): resultat.append_array(_dessiner(carte, sous_terre)))


## Les images du sol de cette zone : déjà faites, ou on attend la fin du dessin en arrière-plan, ou on les
## dessine maintenant.
static func images(nom: String, carte: Array[String]) -> Array[Image]:
	if _taches.has(nom):
		WorkerThreadPool.wait_for_task_completion(_taches[nom])
		_taches.erase(nom)
	elif not _images.has(nom):
		var resultat: Array[Image] = []
		resultat.append_array(_dessiner(carte, Zone.ZONES[nom].sous_terre))
		_images[nom] = resultat
	return _images[nom]


## Range les tâches finies (Godot demande qu'on « attende » chaque tâche, même finie, avant de quitter).
## Appelée à chaque image par la scène principale et le menu ; ne bloque jamais.
static func ranger() -> void:
	for nom in _taches.keys():
		if WorkerThreadPool.is_task_completed(_taches[nom]):
			WorkerThreadPool.wait_for_task_completion(_taches[nom])
			_taches.erase(nom)


## Attend la fin de toutes les tâches (en quittant la scène : on ne laisse pas de dessin à moitié fait).
static func attendre_tout() -> void:
	for nom in _taches.keys():
		WorkerThreadPool.wait_for_task_completion(_taches[nom])
	_taches.clear()


static func _dessiner(carte: Array[String], sous_terre: bool) -> Array[Image]:
	return SolGrotte.dessiner(carte) if sous_terre else Sol.dessiner(carte)
