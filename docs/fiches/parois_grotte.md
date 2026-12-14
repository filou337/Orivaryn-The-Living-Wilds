# Fiche : les parois de la Gueule (dessin des murs de la grotte, carte retouchée)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : décor
**Statut** : validée (2026-12-14)
**Étape** : D

## En une phrase
Les murs de la Gueule (lettre « # », fiche `gueule.md`) deviennent de la **roche naturelle** : bords arrondis et
irréguliers, un dessus de mur visible, de la pierre sombre texturée, des détails (fissures, veines, racines, mousse
près de l'eau, éboulis au pied), sur une carte sans piliers ni murs d'une seule case.

## Ce qui ne va pas aujourd'hui (beta-test n°1, `docs/beta_test/2026-12-14/gueule_eclairee.png`)
- Des **créneaux** : les murs d'une case d'épaisseur ont une face « écrasée » à côté des faces de 2 cases.
- Des **marches d'escalier** à angles droits partout.
- Pas de **dessus** de mur ; la roche pleine est un **noir piqué de points bleus** (on dirait un ciel étoilé).
- Des **piliers et des trous d'une case** au milieu des galeries.

## Apparence
- **Roche pleine** (le dessus, entre les galeries) : de la **pierre sombre texturée** vue d'en haut : blocs et fissures
  en brun-gris très sombre (encre, pierre sombre), sans points bleus.
- **Dessus du mur** : au bord d'une galerie, une **arête de pierre plus claire, un peu bosselée**, avant que la face ne
  descende.
- **Face** : on garde **2 cases de haut** (strates, plus sombre en descendant, ombre au pied).
- **Formes** : **coins arrondis** (angles rentrants et sortants adoucis), **bord irrégulier** (il ondule de 1 à 3
  pixels au lieu de suivre la grille).
- **Détails** :
  - **fissures** plus variées dans les faces (obliques, qui se divisent) ;
  - **veines claires** : quelques traits de pierre claire ou de cristal pâle dans les faces ;
  - **racines** : de temps en temps, des racines qui pendent du haut d'une face (la forêt est au-dessus) ;
  - **mousse près de l'eau** : mousse verte et taches d'humidité sur les parois à moins de 2 cases d'un bassin ;
  - **blocs au pied** : quelques pierres éboulées sur le sol au pied des parois (dessinées sur le sol, elles ne
    bloquent rien).
- Palette : celle de la grotte d'aujourd'hui (encre, pierre sombre, taupe, gris, pierre claire) ; vert mousse de la
  palette maîtresse pour la mousse ; brun kraft pour les racines.

## La carte (`game/data/zone_gueule.txt`)
- **Enlever** les piliers d'une case au milieu des galeries, et **combler** les trous d'une case dans la roche.
- **Épaissir à 2 cases** (ou enlever) les murs d'une seule case d'épaisseur, pour qu'il n'y ait plus de créneaux.
- **Sans changer** les galeries principales, l'ouverture, la couche de Mitis, les bassins, les champignons, les
  stalagmites, les rochers, les lucioles ; toutes les galeries restent reliées à l'ouverture.
- Carte avant / après montrée au porteur avant de l'adopter.

## Comportement / fonctionnement
- Les murs bloquent comme aujourd'hui (la case entière). Les arrondis et le bord irrégulier ne changent que le dessin
  (4 pixels au plus) : la collision reste sur la grille.
- Le dessin est toujours composé par le jeu au chargement (`sol_grotte.gd`), pas de nouvelles images à la main.

## Interactions avec le joueur
- Aucune nouvelle.

## Animations et sons
- Aucun.

## Questions ouvertes
Aucune.

## Décisions (questions du 2026-12-14)
- Roche pleine : pierre sombre texturée.
- Formes : coins arrondis, dessus visible, blocs au pied, bord irrégulier.
- Détails : fissures, veines claires, racines, mousse près de l'eau.
- Carte : retouchée par Claude (piliers et trous d'une case, murs trop fins), avant / après montré.

## Dans le jeu (2026-12-14)
- Carte retouchée (`game/data/zone_gueule.txt`) : 87 cases changées (puis 3 de plus : un bout de mur d'une case
  oublié, en 9-11,22, enlevé), avant / après dans
  `docs/beta_test/2026-12-14/gueule_carte_avant_apres.png`.
- Dessin : `game/scripts/monde/sol_grotte.gd` calcule la forme de la roche au pixel près (`_roche_px` : coins
  arrondis de 4 pixels, bord qui ondule de 2), puis la hauteur au-dessus du sol (`_au_dessus`) : face (32 pixels),
  arête (2 ou 3 lignes), dessus en dalles (`_dessus`). Aperçu validé : `docs/beta_test/2026-12-14/gueule_apres.png`.
- Le dessin prend environ 2,4 s sur PC (2,0 s avant), en arrière-plan au lancement (`cache_sol.gd`).
- `test_cache_sol` attend 5 s de vraie durée (il comptait les images, qui défilent bien plus vite en test).
