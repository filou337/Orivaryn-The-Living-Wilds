# Fiche : la fabrication à la main (et l'écorce)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + objets + petits dessins · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/torche.md, recolte_progressive.md, arbre.md (bouleau : écorce), frappe.md (bâton taillé)
Plus tard : l'établi (sa propre fiche), où l'on fabriquera le feu de camp et les outils.

## En une phrase
Dans le sac, un onglet « Fabriquer » : on choisit une recette, le héros s'accroupit et bricole quelques secondes
(une barre se remplit), puis l'objet est fait — dont la torche, allumée sans feu.

## L'écorce
- **Au pied d'un bouleau**, l'icône main apparaît : **maintenir Action 0,8 s** (cercle, il se penche) : **+1 écorce**.
- Pelé, le tronc montre une **petite tache caramel / bois (2 × 3 px)** à 11 px du sol ; il **redonne de l'écorce
  au bout d'1 jour**.
- Icône : un rouleau d'écorce blanche striée d'encre, l'intérieur caramel au bout. Pile : 20.

## L'onglet « Fabriquer »
- En haut de la fenêtre du sac : **« Sac » | « Fabriquer »**. On change d'onglet en touchant son nom, ou avec **R**.
- Fabriquer : **une case par recette** (l'icône du résultat, grisée s'il manque quelque chose), comme les places du
  sac ; dessous, la recette choisie : son nom et sa durée, puis ses ingrédients, un par ligne (**ce qu'on a / ce qu'il
  faut**, en gris s'il en manque). (Une ligne par recette ne tenait pas dans la largeur du sac.)
- Choisir une ligne (toucher ou cliquer, touches **1 à 3** ; le survol à la souris ne fait que l'entourer), puis le
  bouton **« Fabriquer »** (ou **Action**) : c'est la recette choisie qui est fabriquée.

## Pendant la fabrication
- Le sac **se ferme**, le héros **s'accroupit** (pose « fabrique » : les mains frottent une brindille, 2 images),
  une **barre papier** se remplit au-dessus de sa tête.
- **Bouger, frapper, rouler** (ou être touché) : **annulé**, rien n'est perdu. Les ingrédients sont retirés **à la fin**.
- Il fait **autant de bruit qu'une récolte** (Mitis l'entend de près).
- Torche : en plus, de **petites étincelles abricot et sable** jaillissent de ses mains.
- À la fin : l'objet va dans le sac (sac plein : message « Sac plein », rien n'est retiré). La **torche** sort
  **allumée dans une main libre** (gauche d'abord) ; mains pleines : dans le sac, éteinte.

## Les recettes (`game/data/recettes.json`)
| Résultat | Ingrédients | Durée |
|---|---|---|
| Torche (allumée) | 1 branche + 1 écorce + 1 fibres | 3 s |
| Corde | 3 fibres | 2 s |
| Bâton taillé | 1 branche + 1 pierre | 2 s |

## Les nouveaux objets
- **Corde** : rien pour l'instant (servira à l'établi, aux outils, à la gourde). Icône : corde enroulée sable / caramel.
  Pile : 10.
- **Bâton taillé** : se tient en main (comme la torche, petit dessin 7 × 14, pointe claire). Tenu, la **frappe porte
  à 2 cases au lieu de 1,5** ; le reste ne change pas. Ne s'use pas. Pile : 1.

## Dessins (aperçu : `art/export/objets/apercu_fabrication.png`)
Icônes écorce, corde, bâton taillé ; le bâton tenu ; la pose « fabrique » (2 images, jour et nuit) ; le bouleau
intact et pelé. Outil : `art/outils/generer_fabrication.py` (`--apercu`).

## Dans le jeu (fait le 2026-12-07)
- `data/recettes.json` (lu par `Reglages.recettes_a_la_main()`) ; `data/objets.json` : écorce, corde, bâton taillé,
  source « ecorce ».
- `monde/arbre.gd` : le bouleau a un `Recoltable("ecorce")` et la tache `_pelure`.
- `interface/inventaire.gd` : onglets « Sac » / « Fabriquer » (touche R : action « onglet », non modifiable).
- `heros/heros.gd` : `commencer_fabrication`, `_fabriquer`, la barre et les étincelles dans `_dessiner_indications` ;
  le bâton tenu dans `_animer_torches`.
- `autoload/etat_joueur.gd` : `peut_fabriquer`, `fabriquer`, `donner_torche_allumee`, `portee_frappe_cases`.

## Questions ouvertes
Aucune.
