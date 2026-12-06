# Fiche : mort, réapparition, baluchon, sauvegarde

**Type** : système · **Statut** : validée (2026-12-06) · **Étape** : P

## En une phrase
À 0 de vie, le héros revient au dernier feu allumé, affaibli pour un temps ; ses objets restent dans un baluchon
sur le lieu de sa mort, à reprendre avant de mourir à nouveau.

## Réapparition
- Au **dernier feu** allumé ou nourri (même éteint depuis) ; s'il n'y en a aucun : au **point de départ** (`@`).
- Jauges : faim et soif pleines, maladie effacée.

## Malus (s'estompe)
- **Vie maximale réduite**, qui remonte peu à peu jusqu'à 100 sur la durée du malus (`difficulte.json`).
- Vie max juste après la mort : **70** en facile et moyen, **40** en difficile (`difficulte.json`, `vie_max_apres_mort`).
- Durée : facile 2 min, moyen 3 min, difficile 6 min (temps réel de jeu, déjà dans `difficulte.json`).
- Affichage : la partie « perdue » de la barre de vie est **hachurée**.

## Objets (selon la difficulté)
| Difficulté | Gardé dans le sac | Laissé dans le baluchon |
|---|---|---|
| Facile | la moitié de chaque pile (arrondi au-dessus) | le reste |
| Moyen | rien | tout |
| Difficile | rien | rien : tout est perdu |

- **Baluchon** : petit sac de toile au sol (kraft, lien sable), là où le héros est mort. **Action** pour le reprendre :
  on récupère tout ce qui rentre dans le sac (le reste y demeure).
- **Un seul baluchon** : si on meurt à nouveau avant de l'avoir repris, l'ancien est **perdu**.

## Sauvegarde
- Écrite à chaque feu allumé ou nourri, et juste après chaque mort (sinon quitter le jeu annulerait la mort), dans `user://sauvegarde.json`.
- Contient : sac, jauges, maladie, malus, heure du jour, feux (allumés, combustible), dernier feu, objets récoltés
  (et leurs délais de repousse), baluchon.
- **Au lancement**, si une sauvegarde existe, la partie **reprend automatiquement** au dernier feu.
- **F9** (outil de test), ou **Nouvelle partie** dans les Paramètres (toucher deux fois) : efface la sauvegarde et relance
  une nouvelle partie. Provisoire, en attendant le menu.
- Le menu « Continuer / Nouvelle partie » viendra plus tard.

## Questions ouvertes
Aucune : propositions validées le 2026-12-06.
