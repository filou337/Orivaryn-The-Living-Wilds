# Fiche : l'arbre-refuge

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : décor + système + animation · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/mitis.md (troisième parade), docs/fiches/arbre.md

## En une phrase
Un vieux chêne reconnaissable, où l'on grimpe en un instant pour échapper à Mitis : elle tourne au pied et gratte
le tronc, puis renonce ; seul son oiseau peut encore venir piquer.

## Apparence
- **Vieux chêne large**, plus grand qu'un grand chêne (**64 × 88**) : tronc épais (14 px) avec des **encoches claires**
  taillées en échelle, une **vieille corde** nouée qui pend d'une branche basse, une **large fourche** ouverte au milieu
  du feuillage, où l'on s'assoit. Ondule au vent comme les autres arbres (4 images).
- Une **touffe de feuilles devant la fourche** cache le bas du corps du héros assis.
- Carte : lettre **« A »**. Trois dans la zone de test : **près du camp** (à 4 cases du foyer de départ),
  **au milieu** de la forêt (près du chemin), **de l'autre côté de la rivière** (à une dizaine de cases de la cachette de Mitis).

## Grimper et redescendre
- Au pied du tronc : l'icône **main** apparaît. **Action** (un appui) : il grimpe en **0,6 s** (2 images « grimpe »,
  de dos, bras levés, en alternance), puis s'assoit dans la fourche.
- Possible **pendant le signal** de Mitis si l'on est déjà au pied (dès qu'il commence à grimper, elle ne peut plus
  l'atteindre) ; **impossible pendant son bond** (trop tard).
- **Action** ou **une direction** : il redescend en **0,4 s** et se retrouve au pied.

## Perché
- **Assis dans la fourche**, de face, jambes pendantes, **à moitié caché** par la touffe de devant. Jour et nuit.
- Il ne fait **aucun bruit**. Faim et soif continuent de baisser. On peut y rester **sans limite**.
- **Mitis ne peut pas l'atteindre** : elle vient au pied, **tourne autour** et **gratte le tronc** ; elle ne fait ni signal
  ni bond. Au bout de sa poursuite (30 / 45 / 60 s selon la difficulté), elle renonce et repart.
- **L'oiseau de Mitis** : en moyen et difficile, il peut **encore piquer** sur lui en haut de l'arbre (le refuge n'est
  pas parfait). En facile, il ne le voit pas (caché dans le feuillage).
- **La vue s'élargit** : la caméra dézoome doucement (0,5 s) pour montrer **1,25 fois plus de carte** et se recentre
  sur lui en haut de l'arbre (le dézoom n'est pas un nombre entier : les pixels sont un peu moins nets là-haut).

## Réglages (`reglages.json`, section `refuge`)
`montee_s` 0,6 · `descente_s` 0,4 · `zoom` 1,25.

## Outil
`art/outils/generer_arbre_refuge.py` (`--apercu` pour valider) : l'arbre (tronc, feuillage, touffe de devant),
les poses « assis » et « grimpe » du héros (jour et nuit).

## Dans le jeu (fait le 2026-12-07)
- `scripts/monde/arbre_refuge.gd` (hérite d'`Arbre`, espèce « refuge ») : groupe « interactifs » (icône main),
  le héros assis dessiné entre le feuillage et la touffe de devant. Lettre **A** dans `zone.gd`.
- `heros.gd` : `_commencer_montee`, `_gerer_refuge`, `_quitter_refuge`, `est_perche`, `point_vise` (ce que vise
  l'oiseau) ; le zoom de la caméra est dans `_process`. Sa position reste au pied de l'arbre : seul son sprite monte.
- `mitis.gd` : `_tourner_au_pied` (3 s à tourner, 1 s à gratter) ; ni signal ni bond sur un héros perché.
- `oiseau_mitis.gd` : il vise `point_vise()` ; il ne voit pas un héros perché.

## Questions ouvertes
Aucune.
