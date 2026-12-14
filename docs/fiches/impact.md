# Fiche : le poids des coups (impact)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système (sensation de jeu) · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : frappe.md, mitis.md, loup.md, ours.md, mouton.md, hache.md, pioche_pelle.md, roulade.md.

## En une phrase
Chaque coup se sent : la cible recule, le jeu se fige un instant, l'écran tremble, la cible clignote, des
morceaux s'envolent selon la matière, et on entend le choc. Quand c'est le héros qui est touché, le bord de
l'écran rougit, il est sonné, et le coup de l'ours le fait tomber.

## Quand le héros frappe
| Cible | Recul | Arrêt sur image | Tremblement | Flash | Morceaux | Son |
|---|---|---|---|---|---|---|
| Loup, mouton | 0,5 case | 0,05 s | léger (1 px, 0,1 s) | blanc 0,1 s | 3 touffes de poils (gris / crème) | coup sourd (moyen) |
| Ours | 0,15 case (il est lourd) | 0,06 s | léger | blanc 0,1 s | 3 touffes brunes | coup sourd (fort) |
| Mitis | 1 case | 0,07 s | moyen (2 px) | blanc 0,1 s | 3 touffes sombres | coup sourd (fort) |
| Arbre | — (le feuillage tremble déjà) | 0,03 s | léger | — | **4 à 6 feuilles** qui s'envolent + copeaux (hache) | bois |
| Buisson, herbes hautes | — | — | — | — | 3 feuilles / 2 brins | feuillage |
| Rocher, silex | — | 0,03 s | léger | — | éclats + petit nuage de poussière | pierre |
| Souche (pelle) | — | — | — | — | mottes de terre | bois (léger) |
| Dans le vide | — | — | — | — | — | — (pas de son) |

## Quand le héros est touché (loup, ours, Mitis, oiseau de Mitis)
- **Arrêt sur image** 0,08 s, **tremblement** fort (3 px, 0,25 s ; 4 px pour l'ours), **flash** du héros.
- Le **bord de l'écran rougit** 0,4 s puis s'estompe (rouge d'accent, voir la question plus bas).
- Il est **projeté** (comme aujourd'hui) avec un petit **nuage de poussière** au sol, puis **sonné 0,3 s** (il ne peut
  ni bouger ni agir), puis **invulnérable 0,6 s** (pas deux coups d'affilée).
- **Coup de l'ours** : il **tombe** : il se baisse, se retrouve **allongé 0,8 s**, puis se relève (nouvelle
  animation « tombe », 3 directions, jour et nuit).
- Son : coup sourd fort. La vibration du téléphone reste.

## Les sons (les premiers du jeu)
- Pack **Impact Sounds** de Kenney (**CC0**), noté dans `audio/CREDITS.md`. Sources dans `audio/sfx/kenney_impact/`,
  copies utilisées dans `game/assets/sons/impact/`.
- Familles : **bois** (impactWood), **pierre** (impactMining), **chair** (impactPunch, moyen / fort), **feuillage**
  (impactSoft). Chaque fois une variante au hasard, hauteur ±8 %, pour ne pas lasser.
- Un **autoload `Sons`** joue un son par son nom (`Sons.jouer("bois")`) ; plusieurs sons à la fois possibles.
- **Paramètres** : un réglage « Volume des effets » (0 à 100 %) et « Tremblement de l'écran » (oui / non).
- Pas encore : grognements, hurlements, bêlements, pas (pas de son CC0 adapté trouvé dans ce pack) ; noté dans
  plus-tard.

## Réglages
- `game/data/reglages.json`, section « impact » : toutes les valeurs du tableau (reculs, arrêts, tremblements,
  durées du flash, du bord rouge, sonné, invulnérable, au sol), volume de base des sons (-6 dB), variation de
  hauteur (0,08).

## Décision
- Le **bord rouge** est en **rouge brique #A8473A**, ajouté à la palette maîtresse (`art/palette/orivaryn.gpl`).

## Dans le jeu
- Autoload `Impact` (`scripts/autoload/impact.gd`) : `Impact.frappe(cible, depuis)` après chaque coup qui touche ;
  chaque cible donne sa matière (`matiere` : loup, mouton, ours, mitis, arbre, souche, buisson, herbes, rocher) et
  la section « impact » de reglages.json dit quoi faire. Un même coup qui touche deux cibles ne fige le jeu et ne
  fait trembler l'écran qu'une fois ; un seul son par famille.
- L'arrêt sur image met le temps du jeu à 0 (Godot continue de lire les touches pendant ce court instant).
- Le recul ne traverse rien (arbres, eau, murets). Le flash passe par un petit programme
  (`scripts/effets/flash.gdshader`). Poils et poussière : `scripts/effets/morceaux.gd` ; les feuilles des arbres
  et des buissons, les copeaux et les éclats de pierre réutilisent leurs effets existants (l'arbre en lâche
  maintenant 4 à 6, le buisson 3, les herbes 2).
- Tous les coups reçus passent par `heros.recevoir_coup(degats, sens, distance, tombe)` (Mitis, loups, ours,
  oiseau). Perché dans l'arbre-refuge, l'oiseau ne le sonne pas. L'invulnérabilité après un coup a son propre
  minuteur : une roulade juste après ne la coupe pas.
- Autoload `Sons` (`scripts/autoload/sons.gd`) : 6 familles (bois, bois_leger, pierre, chair, chair_fort,
  feuillage), 3 variantes chacune, 18 fichiers. Lapin et oiseau touchés : pas d'effet en plus (non prévus ici).
- Animation `tombe_<bas|haut|cote>` : `art/outils/generer_chute_heros.py`.
- Paramètres : « Volume des effets » (100, 75, 50, 25, coupé : en %, écrit sans le signe, absent de la police) et « Tremblement écran » (oui / non).
