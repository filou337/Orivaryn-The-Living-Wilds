# Fiche : eau et berges de la Lisière

**Type** : décor / système · **Statut** : validée (2026-12-06) · **Étape** : D

## En une phrase
Une rivière bleu-vert qui coule du nord au sud, plus claire sur ses bords, bordée de terre humide, de galets
et de roseaux, qu'on traverse à pied par un gué.

## Apparence
- Rampe ajoutée à la palette : eau profonde #1F3340, eau #2C4B52, eau peu profonde #3F6663, écume #8FB0A4.
- **Profondeur** : peu profonde près des bords, profonde au milieu (calculé automatiquement).
- **Courant visible** : de petits traits d'écume glissent vers le sud ; quelques reflets scintillent.
- **Berge** (automatique) : une bande irrégulière de terre humide et de galets entre l'herbe et l'eau.

## Éléments (lettres de la carte)
| Lettre | Élément | Notes |
|---|---|---|
| `~` | eau | infranchissable (la nage viendra avec « sous l'eau », plus tard) |
| `g` | gué | eau peu profonde et galets : on la traverse à pied |
| `r` | roseaux | sur la rive ; ondulent au vent ; plus tard : récolte (fibres, tiges) ; ne bloquent pas |
| `n` | nénuphar | sur l'eau calme, près des bords |
| `o` | rocher dans l'eau | dépasse de l'eau, petit remous autour |

## Le gué
- Vitesse du héros réduite (moitié de la marche, réglable : `heros.facteur_gue` dans `reglages.json`).
- **Impossible de courir** dans le gué.
- Le **bas des jambes est caché** par l'eau ; **petites éclaboussures** à chaque pas.
- Les animaux (lapin) ne vont pas dans l'eau ni dans le gué.

## Boire (codé plus tard, avec la soif)
- Face à l'eau, au bord : action « boire » qui remplit la soif.
- L'eau non bouillie peut **parfois rendre malade** ; le risque se règle par difficulté (`difficulte.json`).

## Questions ouvertes
Aucune.
