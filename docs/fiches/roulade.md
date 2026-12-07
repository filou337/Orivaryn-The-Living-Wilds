# Fiche : roulade du héros

**Type** : système + animation · **Statut** : validée (2026-12-07) · **Étape** : D (fait en avance, 2026-12-07)

## En une phrase
Une roulade courte vers l'avant qui rend le héros invulnérable : la parade contre l'attaque surprise de la créature.

## Caractéristiques (réglables dans `reglages.json`, section `roulade`)
| | |
|---|---|
| Distance | 2 cases (32 px) en 0,35 s |
| Invulnérable | pendant toute la roulade (0,35 s) — préparé pour la créature, qui n'existe pas encore |
| Relevé | 0,15 s après la roulade : il se relève et ne peut pas bouger |
| Recharge | 0,8 s avant de pouvoir la refaire |
| Coût | 1 point de faim et 1 point de soif |
| Interdite | affaibli, dans le gué, en se baissant pour ramasser |
| Bruit | comme la marche |

## Commande
- **Même touche que le dash** : C (ou le bouton « >>> »). **En courant → dash ; en marchant → roulade dans le
  sens de la marche ; immobile → roulade vers là où il regarde** (changé le 2026-12-07 à la demande du porteur). Dans Paramètres → Touches, la ligne s'appelle « Dash / roulade ».
- Un obstacle l'arrête (il glisse contre).

## Animation (6 images, 3 directions, jour et nuit)
1. Il se baisse (la pose « ramasser »).
2. à 5. Roulé en boule : la boule tourne d'un quart de tour à chaque image (cheveux, dos de la veste, pantalon,
   chaussures passent tour à tour) ; de profil elle tourne dans le sens de la marche ; de face / dos, on voit
   défiler le dessus de la tête, le dos, les jambes.
6. Il se relève (la pose « ramasser »), pendant le temps de relevé.
- Petite bouffée de poussière au départ et à l'arrivée (pas dans l'eau). Pas d'images fantômes.

## Outil
`art/outils/generer_roulade_heros.py` (`--apercu` pour valider).

## Questions ouvertes
Aucune : aperçu validé le 2026-12-07. L'invulnérabilité est un drapeau (`EtatJoueur.invulnerable`) que la créature lira.
