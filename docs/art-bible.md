# Bible artistique

## Règles

- **Deux styles** (décidé le 2026-12-06) : les **décors** sont riches, façon Eastward (nuances, tramage,
  petits détails, contour doux de la couleur la plus sombre de leur rampe) ; les **personnages et animaux**
  gardent le style simple du héros (contour encre, 3 à 5 couleurs) pour ressortir du décor.
- Lumière qui vient d'en haut à gauche.

- **Vue de dessus en 3/4** (comme Eastward) : on voit le dessus des objets et un peu leur face avant.
  Les arbres, rochers et murs ont une face visible ; le héros passe devant ou derrière selon sa position (tri par Y).

- Tuiles et personnages en **16 × 16 px**.
- Uniquement les couleurs de la palette maîtresse : `art/palette/orivaryn.gpl`.
- Contour sombre « encre » (#2A2620).
- Personnages dessinés tournés vers la droite quand l'animation est symétrique (le jeu les retourne).
- Pieds sur la dernière ligne de la case (ligne du sol).

## Palette (v0)

| Nom | Hex | Usage |
|---|---|---|
| Encre | #2A2620 | contours, ombres profondes |
| Papier | #F9F6EF | lumières, yeux |
| Abricot | #F0BE86 | col du héros, peau |
| Brun kraft | #6E4A38 | cheveux (variante), bois |
| Caramel | #C18845 | |
| Sable | #E3CD8B | |
| Sauge | #5D7052 | végétation |
| Gris | #8A8378 | ombre douce |
| Taupe | #6A645A | |
| Fond | #DBC8B0 | fond des planches |
| Bleu nuit | #2E3A55 | nuit, eau profonde, grottes (ajouté le 2026-12-06) |
| Vert nuit | #233026 | contour et ombres profondes du feuillage |
| Vert profond | #34472F | ombre du feuillage |
| Vert mousse | #4A5E3C | feuillage, mousse |
| Vert tendre | #7E8F55 | feuillage éclairé, herbe claire |
| Vert lumière | #A7B067 | reflets du feuillage |
| Écorce sombre | #3B2A22 | contour et ombre du bois |
| Bois | #8F6243 | bois éclairé |
| Pierre sombre | #4A4640 | ombre des rochers |
| Pierre claire | #B3AC9E | lumière des rochers |
| Mauve | #8E6F8C | fleurs sauvages (bruyère, digitale) — ajouté le 2026-12-06 |
| Eau profonde | #1F3340 | milieu de la rivière — ajouté le 2026-12-06 |
| Eau | #2C4B52 | eau courante |
| Eau peu profonde | #3F6663 | bords, gué |
| Écume | #8FB0A4 | courant, reflets, éclaboussures |

**Manque** : un bleu clair (eau), un vert plus vif (végétation), un rouge d'accent (danger, vie).

## Nommage et pipeline

1. Source dans `art/source/` (`.aseprite`).
2. Animations nommées `perso_action_direction` : `heros_marche_bas`, `heros_marche_cote`…
3. Export en planche PNG horizontale (cases de 16 × 16) dans `art/export/`, puis copie dans `game/assets/sprites/`.
4. Godot : filtrage désactivé (déjà réglé dans le projet).
5. Vérification en jeu à taille réelle.

## Existant

- `art/export/personnages/heros/` : **bases du héros en 4 directions** (repos et marche, face `bas`,
  dos `haut`, profil `cote`). Face et dos sont des propositions générées à partir du profil, à retoucher.
  Le profil et sa course viennent de la mascotte. `jour/` : cheveux encre ; `nuit/` : cheveux brun kraft.
  Toute retouche se fait dans les deux dossiers.
  `apercu_bases.png` : aperçu agrandi ×8.
- `art/export/personnages/mascotte/` : la mascotte « mini-Philippe » (16 × 16, 5 couleurs,
  versions jour et nuit, 16 animations). Voir le `LISEZMOI.txt` du dossier.
