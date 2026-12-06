# Fiche : oiseau

**Type** : animal paisible · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1, formes simples), D (sprites)

## En une phrase
De petits groupes d'oiseaux picorent au sol et s'envolent quand on approche.

## Apparence (pour plus tard)
- Environ 6 × 5 px, très simple. Une seule espèce : petit oiseau brun type moineau (caramel et encre).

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

## Animations (D)
Picore, sautille, envol (ombre au sol pendant le vol).
