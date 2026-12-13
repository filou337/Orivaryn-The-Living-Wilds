extends SceneTree
var f := 0
var h; var e; var z; var T
var etape := 0
var t0 := 0
var petit; var grand; var refuge
func est(n, fichier):
	return n.get_script() != null and n.get_script().resource_path.ends_with(fichier)
func arbre(n):
	return est(n, "arbre.gd") or est(n, "arbre_refuge.gd")
func _initialize():
	change_scene_to_file("res://scenes/main.tscn")
func capture(nom):
	root.get_texture().get_image().save_png("user://captures/" + nom + ".png")
func suivante():
	etape += 1; t0 = f
func au_pied(a):
	h.position = a.position + Vector2(0, 10); h.velocity = Vector2.ZERO; h.regard = "haut"
func coups(n, dt):   # un coup toutes les 50 images
	for i in n:
		if dt == 5 + i * 50: Input.action_press("frapper")
		if dt == 7 + i * 50: Input.action_release("frapper")
func _process(_d) -> bool:
	f += 1
	var dt := f - t0
	if f == 5:
		h = get_first_node_in_group("heros"); e = root.get_node("EtatJoueur"); z = h.zone; T = root.get_node("Temps")
		e.faim = 100.0; e.soif = 100.0; T.secondes = 100.0
		for i in e.sac.size(): e.sac[i] = {}
		e.mains = {"gauche": {}, "droite": {"id": "hache", "quantite": 1}}
		for a in get_nodes_in_group("frappables"):
			if not arbre(a): continue
			if est(a, "arbre_refuge.gd"): refuge = a; continue
			if not a.coupable: continue
			if a.taille == "petit" and a.espece == "chene" and petit == null: petit = a
			if a.taille == "grand" and a.espece == "bouleau" and grand == null: grand = a
		print("coupables : ", get_nodes_in_group("frappables").filter(func(a): return arbre(a) and a.coupable).size(), " / ", get_nodes_in_group("frappables").filter(func(a): return arbre(a)).size())
		suivante(); return false
	# 1. Petit chêne : 3 coups.
	if etape == 1:
		if dt == 1: au_pied(petit)
		coups(3, dt)
		if dt == 50: print("1. après 1 coup : état ", petit.etat, "  coups ", petit._coups_hache)
		if dt == 111: capture("hache_chute")
		if dt == 200:
			print("   après 3 coups : état ", petit.etat, "  bois ", e.quantite("bois"), " (3)  souche visible ", petit._souche.visible, "  tronc visible ", petit._tronc.visible)
			print("   frappable encore ? ", petit.recevoir_frappe())
			suivante(); return false
	# 2. Grand bouleau, sac presque plein : 6 coups → bois, branches, écorces ; le reste en baluchon.
	if etape == 2:
		if dt == 1:
			au_pied(grand)
			for i in e.sac.size():
				if e.sac[i].is_empty(): e.sac[i] = {"id": "pierre", "quantite": 1}
			for i in e.sac.size():
				if e.sac[i].id == "bois": e.sac[i].quantite = 18
		coups(6, dt)
		if dt == 340:
			var bal = []
			for n in z._monde.get_children():
				if est(n, "baluchon.gd"): bal.append(n.contenu)
			print("2. grand bouleau : état ", grand.etat, "  bois ", e.quantite("bois"), " (pile 20 ?)  baluchon ", bal)
			suivante(); return false
	# 3. Arbre-refuge : la hache ne le coupe pas. Poing sur un arbre : pas de coupe.
	if etape == 3:
		if dt == 1: au_pied(refuge)
		coups(7, dt)
		if dt == 330:
			print("3. refuge après 7 coups : ", refuge.etat, "  coups hache ", refuge._coups_hache)
			suivante(); return false
	# 4. Repousse : 3 jours → pousse, 6 jours → petit arbre. Sauvegarde.
	if etape == 4:
		if dt == 1:
			z.sauvegarder()
			var d = load("res://scripts/monde/sauvegarde.gd").lire_zone()
			print("4. sauvegarde arbres : ", d.get("arbres"))
			T.total += 3.1 * T.duree_jour()
		if dt == 5:
			print("   +3 jours : ", petit.etat, " pousse visible ", petit._pousse.visible)
			h.position = petit.position + Vector2(20, 20); h.regard = "bas"
		if dt == 8: capture("hache_pousse")
		if dt == 10: T.total += 3.0 * T.duree_jour()
		if dt == 14:
			print("   +6 jours : petit ", petit.etat, " ", petit.taille, " visible ", petit._tronc.visible, "  grand bouleau → ", grand.etat, " ", grand.taille)
			# Reprise : un arbre restauré depuis la sauvegarde redevient souche.
			var a = grand
			a.restaurer({"coupe_a": T.total - 0.5 * T.duree_jour(), "taille": "grand"})
			print("   restauré (coupé il y a 1/2 jour) : ", a.etat, "  souche ", a._souche.texture.resource_path.get_file())
			h.position = a.position + Vector2(20, 20)
		if dt == 18:
			capture("hache_souche")
			quit()
	return false
