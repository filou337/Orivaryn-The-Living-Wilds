# Journal de développement

Une entrée par session ou par semaine : ce qui a été fait, ce qui a été décidé, une capture ou un GIF.

## 2026-12-06

- Étude de faisabilité v0.4 terminée : V1 entièrement en vue de dessus, vue de côté en mise à jour 1.1.
- Mise en place du dépôt : arborescence, projet Godot vide, `CLAUDE.md`, documents de cadrage.

### Décisions (réponses à l'étude)

- Code en français ; Claude écrit l'essentiel, le porteur relit et corrige.
- Le héros est la mascotte « mini-Philippe ». Bases 4 directions générées (`art/export/personnages/heros/`).
- Créature : attaque surprise si on s'approche trop ; frapper avant, roulade, ou arbre-refuge.
- Mort : feu de camp, perte d'objets, malus temporaire dégressif.
- Vue de côté 1.1 : grottes, intérieurs, falaises, sous l'eau.
- Inspirations : Minecraft, Eastward, Celeste.
- Godot 4.7.2 installé (`~/.local/bin/godot`).

### Décisions (suite)

- Vue de dessus **en 3/4**, façon Eastward.
- Titre : **Orivaryn — Hushwild** (Orivaryn = le monde).
- Cheveux du héros : encre le jour, brun kraft la nuit, comme sur le portfolio.
- Parades V1 : frapper, roulade, arbre-refuge ; la garde va dans `plus-tard.md`.
- Mort selon la difficulté : facile (une partie gardée), moyen (tout tombe, récupérable), difficile (tout perdu, malus renforcé).
- Biome V1 : forêt de lisière, ruines, grottes.
- Chaîne Android prête : modèles d'export Godot 4.7.2, SDK Android (~/Android/Sdk, plateforme 36), Java 17, keystore de debug.

### Décisions (contenu de la V1)

