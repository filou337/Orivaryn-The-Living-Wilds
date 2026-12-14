# Fiche : la Gueule (grotte 1)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : décor (lieu) · **Statut** : validée (2026-12-13) · **Étape** : D

## En une phrase
Une grande grotte noire sous la Lisière, où l'on se guide aux lucioles et aux bassins qui luisent, où l'on trouve
de l'eau, de la pierre et des champignons, et où Mitis dort le jour.

## Taille et plan
- **Grande** : environ **5 à 6 écrans** (≈ 60 × 34 cases), avec plusieurs embranchements où l'on peut se perdre.
- Plan proposé (une lettre ≈ 3 cases ; `#` roche, `.` galerie, `~` bassin, `*` lucioles, `E` ouverture) :

```
 ####################
 #M...#######....X.##     M  couche de Mitis (salle du fond, nord-ouest)
 #....####.....#..*##     X  salle du silex (nord-est)
 ##..######.##.#.####
 ###.......*.##...###     un cul-de-sac à l'est
 ###.###.###~~#######     ~  salle des bassins (au centre, bassin qui luit, lucioles)
 #*..###...*~~~..#..#
 #..####.#####...#..#     une boucle : on peut tourner en rond
 #..c..#.....###.c..#     c  champignons (deux coins humides)
 ##....###.#####...##
 ####..*...######.###     un cul-de-sac au sud-ouest
 ######...E##########     E  l'ouverture (en bas), lumière du jour
```

- De l'entrée, une galerie monte vers la **salle des bassins** (au centre). De là partent trois chemins :
  vers l'ouest (champignons, cul-de-sac), vers l'est (champignons, boucle), vers le nord (silex, puis la couche de Mitis
  tout au fond). Le chemin le plus long, de l'entrée à la couche de Mitis, prend environ **1 min à la marche**.

## Apparence (vue de dessus en 3/4, comme dehors)
- **Sol** : roche et terre tassée, gris et taupe, petites flaques et graviers ; plus clair et sablonneux près de
  l'entrée.
