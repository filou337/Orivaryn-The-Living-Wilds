# Fiche : lapin

**Type** : animal paisible · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1, formes simples), D (sprites)

## En une phrase
Un petit lapin craintif qui broute ; il détale quand on s'approche, puis revient.

## Apparence (validée le 2026-12-06)
- Style **du héros** : aplats, contour encre, pas de dégradé.
- Environ 10 × 9 px (oreilles comprises) dans une case de 16 × 16 ; **de profil uniquement** (retourné pour aller à gauche).
- **Deux pelages**, tirés au hasard pour chaque lapin :
  - **taupe** (#6A645A), ventre sable, queue papier ;
  - **caramel** (#C18845), ventre sable, queue papier.
- Intérieur des oreilles et nez abricot, œil encre.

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

## Animations (validées le 2026-12-06)
| Animation | Images | Quand |
|---|---|---|
| repos | 2 (le nez frémit) | calme, assis |
| broute | 2 (tête baissée, mâchonne) | calme, en alternance avec le repos |
| alerte | 1 (dressé, oreilles droites) | le héros est repéré, juste avant de fuir |
| bond | 3 (ramassé, allongé en l'air, réception) | petits bonds au calme ; plus rapide pendant la fuite |

Planches : `assets/sprites/faune/lapin/<pelage>/lapin_<animation>.png` (cases de 16 × 16).
