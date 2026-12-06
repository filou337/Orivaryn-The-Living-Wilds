# Fiche : oiseau

**Type** : animal paisible · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1, formes simples), D (sprites)

## En une phrase
De petits groupes d'oiseaux picorent au sol et s'envolent quand on approche.

## Apparence (validée le 2026-12-06)
- Une seule espèce : le **moineau**, dans le style du héros (aplats, contour encre), **de profil** (retourné pour la gauche).
- Environ 6 × 5 px sans le contour.
- **Mâle** : dos caramel rayé de kraft, calotte taupe, joue papier, **bavette encre**, ventre sable.
- **Femelle** : toute brune (calotte kraft), joue et gorge sable, sans bavette.
- Chaque groupe mélange mâles et femelles au hasard.

## Où on le trouve
- Clairières de la Lisière, groupes de 2 à 4.

## Caractéristiques
| Caractéristique | Valeur proposée |
|---|---|
| Distance d'alerte | 3 cases si le héros marche, 5 s'il court |
| Envol | tout le groupe s'envole en même temps, vers le bord de l'écran le plus éloigné du héros |
| Retour | un nouveau groupe se pose ailleurs 30 à 60 s plus tard |

## Comportement
- **Calme** : picore, sautille, tourne la tête.
- **Alerte** : envol, avec un bruit d'ailes.
- **Nuit** : absents (dans les arbres) ; on entend une chouette de temps en temps.
- **Plus tard (D)** : quand une créature approche, ils se taisent et s'envolent : **indice d'instinct**.

## Interactions
Aucune : pas de chasse aux oiseaux.

## Animations (validées le 2026-12-06)
| Animation | Images | Quand |
|---|---|---|
| repos | 2 (la tête se lève et regarde) | posé |
| picore | 2 (la tête plonge vers le sol) | posé, souvent |
| sautille | 1 (pattes repliées) + petit saut de 2 à 3 px | posé, de temps en temps |
| vol | 2 (ailes hautes / basses) | envol ; l'ombre reste au sol et s'éloigne |

Planches : `assets/sprites/faune/oiseau/<male|femelle>/oiseau_<animation>.png` (cases de 10 × 10).
