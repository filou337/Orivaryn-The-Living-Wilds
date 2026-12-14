# Fiche : les indices de Mitis

> **Fiche retirée le 2026-12-14** : Mitis (et ses indices) ne fait plus partie du jeu (nouvelle tournure, voir docs/vision.md). Gardée pour mémoire ; le code, les images et les sons ont été supprimés.

**Type** : système + petit dessin · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/mitis.md (« indices : oiseaux, buissons, yeux, traces »), docs/fiches/oiseau.md

## En une phrase
Avant de la voir, on peut deviner Mitis : les oiseaux fuient, les buissons tremblent dans le noir, ses yeux clignent
au loin, et au matin ses empreintes montrent par où elle est passée.

## Les oiseaux
- Un groupe posé à **moins de 6 cases** de Mitis (visible, qu'elle rôde, approche ou soit tapie) **s'envole d'un coup**,
  loin d'elle, comme quand on court près d'eux.
- Tant qu'elle est là, **aucun groupe ne se pose à moins de 6 cases** d'elle : un coin sans oiseaux, c'est suspect.
- Rappel : les oiseaux sont absents la nuit ; cet indice compte surtout au crépuscule, à l'aube, et le jour près de sa cachette.

## Buissons et herbes hautes
- **La nuit**, un buisson à baies ou une touffe d'herbes hautes à **moins d'1 case** de Mitis **tremble** (comme frappé)
  et **2 ou 3 feuilles s'envolent**. On les voit bouger au loin sans la voir.

## Les yeux
- Ils brillent déjà la nuit. En plus, quand elle est **tapie ou cherche** et que le héros est à **8 cases ou moins**,
  ses yeux **clignent** de temps en temps (éteints 0,2 s, toutes les 2 à 5 s) : un petit mouvement qui attire l'œil.

## Les traces
- En marchant, elle laisse une **empreinte tous les 2 cases**, sur la **terre des chemins** seulement (pas dans l'herbe ni l'eau).
- Empreinte **5 × 4 px** (aperçu validé ; 4 × 3 se lisait mal), **brun presque encre** (plus sombre que les taches
  du chemin) : 3 griffes et le coussinet, tournée dans le sens de la marche, alternant patte gauche / patte droite.
- **Nettes pendant la première moitié du jour**, puis elles **pâlissent et disparaissent en 1 jour de jeu** : au matin, on voit par où elle est passée. **Au plus 40** à la fois
  (la plus vieille s'efface).
- Pas sauvegardées (pour la démo).

## Réglages (`reglages.json`, section `indices`)
`oiseaux_cases` 6 · `buissons_cases` 1 · `yeux_cases` 8 · `trace_tous_les_cases` 2 · `traces_max` 40.

## Dans le jeu (fait le 2026-12-07)
- `scripts/monde/traces.gd` : un seul nœud (groupe « traces ») ajouté par `zone.gd` entre le sol et le monde ;
  `ajouter(point, direction)`. Aperçu : `art/export/decors/apercu_traces.png`.
- `scripts/monde/feuilles_volantes.gd` : les feuilles d'un buisson ou d'une touffe qui `frissonner()` (groupe « frissonnants »).
- `scripts/faune/groupe_oiseaux.gd` : `_mitis_pres` (s'envolent loin d'elle, ne se posent pas près d'elle).
- `scripts/creatures/mitis.gd` : `_laisser_indices` (empreintes, frissons, clignement des yeux).

## Questions ouvertes
Aucune.
