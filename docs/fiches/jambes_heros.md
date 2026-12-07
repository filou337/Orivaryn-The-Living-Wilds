# Fiche : jambes du héros

**Type** : personnage (retouche) · **Statut** : validée (2026-12-06) · **Étape** : P

## En une phrase
Des jambes plus longues et plus souples : pantalon kraft, chaussures encre, genoux qui plient pendant la marche.

## Apparence
- Case du héros : **16 × 18** (au lieu de 16 × 16) ; tête et buste **inchangés**, +2 pixels de jambes.
- **Pantalon kraft** (#6E4A38), contour encre sur les côtés ; **chaussures encre** (3 pixels).
- De profil : la jambe du fond est en **écorce** (#3B2A22, plus sombre) au lieu du gris.
- Jour et nuit : mêmes jambes (seuls les cheveux changent).

## Animations
| Animation | Images | Ce qui change |
|---|---|---|
| Repos (face, dos, profil) | 1 | jambes droites, pieds à plat |
| Marche face / dos | 4 | pas posé (pieds écartés), passage (une jambe pliée, pied levé, corps qui monte d'1 pixel) |
| Marche profil | 6 | contact (jambe avant tendue, l'autre sur la pointe), appui, passage (genou plié vers l'avant) |
| Ramasser (accroupi) | 1 | corps 3 pixels plus bas, genoux pliés |

La course utilise la marche, plus rapide (comme avant).

## Corrections
- 2026-12-07 : de profil, un reste des anciennes jambes grises et une tête qui se détachait du buste
  (2 images) donnaient l'impression de membres détachés ; corrigé dans le générateur.

## Outil
`art/outils/generer_jambes_heros.py` (`--apercu` pour seulement l'aperçu). Le haut du corps n'est jamais modifié.

## Questions ouvertes
Aucune : aperçu validé le 2026-12-06.