- **Parois** : on voit leur **face** (2 cases de haut) au-dessus des galeries, comme les rochers. Couleurs : pierre
  sombre, gris, taupe ; reflets pierre claire du côté de la lumière. Depuis le 2026-12-14 : roche naturelle (dessus en
  dalles sombres, arête claire, coins arrondis, fissures, veines, racines, mousse près de l'eau), voir `parois_grotte.md`.
- **Stalagmites** (petites, 1 case ; grandes, 1 × 2 cases) qui bloquent le passage ; on passe devant ou derrière.
- **Ouverture** vue de l'intérieur : la lumière du jour qui entre en éventail (bleu sombre la nuit).
- Palette : seulement des couleurs de `orivaryn.gpl` (encre, bleu nuit, pierre sombre, gris, taupe, pierre
  claire, écume, eau, eau peu profonde, vert lumière, sable).

## Obscurité et lumières
- **Sans lumière** : presque noir. Un tout petit halo autour du héros (≈ 1 case) laisse voir ses pieds et les murs
  tout proches. On avance à tâtons ; on ne voit rien venir.
- **Lumière du jour** près de l'ouverture : les 4 à 5 premières cases sont éclairées le jour (à peine la nuit).
- **Torche, feu** : éclairent comme dehors la nuit (même halo).
- **Lucioles (farouches)** : des petites nuées de 5 à 10 points vert-jaune (vert lumière, sable) qui flottent
  toujours au même endroit, surtout au-dessus des bassins. Chaque nuée éclaire un cercle d'environ **3 cases**.
  Elles **s'éteignent** quand le héros **court, dashe, frappe ou casse** à moins de 3 cases, et se rallument
  **5 s** après qu'il est redevenu calme. Elles ne se récoltent pas. Une dizaine de nuées dans la Gueule.
- **Bassins qui luisent** : certains bassins ont une faible lueur bleutée (écume, eau peu profonde) qui les rend
  visibles de loin (cercle ≈ 2 cases). Les autres bassins sont noirs.
- **Champignons luisants** : une très petite lumière verte (≈ 1 case).

## Ce qu'on y trouve
| Chose | Où | Ce qu'on fait | Ce que ça donne |
|---|---|---|---|
| **Bassins** (lueur ou non) | salle des bassins, 2 ou 3 petits ailleurs | boire (Action), remplir la gourde | soif comme à la rivière ; eau **froide et claire** : propre (pas malade) |
| **Rochers, silex** | partout, plus nombreux dans la salle du silex | casser à la pioche, au pic | pierre, silex (comme dehors) ; repousse comme dehors |
| **Pied-pâle** (champignon comestible) | coins humides | cueillir (Action) | +15 faim cru, se grille au feu comme les autres |
| **Luisant** (champignon toxique) | coins humides, près des pieds-pâles | cueillir (Action) | si on le mange : **malade** (comme l'eau sale) ; il éclaire un peu là où il pousse |

- Noms : « pied-pâle » et « luisant ». Repousse : 3 jours. Le luisant rend malade **même grillé**.
- On les distingue : le pied-pâle est blanc-sable, trapu ; le luisant est fin, vert pâle, et brille dans le noir.

## Mitis dans la Gueule
- **Le jour**, elle **dort dans sa couche**, au fond (nord-ouest) : un creux de terre, des os, des empreintes autour
  (indices, comme dehors).
- **Le bruit la réveille** (courir, dasher, frapper, casser la pierre, récolter) avec les distances d'écoute
  qu'elle a dehors (`reglages.json`). Réveillée, elle se comporte **comme la nuit dehors** : elle écoute,
  cherche, bondit. Marcher doucement permet de passer. La lumière la tient à distance comme dehors.
- Si elle ne trouve rien, elle retourne dormir dans sa couche.
- Au crépuscule et à l'aube : voir passage_grotte.md (elle traverse la grotte).

## Animations et sons
- Lucioles : 2 ou 3 images de scintillement par point ; un fondu pour s'éteindre et se rallumer.
- Bassins luisants : la lueur ondule doucement.
- Mitis : il faudra une pose **endormie** (couchée, roulée, yeux fermés) en plus de ses animations actuelles.
- Sons : plus tard (ambiance de grotte, gouttes), avec la fiche des sons.

## Ordre de travail proposé
1. **Le passage** : deux zones, sauvegarde par zone, fondu, entrée dessinée, une première carte de la Gueule.
2. **Le décor et l'obscurité** : sol, parois, stalagmites, ouverture vue de dedans, noir, halo, lucioles,
   bassins qui luisent.
3. **Ce qu'on y trouve** : bassins à boire, silex, pied-pâle et luisant.
4. **Mitis** : la couche, le sommeil, le réveil au bruit, le passage au crépuscule et à l'aube.

## Questions ouvertes
Aucune.

## Décisions
- 2026-12-13 : grande ; presque noir sans lumière, avec lucioles farouches et bassins qui luisent ; eau, pierre
  et silex, deux champignons (comestible et toxique luisant) ; Mitis y dort le jour, le bruit la réveille.
- 2026-12-13 : plan validé tel quel ; noms pied-pâle et luisant ; le luisant reste toxique, même grillé.
- 2026-12-14 (étape 3) : le luisant rend toujours malade et ne nourrit pas, cru ou grillé (2 luisants → 1 luisant
  grillé, toujours toxique) ; 2 pieds-pâles grillés → 1 « champignons grillés », comme à la surface ; on en cueille
  2 par touffe ; l'eau d'un bassin est propre, bue directement ou mise en gourde (la gourde compte comme bouillie).
- 2026-12-14 (étape 4) : en traversant la grotte au crépuscule ou à l'aube, si elle entend le héros, elle le chasse
  (comme la nuit), puis reprend sa route ; la nuit, si elle a suivi le héros dans la grotte et perd sa trace, elle
  ressort rôder dehors ; elle suit le héros qui ressort de la grotte la nuit seulement (même règle : 6 cases, 2 à 3 s
  après lui) : le jour, sortir de la grotte la sème ; pendant qu'elle dort, son oiseau dort aussi (seul le bruit la
  réveille).
- 2026-12-14 (étape 4) : un feu qui éclaire l'ouverture ou la couche ne l'empêche pas de rentrer ou de changer de
  zone : elle passe quand même (le feu protège le héros, pas la porte) ; pendant une poursuite, il la fait reculer
  comme avant.
