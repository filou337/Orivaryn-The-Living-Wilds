# Fiche : course du héros (animation)

**Type** : personnage (animation) · **Statut** : validée (2026-12-07) · **Étape** : P

## En une phrase
Quand il court, on doit voir qu'il court : grandes foulées, un instant en l'air, corps penché, bras qui balancent,
petits nuages de poussière à chaque appui.

## Animation (jour et nuit, 3 directions : face, dos, profil)
- **6 images**, jouées plus vite que la marche (≈ 0,08 s par image) ; la marche reste telle quelle.
- **Grandes foulées** : jambes bien plus écartées qu'en marche ; **phase en l'air** : une image où les deux pieds
  quittent le sol (après chaque poussée).
- **Corps penché** : de profil, la tête avance d'1 pixel dans le sens de la course, et le haut de la capuche
  d'1 pixel de plus (la tête part en avant, en escalier) ; de face et de dos, le corps rebondit de **2 pixels**
  (au lieu d'1 en marche) et, quand il touche le sol, la **tête rentre d'1 pixel** dans les épaules (le corps
  plonge vers l'avant) ; en l'air, elle reste normale.
- **Bras qui balancent** : de profil, la main sort de **2 pixels** vers l'avant ou l'arrière, à l'opposé des
  jambes ; de face et de dos, les mains montent / descendent d'1 pixel.
- Mêmes couleurs que la marche (pantalon kraft, chaussures encre, jambe du fond écorce de profil).

## Poussière
- À chaque appui (2 fois par cycle), une petite bouffée de poussière (sable / taupe, 3-4 pixels) derrière le pied,
  qui monte un peu et s'efface en ≈ 0,4 s. **Rien dans l'eau du gué** (où l'on ne peut pas courir de toute façon).

## Le dash (plus tard, partie Démo — noté dans la checklist)
- Le dash et la roulade **existent tous les deux** : roulade = esquive ; dash = élan rapide pour aller plus vite
  (ou esquiver). Effet : **images fantômes**, **traits de vitesse**, **nuage de poussière plus gros** (départ et arrivée).
- Fiche complète : docs/fiches/dash.md (fait le 2026-12-07).

## Outil
`art/outils/generer_jambes_heros.py` (planches `heros_course_<bas|haut|cote>.png`, `--apercu` pour valider).

## Questions ouvertes
Aucune pour la course (aperçu validé le 2026-12-07 ; penché renforcé après le beta-test n°1, validé le 2026-12-14 :
docs/beta_test/2026-12-14/course_variantes.png et course_apres.png). Le dash a sa propre fiche à faire (partie Démo).