- Marche + course ; faune paisible ; personnages secondaires ; ressources qui repoussent ; herbes hautes =
  cachette (si la créature ne l'a pas déjà vu) ; champignons toxiques ; torche qui s'use ; dormir au feu ;
  carte et boussole ; inventaire qui s'agrandit ; météo en V1.
- Créatures : animaux de la forêt (grizzly, sanglier/phacochère, lapin, cerf…) et créatures étranges qui
  craignent la lumière.

### Chiffrage de ces ajouts (à décider)

| Ajout | Heures estimées |
|---|---|
| Faune paisible (lapins, cerfs, oiseaux, poissons, lucioles) | 30–50 |
| Personnages secondaires (survivant, marchand, échanges simples) | 30–50 |
| Animaux dangereux : chaque espèce en plus | 20–40 |
| Météo (pluie, brouillard) | 15–25 |
| Carte et boussole | 15–25 |
| Dormir, repousse, cachette, champignons toxiques, usure de la torche, sacs | 25–40 |
| **Total (avec sanglier + grizzly)** | **~155–270** |

V1 : ~480–720 h → **~635–990 h**. Play Store : ~550–850 h → **~700–1 100 h**, soit environ
**3 à 4 ans à 6 h/semaine** (au lieu de 2,5) ou **~2 ans à 10 h/semaine**. La démo ne change pas.

### Proposition : les 3 zones extérieures

1. **La Lisière** : clairière, rivière claire, ruines effondrées, baies. Zone calme d'apprentissage ;
   lapins, cerfs. Grotte 1 : **la Gueule**, peu profonde.
2. **Le Bois-Noir** : forêt profonde dont la canopée cache le soleil ; sombre même le jour, torche utile
   en surface, brouillard fréquent, champignons (dont toxiques), sangliers. Intérieur 2 : **le Sanctuaire
   des Veilleurs**, ruine enterrée.
3. **Le Marais des Brumes** : de l'eau partout mais non potable, il faut la faire bouillir au feu ; sol qui
   ralentit, brouillard, créatures nocturnes. Grotte 3 : **les Racines**, sous un arbre géant ; la fin.

Chaque zone met à l'épreuve une ressource différente : la Lisière apprend, le Bois-Noir joue sur la
lumière et la peur, le Marais sur la soif.
Alternative pour la zone 3 : **les Crêtes**, falaises venteuses, peu d'eau et de nourriture, grizzly, vue
sur toute la région ; elle préparerait la vue de côté des falaises (1.1).

### Décisions (suite)

- Zones validées : Lisière → Bois-Noir → Marais des Brumes.
- Sanglier en V1, grizzly après. Chasse et pêche en V1.
- Créature cachée : dans la démo en version simple (rôder, attaque surprise, fuir la lumière), complexifiée ensuite par étapes.

## 2026-12-06 (suite) — build n°1 du prototype

- Fiches validées : déplacement du héros, cycle jour/nuit, lapin, oiseau, build n°1. Bleu nuit #2E3A55 ajouté à la palette.
- Code : héros libre 8 directions avec élan, marche/course, caméra lissée en avance ; zone de test lue depuis
  `game/data/zone_test.txt` ; arbres et rochers (formes provisoires) avec passage devant/derrière ; rivière
  infranchissable ; cycle jour/nuit de 20 min (T pour accélérer) avec fondu des cheveux et icône soleil/lune ;
  lapins qui fuient et reviennent ; oiseaux qui s'envolent ; joystick flottant et bouton course.
- Tous les réglages dans `game/data/reglages.json`.
- Vérifié par test automatique : vitesses 56 / 96 px/s, arrêt < 0,1 s, eau bloquante, lapin alerté à 4 cases en
  marchant, faune absente la nuit. Captures jour / crépuscule / nuit contrôlées.
- Exports PC (Linux) et Android (APK debug signé) réussis. Reste : tester sur le téléphone.
- 2026-12-06 : sol de la Lisière (herbe, sous-bois automatique, chemins, détails, herbes hautes, bûches), mauve ajouté à la palette.
- 2026-12-06 : eau et berges (profondeur, courant animé, berges, gué, roseaux, nénuphars, rochers dans l'eau), rampe bleu-vert ajoutée à la palette.
- 2026-12-06 : lapin redessiné dans le style du héros (2 pelages, repos, broute, alerte, bond).
- 2026-12-06 : oiseau (moineau mâle et femelle : repos, picore, sautille, vol). Fin de la série décors + animaux.
- 2026-12-06 : récolte à la main (cailloux, brindilles, roseaux, herbes hautes, champignons), sac de 8 places, repousse, police pixel maison.
- 2026-12-06 : jauges de survie (vie, faim, soif), boire à la rivière avec risque de maladie, manger depuis le sac, buisson à baies, mort provisoire.
- 2026-12-06 : feu de camp (allumer, nourrir, lumière, soin), mort selon la difficulté (baluchon, malus de vie max), sauvegarde et chargement automatiques.
- 2026-12-06 : préparation des tests — checklist à jour, bouton « Nouvelle partie » dans le sac, icône main au bord de l'eau corrigée, builds n°2 PC et Android, protocole de test ; une partie neuve commence 2 min avant le soir.
- 2026-12-06 : jambes du héros redessinées (16 × 18, pantalon kraft, chaussures encre, genoux qui plient) ; builds refaits.
- 2026-12-06 : menu Paramètres (engrenage, Échap/P, pause) : difficulté, gaucher, boutons tactiles, plein écran, taille d'interface, horloge, vibrations, nouvelle partie.
- 2026-12-06 : police : symboles < > ( ) ajoutés ; menu Paramètres avec flèches < valeur >.
- 2026-12-07 : checklist détaillée docs/checklist.txt (par partie, zone et catégorie ; fiche / dessin / jeu / test ; dates, commits, compteurs, tes tâches, questions) ; remplace checklist.md.
- 2026-12-07 : décisions : police libre (OFL) pour la démo, jauges actuelles = finales ; ajoutés à la checklist : Entrée pour les Paramètres, changer les touches.
- 2026-12-07 : Entrée ouvre les Paramètres et valide la ligne choisie.
- 2026-12-07 : changement des touches du clavier dans les Paramètres (deux touches par commande, échange, touches réservées).
- 2026-12-07 : marche corrigée (membres qui se détachaient de profil) ; vraie animation de course + poussière ; dash noté pour la démo.
- 2026-12-07 : dash (3 cases, C / bouton >>>, recharge 1 s, fantômes, traits, poussière).
- 2026-12-07 : roulade (C à l'arrêt, 2 cases, invulnérable, relevé, recharge 0,8 s).
- 2026-12-07 : C en marchant (ou immobile) = roulade dans le sens de la marche ; C en courant = dash.
- 2026-12-07 : menu principal (forêt en fond, difficulté au départ, retour au menu) et titre dessiné (lierre, lucioles).
- 2026-12-07 : concept de la créature validé : Mitis (bête mystérieuse qui chasse au bruit, bond surprise, craint la lumière).
- 2026-12-07 : apparence de Mitis (3 directions, 5 animations, yeux à part) et de son oiseau (rôle selon la difficulté).
- 2026-12-07 : instinct (voile côté Mitis, pâleur, « ! », cœur + vibration ; F8 = Mitis fantôme pour tester). Sons à venir.
- 2026-12-07 : chiffres de Mitis et de son oiseau validés (ouïe, vitesses, signal, bond, dégâts, retour) et écrits dans les réglages.
- 2026-12-07 : Mitis version simple codée (rôde, écoute, signal, bond, roulade esquive, feu = refuge, yeux la nuit ; F8 pour tester).
- 2026-12-07 : Mitis agrandie (32 × 24, épaules massives, griffes, crête plus haute).
- 2026-12-07 : oiseau de Mitis codé (yeux en facile, piqué en moyen, les deux en difficile).
- 2026-12-07 : frappe codée (bâton, F + bouton poing) : Mitis au signal, oiseau en piqué, lapin → viande crue, buissons et herbes.
- 2026-12-07 : récolte progressive (tenir Action), branches des arbres (3 coups), l'appel de Mitis le soir (10-20 s plus tard).
- 2026-12-07 : Mitis libre (chemin, eau, poursuite 30/45/60 s, le feu la fait reculer 3-5 s).
- 2026-12-07 : arbre-refuge (3 sur la carte) : grimper, perché, redescendre ; Mitis tourne au pied ; l'oiseau peut encore piquer.
- 2026-12-07 : indices de Mitis : oiseaux qui fuient, buissons qui tremblent la nuit, yeux qui clignent, empreintes sur les chemins (1 jour).
- 2026-12-07 : torche et mains : branche allumée au feu (appui long), tenue en main, 3 min, halo ; Mitis tourne autour à 3 cases ; fabrication et établi notés pour la suite.
- 2026-12-07 : fabrication à la main : écorce de bouleau, onglet Fabriquer du sac, torche / corde / bâton taillé (frappe à 2 cases).
- 2026-12-07 : l'établi : fabriqué à la main, posé avec un fantôme (papier / abricot), démontable ; onglet « Établi » avec 12 recettes (feu de camp à poser, hache, pioche, pic, couteau, pelle, planche, cordes, colle, gourde, torche longue) ; outils nécessaires non consommés.
- 2026-12-07 : sac ouvert, les commandes tactiles (joystick, boutons) disparaissent sauf le bouton du sac : « Fabriquer » ne déclenche plus l'élan ou la course.
- 2026-12-07 : la hache coupe les arbres : 3 / 6 coups, chute, bois (+ branches, écorces), souche, pousse à 3 jours, petit arbre à 6 ; pas les refuges ni le bord.
- 2026-12-07 : pioche (rochers → pierres, silex ; éclats, case libre), pic (silex, 3 puis se reforme en 2 jours), pelle (arracher les souches, creuser : argile près de l'eau, sinon parfois un ver) ; sac ouvert : plus de commandes tactiles.
- 2026-12-07 : cerf et biches : une harde (lettre D), broute à l'aube et au crépuscule, couchée le jour ; se fige, le cerf tape du pied, fuite en bonds ; fuit Mitis ; empreintes de sabots.
- 2026-12-07 : loups : une meute de 2 ou 3 (lettre W), dort le jour, hurle au crépuscule (arcs à l'écran), rôde la nuit ; suit, gronde (sauf difficile), charge et mord ; feu, torche, refuge et 2 coups la repoussent ; part quand Mitis approche.
- 2026-12-07 : loup redessiné plus détaillé (tête pixel par pixel, pelage en 4 gris, crocs au grognement, queue touffue).
- 2026-12-07 : ours brun : défend son coin (lettre U), mange les baies (buisson vidé), pêche, dort la nuit ; se dresse, grogne, fausse charge, fixe, charge si on insiste ; feu, torche, refuge ; grogne vers Mitis puis part ; empreintes et griffures.
- 2026-12-07 : moutons ensauvagés et ancien enclos de murets : méfiants, apprivoisés avec des baies, tondus au couteau (laine, 2 laines = 1 corde), bêlent quand un prédateur approche ; la nuit les loups peuvent en tuer un sans feu près de l'enclos ; agneaux ; sauvegardés.
- 2026-12-07 : ours plus agressif selon la difficulté : entrer dans son coin le fait charger (sans fausse charge), il recharge tant qu'on y reste (2 ou 3 charges) ; troupeau : plus d'erreur en reprenant une partie sauvegardée.
- 2026-12-07 : poids des coups : recul, arrêt sur image, tremblement, flash blanc, poils et poussière, premiers sons (Kenney CC0) ; le héros touché a le bord de l'écran rouge, il est sonné puis invulnérable, et l'ours le fait tomber ; volume des effets et tremblement dans les paramètres.
- 2026-12-07 : poids des coups, retouche : les appuis ne sont plus gardés pendant l'arrêt sur image (Godot les lit déjà, ils comptaient deux fois) ; le coin de l'ours sur le grand chemin est gardé exprès ; kanban : armes, pièges, cabane.
- 2026-12-07 : armes et chasse (1re partie) : lance à l'établi (portée 3, dégâts 4), dégâts selon l'arme, vie des bêtes, coup par surprise ×2 ; loups, cerfs, ours et moutons tuables ; dépeçage au couteau (peaux, viande, bois de cerf, graisse) ; corps et os qui disparaissent en 1 jour, bêtes de retour en 5 jours ; l'ours blessé fuit 2 jours ; cerfs approchables dans les herbes hautes.
- 2026-12-07 : armes et chasse (2e partie) : l'arc (tenir Frapper pour bander, relâcher pour tirer, aide à la visée), trois arcs de plus en plus forts et silencieux (simple, renforcé, de chasseur), flèches à fabriquer, à ramasser (1 sur 3 cassée sur une bête), l'arc prend les deux mains ; surprise ×2 sur les moutons (oubli de la 1re partie).
- 2026-12-07 : les pièges : collet et assommoir (un lapin certaines nuits, volé par les loups ou l'ours s'il n'est pas relevé), fosse à pieux creusée à la pelle, mâchoires ; bêtes retenues qu'on peut achever, appât qui attire loups et ours la nuit, le héros qui court tombe dans la fosse ; « clac » ; on reprend ses pièges. Tests récupérés après la perte du dossier temporaire.
- 2026-12-07 : la cabane : plan à poser (3 × 3 cases), sol, charpente, murs, toit, cheminée ; matériaux déposés puis construits à la hache ; feu de camp sur le plancher (2 fois plus long) ; dedans : à l'abri des bêtes, panneau avec une petite vue de côté de l'intérieur, dormir jusqu'à l'aube, coffre de 16 places, feu de cheminée et fumée, allumer une torche ; Mitis gratte aux murs la nuit (pas si le feu brûle) ; réapparition à la porte ; démontage à la pioche. Les tests sont maintenant dans outils/tests/.
- 2026-12-07 : cuisine et soins : au feu, tenir Action cuit viande, champignons, baies, ver (un morceau toutes les 4 s, une rangée de choix s'il y a plusieurs choses, la broche) ; bouton « Cuire » à la cheminée ; la gourde (3 gorgées) remplie à la rivière, bouillie au feu, bue depuis le sac ; le bandage (+25 vie en 10 s, arrêté en courant, en frappant, touché).
- 2026-12-13 : sauvegarde d'interruption : quand le téléphone met le jeu en arrière-plan (appel, autre appli) ou qu'on ferme la fenêtre au PC, une « reprise » garde tout et la place du héros ; au relancement on repart sur place, puis elle est effacée (pas de téléport) ; au retour dans le jeu, pause dans les Paramètres ; test_reprise (24 tests au vert). Checklist : la hache cochée (oubli du 2026-12-07).
- 2026-12-13 : passage vers la Gueule (étape 1) : fiches passage_grotte.md et gueule.md validées (grande grotte, presque noire, lucioles farouches, bassins qui luisent, eau, silex, pied-pâle et luisant, Mitis y dort le jour) ; l'entrée au nord-est (amas rocheux dessiné), on entre en marchant dans l'ouverture, fondu au noir ; chaque zone garde son état, sauvegarde v2 (les deux zones ; l'ancienne se relit) ; mort et reprise d'une zone à l'autre ; plan de la Gueule avec un sol provisoire ; test_passage (25 tests au vert). Cachette de Mitis déplacée à l'est de l'entrée (plus loin des loups).
- 2026-12-13 : passage, retouches après relecture : la salle des bassins bouchait la Gueule (toute la branche est inaccessible) : le bassin n'occupe plus que le milieu de la salle, avec un anneau de sol ; test_passage vérifie que toute la grotte se rejoint à pied, passe l'entrée avec les vraies touches et frappe un rocher dans la grotte ; un rocher qui bloquait la sortie de la grotte a été décalé ; cachette provisoire de Mitis à 4 cases de l'arrivée ; un dernier feu démonté est oublié.
- 2026-12-13 : la Gueule, étape 2 (décor et obscurité) : presque noir sous terre, petit halo autour du héros ; parois vues de face sur 2 cases, sol en morceaux de 10 × 10 cases (peu de lumières par morceau), flaques ; stalagmites (petite, grande ; generer_grotte.py) ; jour par l'ouverture en éventail (bleu sombre la nuit) ; 10 nuées de lucioles farouches (s'éteignent si l'on court, dashe ou frappe à moins de 3 cases, se rallument après 5 s de calme) ; 2 bassins qui luisent (lettre « % » au bord) et 2 petits bassins noirs ; test_gueule_decor (26 tests au vert). Choix validés de l'étape 1 notés dans passage_grotte.md.
- 2026-12-14 : la Gueule, étape 3 (ce qu'on y trouve) : l'eau des bassins est propre (bue ou mise en gourde, jamais malade) ; pied-pâle (+15 faim, 2 → 1 champignons grillés) et luisant (toujours malade, ne nourrit pas, même grillé ; il éclaire un peu), 2 par touffe, repousse 3 jours, 5 touffes dans chacun des deux coins humides ; dessins generer_champignons_grotte.py ; test_gueule_contenu (27 tests au vert).
- 2026-12-14 : la Gueule, étape 4 (Mitis) : une seule Mitis pour les deux zones ; le jour elle dort dans sa couche au fond de la Gueule (creux, os, empreintes ; pose endormie dessinée), son oiseau dort aussi, un bruit vif la réveille (courir, dasher, frapper, récolter), puis elle retourne dormir ; au crépuscule elle sort, à l'aube elle rentre, par l'ouverture (on peut la croiser ; elle chasse si elle entend) ; la nuit elle rôde autour de l'entrée (plus de cachette dehors) ; la nuit, elle suit le héros qui passe l'ouverture à moins de 6 cases, 2 à 3 s après lui, et ressort quand elle perd sa trace ; test_gueule_mitis (28 tests au vert). La Gueule est finie. Un feu dans l'entrée ne l'empêche pas de passer (choix du porteur).
- 2026-12-14 : passage plus rapide : le sol de chaque zone n'est plus dessiné qu'une fois par partie lancée (cache_sol.gd) ; celui de l'autre zone se dessine en arrière-plan dès le menu ou le lancement ; un passage prend ≈ 25 ms au lieu de ≈ 1 s sur PC ; test_cache_sol (29 tests au vert).
- 2026-12-14 : sons, lot 1 (fiche sons.md validée) : ambiances forêt jour / nuit / grotte en fondu (aussi au menu), pas selon le sol, feu qui crépite, cœur de l'instinct (sur le battement existant), Mitis (frôlement, souffle, cri, fuite, respiration endormie) ; réglage « Volume de l'ambiance » ; sons fabriqués par art/outils/generer_sons.py + pas Kenney CC0 ; test_sons (30 tests au vert). Commit eb00ba9.
- 2026-12-14 : outils : graphify (graphe du projet dans graphify-out/, non versionné ; .gd lus comme texte, images et sons écartés ; section et crochets dans CLAUDE.md et .claude/settings.json) ; mode ponytail inscrit dans CLAUDE.md.
- 2026-12-14 : beta-test n°1 (cartes complètes, planches d'animation, sonde des collisions, suivi des animaux, relecture) : rapport docs/beta_test/2026-12-14.md ; idées du porteur (creuser, nager, grand monde, grottes) dans plus-tard.md.
- 2026-12-14 : sac, le clic choisit et le survol entoure (bug de Fabriquer, beta-test n°1 point 1) ; les tests partent d'une partie neuve ; test_sac_clic (788ec58).
- 2026-12-14 : cliquer ou toucher un objet à portée = Action dessus (fiche clic_objets.md validée ; « Trop loin » ; beta-test n°1 point 2) ; test_clic_objets (855ed4a).
- 2026-12-14 : collisions, la carte des animaux suit le décor (moitié droite du gros rocher, amas de l'entrée de la Gueule, rangée du haut ; beta-test n°1 point 3) ; test_collisions, test_outils vérifie le gros rocher cassé.
- 2026-12-14 : muret de l'enclos redessiné selon ses voisins (côtés en bande continue vue d'en haut, coins, haut irrégulier sans creux, bouts de brèche en escalier, pierres tombées, herbe au pied ; fiche muret.md ; beta-test n°1 point 4, première moitié).
- 2026-12-14 : parois de la Gueule en roche naturelle (carte sans piliers ni créneaux ; dessus en dalles sombres, arête claire, coins arrondis, bord qui ondule, fissures, veines, racines, mousse près de l'eau, éboulis ; fiche parois_grotte.md ; beta-test n°1 point 4 fini) ; test_cache_sol attend 5 s réelles ; test_collisions vérifie la carte de la Gueule.
- 2026-12-14 : **nouvelle tournure** : le jeu s'appelle **Clairsève** (logo redessiné, sans sous-titre ; projet Godot, export, identifiant Android com.clairseve.jeu, dossier des sauvegardes « Clairsève », ta partie copiée dedans) ; plus de créature cachée : vision, périmètre, CLAUDE.md, README, checklist, kanban, plus-tard remis à jour (survie, exploration, intrigue, ombre et lumière, nature, épreuves ; l'instinct gardé pour les animaux).
- 2026-12-14 : **Mitis retirée du code** (étape 2 de la nouvelle tournure) : Mitis, son oiseau, sa couche, ses indices (oiseaux qui la fuient, buissons qui frissonnent, empreintes de griffes), ses sons, ses images, son générateur, la touche F8 et 5 tests ; les loups, l'ours, le cerf et les moutons ne réagissent plus à elle ; l'instinct (jauge, voile, cœur, « ! ») reste mais ne monte plus (fiche pour les animaux à faire) ; arbre-refuge, roulade et empreintes des animaux gardés ; réglages nettoyés ; fiches marquées « retirée » ; la vraie sauvegarde se charge sans erreur.
- 2026-12-14 : **instinct face aux animaux dangereux** (fiche instinct.md refaite et validée) : il monte quand des loups (qui suivent, grondent, chargent, attendent) ou l'ours (dressé, qui grogne, fixe, charge, défend son coin, attend au feu, secoue l'arbre) menacent le héros, selon la distance (10 / 8 / 6 cases selon la difficulté) ; d'un coup à 100 juste avant une charge ; à l'abri (feu, torche, perché, cabane), jamais plus de 70 ; le héros tourne de nouveau la tête vers l'animal ; test_instinct.
- 2026-12-14 : fiche **intrigue.md** validée (le cadre) : ton lumineux et chaleureux ; textes trouvés, pensées du héros, humains rencontrés, lieux qui racontent ; chapitres liés aux lieux ; quelques fins ; français puis anglais. Point de départ et ruines : plus tard. La ligne « histoire des veilleurs » (ancien jeu) de la checklist est remplacée.
- 2026-12-14 : fiche **epreuves_enigmes.md** validée (le cadre) : une épreuve obligatoire par chapitre (nature déchaînée, passage difficile, animal, choix difficile), échec = mort normale, météo à voir plus tard ; beaucoup d'énigmes (lumière et ombre, mécanismes des ruines, observation de la nature, textes et indices), aide selon la difficulté. Checklist : 2 éléments ajoutés à la démo (premier chapitre ; première épreuve et premières énigmes).
- 2026-12-14 : vérification du nom « Clairsève » : aucune marque ni aucun jeu de ce nom trouvé par recherche web (Steam, itch.io compris) ; les registres INPI, TMview et EUIPO ne se lisent pas automatiquement (refus, page JavaScript, connexion coupée) : à vérifier à la main.
- 2026-12-14 : **course du héros penchée** (beta-test, point 5 ; fiche course_heros.md mise à jour) : de profil, la tête part en avant en escalier et les bras balancent sur 2 pixels ; de face et de dos, la tête rentre dans les épaules au contact du sol ; planches jour et nuit régénérées (generer_jambes_heros.py), seules les courses changent.
- 2026-12-15 : **marche du loup** refaite (fiche cycle_marche.md validée ; beta-test, point 6) : 6 images au lieu de 4, pattes en diagonale qui se lèvent, se replient et se posent (foulée et levée de 3 pixels), corps, tête et queue qui balancent ; même durée de pas (0,093 s par image) ; la nuit, les yeux suivent la tête image par image ; course inchangée ; test_loup vérifie 6 images et 6 positions des yeux.
- 2026-12-15 : **marche de l'ours** refaite (section validée dans cycle_marche.md ; beta-test, point 6) : 6 images, lourde et lente (foulée de 2 pixels, patte levée de 1,5 pixel), pattes en diagonale, bosse qui roule, tête basse qui balance, ventre qui ballotte ; même durée de pas (0,12 s par image) ; charge et autres animations inchangées ; test_ours vérifie les 6 images.
- 2026-12-15 : **beta-test n°2 (profond)** : données, cartes jour/nuit, sonde des collisions (2 zones) et des bêtes (jour, nuit, grotte), 6 parties au hasard (24 min), sauvegarde → rechargement (0 différence), interface 20:9 ; aucune erreur ni fuite ; trouvés : **le héros nourri ne meurt jamais d'un coup** (vrai bug, cause trouvée), le cerf glisse (pas d'animation de marche), loups qui suivent sans fin (question), grotte sans vie, restes de la créature dans la checklist ; rapport docs/beta_test/2026-12-15.md, scripts gardés dans 2026-12-15/scripts/.
- 2026-12-15 : **coup mortel corrigé** (beta-test n°2, point 2.0) : la mort se décide dès que la vie tombe à 0 (EtatJoueur.modifier_jauges), la vie qui remonte ne sauve plus le héros nourri ; test_coup_mortel.
- 2026-12-15 : beta-test n°2, points 2.6 et 2.5 : restes de la créature retirés de la checklist (recomptée : Partie 2 34/65, Partie 3 12/56) ; pilier de la Gueule retouché (case du haut retirée, silex décalé).
- 2026-12-15 : **loups et héros immobile** (beta-test n°2, point 2.3 ; loup.md) : après 30 s de suivi (immobile_s), le plus proche s'avance et gronde ; le héros tient bon → la meute repart ; il fuit (course, roulade) → charge ; test_loup_immobile.
- 2026-12-15 : **marche du cerf et des moutons** (cycle_marche.md ; beta-test n°2, points 2.1 et 2.2) : le cerf et la biche ont enfin une marche (6 images, pas hauts et fins, tête et bois qui balancent, queue qui bat) et la harde la joue en avançant au lieu de glisser en « repos » ; brebis, bélier, agneau, tondus ou non : 6 images (petits pas, laine qui ballotte, tête qui balance, l'agneau sautille), même durée de pas (0,107 s par image) ; l'agneau mort inchangé ; test_cerf et test_mouton vérifient les 6 images et la marche de la harde.
- 2026-12-23 : **analyse profonde** (docs/beta_test/2026-12-23.md) et petites corrections : bouton « Fabriquer » de l'établi hors de l'écran (au doigt, on ne pouvait rien y fabriquer), boutons Courir et Élan sans dessin, messages superposés ou illisibles dans la grotte, F9 et T coupés dans le jeu publié, état des objets gardé dans le baluchon, sauvegarde écrite à côté puis renommée ; les tests ont chacun leur dossier de données et tournent 3 à la fois ; test_sauvegarde_sure, test_sac_tactile renforcé (32 tests, aucun échec). Écrits : passation.md, fiche enigmes_demo.md (**à valider**). Commit 5220b00.
- 2026-12-23 : **difficulté relevée** (validée ; facile inchangé) : moyen et difficile, loup 20 / 28, ours 35 / 50, eau de rivière 15 % / 25 % de risque, faim et soif 50 / 30 après la mort (au lieu de pleines) ; moyen seulement, vie maximale 60 et malus 4 min après la mort ; énigmes rangées dans le kanban pour plus tard.
- 2026-12-23 : **lecture des quatre articles** de docs/inspi_sci/ : huit idées dans docs/idees_recherche.txt (rien de codé) ; « Reste appuyé » quand on lâche Action trop tôt en récoltant (test_recolte : son étape 1 ne vérifiait rien, réparée) ; fiche enigmes_demo.md corrigée (échecs utiles et non punis, toujours **à valider**) ; protocole de test complété (un mot d'humeur pendant la partie, pourquoi quitter le chemin).
- 2026-12-23 : décisions : **quatre signes** des Veilleurs dans tout le jeu, stèles qui aident après une erreur (facile et moyen), **rocher frappé sans le bon outil** : choc sourd et message, sauf si une bête menace (test_outils) ; fiche **pile_pierres.md** écrite (**à valider**) ; PDF de inspi_sci/ ignorés par git.
- 2026-12-25 : **vue de côté** demandée par le porteur (à des endroits précis, au choix du joueur ; énigmes, bêtes et objets cachés ; la cabane d'abord ; saut, escalade, chute qui blesse) : fiche vue_de_cote.md écrite et validée (cabane sans bêtes, chute qui peut tuer, meubles fabriqués par le joueur : fiche meubles_cabane.md validée), rangée dans le kanban après la démo ; rien de codé.
