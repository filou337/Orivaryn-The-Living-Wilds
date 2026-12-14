# Fiche : cerf et biche

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : animal paisible · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/lapin.md (même base), indices_mitis.md. Suivront : loup, ours (chacun sa fiche).

## En une phrase
Une petite harde (un cerf à bois et une ou deux biches) broute dans les clairières ; elle se fige quand on approche,
le cerf tape du pied, puis tous détalent en grands bonds. Ils sentent Mitis avant le héros.

## Apparence (aperçu : `art/export/personnages/cerf/apercu_cerf.png`)
- Style du héros : aplats, contour encre. **De profil** (retourné pour aller à gauche).
- **Cerf** ≈ 24 × 22 px bois compris (case de 32 × 26) : pelage caramel, ventre sable, queue claire (miroir),
  pattes du fond kraft, bois sable.
- **Biche** ≈ 20 × 16 px, sans bois.
- Animations : repos (2, l'oreille bouge), broute (2), alerte (1, tête haute), pied (2, tape du pied),
  course (4, bonds), couché (1).
- Outil : `art/outils/generer_cerf.py` (`--apercu`).

## Où et quand
- Une nouvelle lettre sur la carte : **« D »** = une harde (1 cerf + 1 ou 2 biches, tirées au hasard).
  **Une harde** dans la zone de test, dans une clairière.
- **Aube et crépuscule** : ils broutent et se déplacent un peu. **Plein jour** : couchés (moins visibles).
  **Nuit** : ils restent, couchés.
- Ils **bloquent le passage** (collision) ; ils ne vont ni dans l'eau ni dans les arbres.

## Comportement
| Distance au héros | Ce qui se passe |
|---|---|
| ≤ 8 cases s'il court, 6 s'il marche, 3 s'il est immobile | **Alerte** : la harde lève la tête et se fige ; si le héros s'arrête (ou s'éloigne) 2 s, elle se remet à brouter |
| Plus près, ou alerte de plus de 3 s pendant que le héros approche | Le **cerf tape du pied** (0,5 s), puis **toute la harde détale** en bonds (150 px/s, plus vite que la course du héros), à l'opposé |
- Après la fuite : ils **disparaissent** au bord de l'écran et **reviennent 1 à 2 min plus tard** près de leur place.
- Couchés : ils se relèvent d'abord (0,5 s) avant de fuir.

## Indice de Mitis
- Si Mitis est à **moins de 8 cases**, la harde **détale sans raison visible** (même si le héros est loin).
- Ils laissent des **empreintes de sabots** sur les chemins (deux petites demi-lunes, couleur des empreintes de
  Mitis), qui s'effacent en 1 jour comme celles de Mitis : il faut apprendre à les distinguer.
- Quand les sons existeront : un bref **brame** en partant.

## Interactions
- On ne peut pas encore le chasser : ce sera avec la **lance** (fiche à venir) → viande et peau.
- Le frapper n'est pas possible (il fuit avant).

## Réglages (`game/data/reglages.json`, section « cerf »)
alerte_course 8, alerte_marche 6, alerte_immobile 3 (en cases), fuite_cases 4, calme_apres_s 2,
pied_s 0,5, vitesse_fuite 150, vitesse_marche 12, retour_min_s 60, retour_max_s 120, mitis_cases 8,
empreinte_tous_les_cases 2.

## Dans le jeu (2026-12-07)
- `game/scripts/faune/harde.gd` (classe `Harde` : décide pour le groupe) et `cerf.gd` (classe `Cerf` : un animal,
  son dessin, ses pas, ses empreintes) ; lettre « D » dans `zone.gd` et `zone_test.txt` (une harde, au sud-ouest,
  près du chemin) ; empreintes : `traces.gd` (sorte « sabot »).
- La harde ne se sauvegarde pas : elle est recréée à sa place à chaque partie.

## Questions ouvertes
Aucune.
