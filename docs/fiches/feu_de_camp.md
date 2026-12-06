# Fiche : feu de camp

**Type** : décor / système · **Statut** : validée (2026-12-06) · **Étape** : P

## En une phrase
Des foyers de pierres déjà posés dans le monde, qu'on allume avec du bois : ils éclairent la nuit, soignent,
protègent des créatures nocturnes, sauvegardent la partie et deviennent le point de réapparition.

## Apparence
- ≈ 1 case, vu de dessus en 3/4 : **cercle de pierres** (gris, pierre claire, contour encre) autour de bûches croisées.
- **Éteint** : bûches noircies et cendres (taupe, pierre sombre), un filet de fumée de temps en temps.
- **Allumé** : flammes animées (4 images : abricot, sable, papier au cœur, caramel sur les bords) au-dessus des bûches,
  quelques étincelles qui montent. Quand il **faiblit** : flammes plus petites (2 tailles : vif / faible).
- **Halo** chaud la nuit (abricot, transparent) autour du feu.

## Où on le trouve
Placé à la main dans la carte : lettre **`F`** (foyer éteint au départ). Sur la carte de test : 2 foyers.

## Caractéristiques
| Caractéristique | Valeur (réglable dans `reglages.json`, section `feu`) |
|---|---|
| Coût pour allumer | 3 bois |
| Durée de combustion | 1 jour de jeu |
| Nourrir le feu | 1 bois = + ½ jour, jusqu'à 1 jour au plus |
| Portée (lumière, soin, protection) | 4 cases à pleine flamme → 2 cases quand il va s'éteindre |
| Soin près du feu | vie qui remonte 2 × plus vite (si faim et soif > 50 %) |

## Comportement / interactions
- **Action près d'un foyer éteint** : s'il y a 3 bois dans le sac, il s'allume ; sinon message « Il faut 3 bois ».
- **Action près d'un feu allumé** : ajoute 1 bois (s'il en reste et que le feu n'est pas plein) ; sinon « Le feu est vif ».
- Allumer ou nourrir un feu : il devient le **point de réapparition** et la **partie est sauvegardée** (message « Partie sauvegardée »).
- Le feu faiblit puis **s'éteint** au bout de sa durée ; éteint, il **reste** le point de réapparition.
- **Nuit** : halo de lumière autour du feu.
- **Créatures** (règle pour plus tard) : les créatures de nuit hostiles **n'entrent pas** dans le cercle d'un feu allumé.
- Bloque le passage (petite collision).

## Questions ouvertes
Aucune : propositions validées le 2026-12-06.
