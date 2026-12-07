# Fiche : l'établi (et les objets à poser)

**Type** : décor + système + objets · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/fabrication.md, feu_de_camp.md, torche.md

## En une phrase
On fabrique un établi à la main, on le pose où l'on veut ; près de lui, un onglet « Établi » du sac donne des
recettes plus avancées : feu de camp à poser, outils, planches, colle, gourde, torche longue.

## Apparence
- **Un gros rondin fendu** (le plat dessus, bois clair et cernes ; l'écorce sur le côté) posé sur **deux pierres**,
  une **corde enroulée** dessus, une **hachette en silex plantée** au bout. **28 × 18**. Bloque le passage.

## Construire et poser
- Recette **à la main** (onglet Fabriquer) : **Établi = 4 bois + 2 cordes + 2 pierres, 4 s** → l'objet « établi »
  va dans le sac (objet **à poser**, comme le feu de camp).
- Dans le sac, un objet à poser a un bouton **« Poser »** (ou Action) : le sac se ferme, un **fantôme** de l'objet
  apparaît **1 case devant le héros**, calé sur la grille des cases : **papier** si la place est libre,
  **abricot** sinon. Il suit le héros. **Action** : posé (retiré du sac). **Rouvrir le sac** : annulé.
- Place libre : herbe, terre ou chemin ; pas d'eau ni de gué ; aucune chose déjà là (arbre, rocher, buisson,
  établi, feu…).
- **Plusieurs établis** possibles. Sauvegardés avec la zone.

## S'en servir
- **Action (appui court)** près d'un établi : le sac s'ouvre sur l'onglet **« Établi »** (3e onglet, présent
  seulement près d'un établi). Même présentation que « Fabriquer » (une case par recette, ingrédients, outils).
- Pendant la fabrication, le héros est **debout de dos face à l'établi**, il **travaille** (2 images : un bras levé,
  puis baissé), quelques **copeaux** sautent ; la barre se remplit ; bouger / frapper / rouler / être touché annule.
- **Appui long (1 s, cercle)** près d'un établi : on le **démonte**, on récupère **2 bois, 1 corde, 1 pierre**.

## Le feu de camp qu'on pose
- Recette à l'établi ; se pose comme l'établi. Il marche **comme les foyers de la carte** (allumer, nourrir, soin,
  protection, sauvegarde, réapparition).
- **Éteint**, appui long (1 s) : on le **démonte** (**3 pierres**). Allumé : non. Les foyers de la carte ne se
  démontent pas.

## Outils nécessaires
- Une recette peut demander un **outil** en plus des ingrédients : il faut l'avoir (sac ou main), **il n'est pas
  retiré** et ne s'use pas. Affiché « outil : hache » (gris si on ne l'a pas).

## Les recettes de l'établi (`game/data/recettes.json`)
| Résultat | Ingrédients | Outil | Durée |
|---|---|---|---|
| Feu de camp (à poser) | 6 pierres + 3 bois | — | 4 s |
| Hache | 1 bâton taillé + 2 pierres + 1 corde | — | 4 s |
| Pioche | 1 bâton taillé + 3 pierres + 1 corde | — | 4 s |
| Pic en pierre | 1 branche + 1 pierre + 1 fibres | — | 3 s |
| Couteau | 2 pierres + 1 fibres | — | 3 s |
| Planche | 2 bois | hache | 3 s |
| Pelle | 1 bâton taillé + 1 planche + 1 corde | — | 4 s |
| 2 cordes | 5 fibres | — | 3 s |
| Colle (goudron de bouleau) | 3 écorces + 1 bois | couteau | 3 s |
| Gourde | 2 écorces + 1 corde + 1 colle | couteau | 4 s |
| Torche longue (allumée) | 1 bâton taillé + 2 écorces + 1 corde + 1 colle | — | 4 s |

- **Torche longue** : une torche qui **brûle 6 min** avec un **halo de 3 cases** (même usage que la torche).
- **Hache, pioche, pic, couteau, pelle** : se tiennent en main (petit dessin) ; **frappe à 2 cases** comme le bâton
  taillé. Leurs vrais usages (couper, casser, creuser…) : plus tard, chacun sa fiche.
- **Planche, colle, gourde** : rien d'autre pour l'instant (construction de cabane / tente, gourde : plus tard).

## Dessins (aperçu : `art/export/objets/apercu_etabli.png`)
L'établi (et ses fantômes papier / abricot), 12 icônes, 5 outils tenus en main, la pose « travaille » (jour, nuit).
Outil : `art/outils/generer_etabli.py` (`--apercu`).

## Dans le jeu (2026-12-07)
- `game/scripts/monde/etabli.gd` (classe `Etabli`) ; la pose, les cases occupées et la sauvegarde (« poses ») dans
  `zone.gd` (`case_libre`, `poser`, `retirer_pose`) ; le fantôme et l'appui long dans `heros.gd` (`_maintenir`,
  `commencer_pose`) ; l'onglet et le bouton « Poser » dans `inventaire.gd`.
- Objets et recettes : `game/data/objets.json` (`a_poser`, `tenu`, `duree_s` / `halo_cases` des torches),
  `game/data/recettes.json` (`etabli`, `outils`).
- Pour poser, il faut d'abord lâcher Action (l'appui qui ferme le sac ne pose pas).

## Questions ouvertes
Aucune.
