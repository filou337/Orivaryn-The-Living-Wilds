# Fiche : la hache coupe les arbres

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + décor · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/etabli.md (la hache), arbre.md, recolte_progressive.md

## En une phrase
Hache en main, on frappe un arbre : 3 coups pour un petit, 6 pour un grand ; il tombe, donne du bois, laisse une
souche qui repousse lentement (pousse, puis petit arbre).

## Couper
- **Hache tenue en main** (gauche ou droite) et **frapper** (bouton poing / F) au pied de l'arbre : chaque coup
  secoue l'arbre, fait tomber quelques feuilles et sauter des **copeaux**. Le geste est le coup actuel, la hache
  visible dans la main.
- **Petit arbre : 3 coups ; grand : 6.** Au dernier, il **tombe** (il bascule du côté opposé au héros en 0,7 s et
  s'efface), une **souche** reste à sa place (elle bloque le passage).
- Avec la hache, le coup ne fait plus tomber de branche (il coupe).
- Sans hache (poing, bâton taillé) : rien de nouveau (branches comme avant).
- **On ne coupe pas** les arbres-refuges ni les arbres du bord de la carte.

## Ce qu'on gagne
| Arbre | Gain |
|---|---|
| Petit | 3 bois |
| Grand | 6 bois + 2 branches |
| Bouleau (en plus) | 2 écorces |
- Directement dans le sac ; **sac plein** : le reste dans un petit **baluchon** au pied de la souche (Action pour
  le reprendre). Ce baluchon-là n'est pas gardé à la sauvegarde.

## Le bruit
- Chaque coup est un **bruit fort** (comme courir) : Mitis l'entend si elle est à portée, et de loin le soir et
  la nuit (comme les coups sur les arbres aujourd'hui). Les **oiseaux posés** à moins de 6 cases s'envolent.

## La repousse (sauvegardée)
- **3 jours** : une **jeune pousse** sort de la souche. **6 jours** : un **petit arbre** de la même espèce (un grand
  coupé revient petit). On peut le recouper.
- La souche ne s'enlève pas pour l'instant (la pelle, plus tard).

## Dessins (aperçu : `art/export/decors/apercu_souche.png`)
Une souche par espèce et taille (le bas du tronc, coupe sable et cerne caramel), la jeune pousse.
Outil : `art/outils/generer_souche.py` (`--apercu`). La chute et les copeaux sont dessinés par le jeu.

## Réglages (`game/data/reglages.json`, section « hache »)
coups_petit 3, coups_grand 6, pousse_jours 3, arbre_jours 6, oiseaux_cases 6.

## Dans le jeu (2026-12-07)
- `game/scripts/monde/arbre.gd` : `_coup_de_hache`, `_abattre` (chute), `_devenir_souche`, `_repousser`,
  `_redevenir_arbre`, `restaurer` ; `coupable` est réglé par `zone.gd` (`_placer_arbre`) ; sauvegarde : clé
  « arbres » (moment de la coupe et taille).
- Sur la carte de test : 38 arbres coupables sur 155 (les autres sont au bord, ou des arbres-refuges).

## Questions ouvertes
Aucune.
