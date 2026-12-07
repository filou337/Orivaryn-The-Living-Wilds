# Fiche : dash du héros

**Type** : système + effet · **Statut** : validée (2026-12-07) · **Étape** : D (fait en avance, 2026-12-07)

## En une phrase
Un élan très rapide de 3 cases, pour aller plus vite ou s'écarter d'un danger, avec images fantômes,
traits de vitesse et poussière. La roulade (esquive invulnérable) reste à faire à part.

## Caractéristiques (réglables dans `reglages.json`, section `dash`)
| | |
|---|---|
| Distance | 3 cases (48 px) |
| Durée | 0,2 s (≈ 2,5 × la vitesse de course) ; ensuite, il reprend sa vitesse normale |
| Recharge | 1 s avant de pouvoir le refaire |
| Coût | 1 point de faim et 1 point de soif (sur 100) par dash |
| Interdit | affaibli (faim ou soif sous 15 %), dans le gué, en se baissant pour ramasser |
| Invulnérable | non (seule la roulade le sera) |
| Bruit | comme la course (les animaux l'entendent de loin) |

## Commande
- **En courant** (Courir maintenu) ; en marchant ou immobile, la même touche fait une roulade (fiche roulade.md).
- Clavier : **C** (changeable dans Paramètres → Touches, seconde touche libre). Tactile : bouton **« dash »**
  au-dessus du bouton Courir (en miroir en mode gaucher).
- Direction : celle du joystick / des touches de déplacement ; si on ne bouge pas, là où il regarde.
- Un obstacle arrête le dash (il glisse contre, comme en marchant).

## Apparence
- Pendant le dash : une seule image, la pose « en l'air » de la course (jambes ramassées, corps penché).
- **3 images fantômes** du héros derrière lui, transparentes (papier), qui s'effacent en ≈ 0,25 s.
- **Traits de vitesse** : 3 ou 4 traits papier fins qui filent derrière lui pendant le dash.
- **Grosse bouffée de poussière** (sable) au départ et à l'arrivée ; pas dans l'eau.
- Bouton tactile : rond clair comme les autres, avec trois petits traits « >>> » de vitesse.

## Questions ouvertes
Aucune : fiche validée le 2026-12-07.
