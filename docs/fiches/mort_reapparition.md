# Fiche : mort, réapparition, baluchon, sauvegarde

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système · **Statut** : validée (2026-12-06) · **Étape** : P

## En une phrase
À 0 de vie, le héros revient au dernier feu allumé, affaibli pour un temps ; ses objets restent dans un baluchon
sur le lieu de sa mort, à reprendre avant de mourir à nouveau.

## Réapparition
- Au **dernier feu** allumé ou nourri (même éteint depuis) ; s'il n'y en a aucun : au **point de départ** (`@`).
- Jauges : faim et soif à **100** en facile, **50** en moyen, **30** en difficile (`faim_soif_apres_mort`,
  2026-12-23), maladie effacée.

## Malus (s'estompe)
- **Vie maximale réduite**, qui remonte peu à peu jusqu'à 100 sur la durée du malus (`difficulte.json`).
- Vie max juste après la mort : **70** en facile, **60** en moyen, **40** en difficile (`difficulte.json`, `vie_max_apres_mort`).
- Durée : facile 2 min, moyen 4 min, difficile 6 min (temps réel de jeu, déjà dans `difficulte.json`).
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
- 2026-12-23 : écrite dans un fichier à côté, puis renommée ; illisible, elle est gardée sous
  `sauvegarde_abimee.json`. Les objets du baluchon gardent leur état (torche entamée, eau de la gourde).
- **F9** (outil de test, sans effet dans le jeu publié), ou **Nouvelle partie** dans les Paramètres (toucher deux fois) : efface la sauvegarde et relance
  une nouvelle partie. Provisoire, en attendant le menu.
- Le menu « Continuer / Nouvelle partie » viendra plus tard.

## Sauvegarde d'interruption (validée le 2026-12-13)
- Quand le **téléphone interrompt** le jeu (appel, autre appli, écran d'accueil) ou quand on **ferme la fenêtre** au PC
  (croix, Alt+F4) : on écrit une **sauvegarde de reprise**, dans un fichier à part (`user://reprise.json`).
- Elle garde tout ce que garde la sauvegarde normale, **et la position exacte du héros**. (Dans la cabane, c'est
  devant la porte ; perché, c'est au pied de l'arbre. Les bêtes et Mitis, elles, reprennent leur place de départ.)
- Au relancement (« Continuer »), on reprend **là où on était**, puis la reprise est **effacée** : elle ne sert qu'une fois.
- La sauvegarde des feux ne change pas. Pas de téléport ni de triche : la reprise n'existe que pendant que le jeu
  est en arrière-plan ou fermé.
- Si on revient dans le jeu sans que le téléphone l'ait fermé, la reprise est effacée (la partie continue simplement),
  et le jeu est **en pause** : les Paramètres sont ouverts, on reprend quand on veut.
- Pendant la mort (écran noir), pas de reprise : c'est la sauvegarde de la mort qui compte.

## Questions ouvertes
Aucune : propositions validées le 2026-12-06.
