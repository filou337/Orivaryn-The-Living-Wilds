# Fiche : le muret de l'ancien enclos (morceaux selon leurs voisins)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : décor
**Statut** : validée (2026-12-14)
**Étape** : D

## En une phrase
Le muret de pierres sèches de l'enclos des moutons (lettre « m », fiche `mouton.md`) se lit comme **un seul mur
continu vu d'en haut**, vieux et abîmé, au lieu d'une pile de blocs.

## Ce qui ne va pas aujourd'hui (beta-test n°1, `docs/beta_test/2026-12-14/enclos.png`)
- Les côtés gauche et droit sont des blocs empilés, chacun avec son dessus moussu et sa face.
- Le bloc « écroulé » du mur du fond fait un creux.
- La brèche du sud : le mur s'arrête net, rien ne montre une ruine.

## Apparence
Chaque morceau choisit son dessin selon les murets voisins (dessus, dessous, gauche, droite) :
- **Mur qui va de gauche à droite** (mur du fond, morceaux du bas) : comme aujourd'hui, **1 case de haut** : un
  dessus clair et moussu, la face en pierres. 2 dessins qui alternent, et un 3e au **haut irrégulier** (1 à 3 pixels
  plus bas par endroits, **sans creux** : il remplace le bloc écroulé).
- **Mur qui descend** (côtés gauche et droit) : une **bande de pierres vue d'en haut, continue**, du mur du fond
  jusqu'en bas, sans coupure ni dessus répété. Environ 10 pixels de large, au milieu de la case.
- **Coins** : la bande du côté part du dessus du mur du fond ; en bas, elle rejoint le dessus du mur du bas. Seul le
  bas d'un mur montre sa face.
- **Bouts de la brèche** (les 2 morceaux qui bordent la brèche du sud) : le muret **descend en escalier** vers la
  brèche au lieu de s'arrêter net, avec **quelques pierres tombées au sol** à côté (on marche dessus, elles ne
  bloquent pas).
- **Partout** : un peu plus de mousse sur le dessus, et des **touffes d'herbe au pied** du mur.
- Palette : celle d'aujourd'hui (pierres grises et claires, joints sombres, mousse verte, contour encre).

## Où on le trouve
- L'enclos de la Lisière (6 × 4 cases, brèche de 2 cases au sud). La carte ne change pas.

## Comportement / fonctionnement
- Il bloque toujours le passage (héros, animaux, Mitis) : la case entière pour la carte des animaux.
- Pour le héros, le côté qui descend bloque **la largeur de la bande** (comme un tronc d'arbre), pour qu'on ne bute
  pas dans l'herbe à côté.
- Les pierres tombées ne bloquent rien.

## Interactions avec le joueur
- Aucune nouvelle (fermer la brèche avec des planches reste dans `plus-tard.md`).

## Animations et sons
- Aucun.

## Questions ouvertes
Aucune.

## Décisions (questions du 2026-12-14)
- Côtés : dessus continu, vu d'en haut. Hauteur : on garde 1 case.
- Ruine : pierres tombées, bouts qui descendent, haut irrégulier, mousse et herbes.
- Le bloc écroulé du fond est remplacé par un morceau au haut irrégulier, sans trou.
- Dessins : `art/outils/generer_mouton.py` (fonction `muret`), aperçu à valider avant de les mettre dans le jeu.

## Dans le jeu (2026-12-14)
- `game/scripts/monde/muret.gd` choisit le morceau selon les voisins que `zone.gd` lui passe ; images
  `game/assets/sprites/decors/muret/muret_<morceau>.png` (18 × 37) et `pierres_tombees.png`.
- Morceaux : `droit_1`, `droit_2`, `irregulier` (1 sur 5 des morceaux droits), `bout_d` / `bout_g`, `cote`,
  `coin_g` / `coin_d`, `coin_bas_g` / `coin_bas_d`, `fin` (pas encore sur la carte).
- Aperçu validé : `docs/beta_test/2026-12-14/enclos_apres.png`.
