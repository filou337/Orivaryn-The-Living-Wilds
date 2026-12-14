extends SceneTree
## Teste le cache du sol (game/scripts/monde/cache_sol.gd) : au lancement, le sol de l'autre zone se dessine en
## arrière-plan ; ensuite chaque passage reprend les images gardées (rapide) ; les images sont les mêmes que si on
## les dessinait maintenant.
var f := 0
var echecs := 0
var C
var debut := 0

func _initialize():
	change_scene_to_file("res://scenes/main.tscn")

func verifier(nom: String, ok: bool) -> void:
	print(("ok      " if ok else "ÉCHEC   ") + nom)
	if not ok:
		echecs += 1
		push_error("SCRIPT ERROR (test) : " + nom)

func zone(): return current_scene._zone

func _process(_d) -> bool:
	f += 1
	if f == 3:
		C = load("res://scripts/monde/cache_sol.gd")
		verifier("au lancement : le sol des deux zones est gardé ou en cours", C._images.has("lisiere") and C._images.has("gueule"))
		debut = Time.get_ticks_msec()
	# 5 s de vraie durée (les tests tournent plus vite que 60 images par seconde : on ne compte pas les images)
	if debut > 0 and Time.get_ticks_msec() - debut >= 5000:
		debut = 0
		verifier("le dessin en arrière-plan est fini et rangé", C._taches.is_empty() and C._images["gueule"].size() == 24)
		var t := Time.get_ticks_msec()
		current_scene._changer_zone("gueule", "entree")
		var duree_gueule := Time.get_ticks_msec() - t
		t = Time.get_ticks_msec()
		current_scene._changer_zone("lisiere", "entree")
		var duree_lisiere := Time.get_ticks_msec() - t
		print("   passages : gueule %d ms, lisière %d ms" % [duree_gueule, duree_lisiere])
		verifier("un passage prend moins de 300 ms (avant : environ 1 s)", duree_gueule < 300 and duree_lisiere < 300)
		# les images gardées sont exactement celles qu'on dessinerait maintenant
		var Z = load("res://scripts/monde/zone.gd")
		var neuves: Array = load("res://scripts/monde/sol_grotte.gd").dessiner(Z.lire_carte("gueule"))
		var pareilles: bool = neuves.size() == C._images["gueule"].size()
		for i in neuves.size():
			pareilles = pareilles and neuves[i].get_data() == C._images["gueule"][i].get_data()
		verifier("les images gardées sont les bonnes", pareilles)
		print("FIN : " + ("tout est bon" if echecs == 0 else str(echecs) + " échec(s)"))
		quit(1 if echecs else 0)
	return false
