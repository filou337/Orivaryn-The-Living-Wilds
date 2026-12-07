# Fiche : déplacement du héros

**Type** : système · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1)

## En une phrase
Le héros se déplace librement dans 8 directions, avec un léger élan ; il marche ou court, au clavier comme au tactile.

## Caractéristiques
| Caractéristique | Valeur proposée |
|---|---|
| Directions | Libre, 8 directions, au pixel près |
| Sprite affiché | bas, haut ou côté (le plus proche ; en diagonale, le côté l'emporte) |
| Vitesse de marche | 56 px/s (3,5 cases/s) |
| Vitesse de course | 96 px/s (6 cases/s) |
| Élan | ~0,1 s pour atteindre la vitesse, ~0,08 s pour s'arrêter |
| Coût de la course | faim et soif baissent **2 × plus vite** pendant la course |
| Collision | petit rectangle aux pieds (10 × 5 px) : la tête peut passer « derrière » un arbre |

## Commandes
| | Clavier | Mobile |
|---|---|---|
| Se déplacer | ZQSD **et** flèches | joystick flottant : apparaît sous le pouce, moitié gauche de l'écran |
| Courir | Maj (maintenir) | bouton « course » à droite (maintenir) |
| (debug) Accélérer le temps | T | — |

## Caméra
- Lissée, légèrement en avance dans la direction du mouvement (~2 cases).
- Vue de 320 × 180 px (20 × 11 cases), agrandie en multiple entier ; s'élargit sur les écrans allongés.

## Passer devant / derrière
Tri par la position des pieds (Y) : le héros passe derrière un arbre quand il est au-dessus de son pied, devant quand il est en dessous.

## Animations
Repos et marche (bases existantes) ; course : vraie animation depuis le 2026-12-07 (fiche course_heros.md).

## Questions ouvertes
Aucune.

## Décisions
- 2026-12-06 : libre 8 directions, élan léger, course = Maj/bouton et coûte faim/soif, ZQSD + flèches,
  joystick flottant, caméra lissée en avance, 320 × 180.
- 2026-12-06 : vitesses de départ validées ; courir fait plus de bruit (animaux alertés de plus loin).
- Le coût de la course en faim/soif est en place depuis le 2026-12-06 (fiche jauges_survie.md).
