# Fiche : lapin

**Type** : animal paisible · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1, formes simples), D (sprites)

## En une phrase
Un petit lapin craintif qui broute ; il détale quand on s'approche, puis revient.

## Apparence (pour plus tard)
- Environ 10 × 9 px dans une case de 16 × 16, vu en 3/4.
- Couleurs proposées : taupe / sable, queue papier (blanche), contour encre.
- Dessiné de profil uniquement (retourné pour aller à gauche).

## Où on le trouve
- La Lisière (et le Bois-Noir en V1), près des buissons et des herbes hautes. Groupes de 1 à 3.

## Caractéristiques
| Caractéristique | Valeur proposée |
|---|---|
| Distance d'alerte | 4 cases si le héros marche, 6 s'il court, 2 s'il est immobile |
| Vitesse de fuite | 110 px/s (plus rapide que la course du héros : on ne le rattrape pas) |
| Retour | réapparaît 20 à 40 s plus tard près de son point de départ |

## Comportement
- **Calme** : broute, fait 1 ou 2 petits bonds au hasard, se redresse et regarde autour.
- **Alerte** : oreilles dressées une fraction de seconde, puis **fuite** à l'opposé du héros vers un buisson ou un terrier, où il disparaît.
- **Nuit** : il rentre au terrier, on n'en voit pas la nuit.

## Interactions
- Build n°1 : aucune, il vit et fuit.
- V1 : chasse (piège / arc) → viande. À détailler dans une fiche « chasse ».

## Animations (D)
Repos, broute, bond, alerte, course.
