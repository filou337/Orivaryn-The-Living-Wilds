# Fiche : la pile de pierres (vers la Gueule)

**Type** : décor · **Statut** : **à valider** (idée acceptée le 2026-12-23 ; apparence et détails à valider) · **Étape** : D
Lié à : passage_grotte.md, rocher.md, enigmes_demo.md, `docs/idees_recherche.txt` (idée 1)

## En une phrase
Deux petites piles de pierres plates, posées là par quelqu'un, qui donnent envie de quitter le chemin et mènent l'œil
jusqu'à l'entrée de la Gueule, sans texte ni flèche.

## Pourquoi
L'entrée est cachée dans les pins : on peut ne jamais la trouver. Un objet « pas à sa place » attire même les joueurs
débutants (étude de 2021, voir `idees_recherche.txt`). La nature n'empile pas les pierres : quelqu'un est passé.

## Apparence (proposition)
- **1 case** : 10 px de large, 14 px de haut. **Quatre pierres plates** de plus en plus petites, la plus haute un peu
  de travers.
- Couleurs des rochers (pierre claire, gris, taupe, pierre sombre), lumière en haut à gauche, un peu de mousse en bas.
- La pierre du haut est **claire**, pour se détacher de l'herbe et des pins. Une ombre au pied, comme les rochers.
- Une seule image, jour et nuit : elle s'assombrit avec le reste du monde.

## Où on la trouve
Carte de la Lisière (colonne, ligne, en partant de 0) :

| Pile | Case | Ce qu'on voit de là |
|---|---|---|
| 1 | (35, 10) | juste au-dessus du chemin, après le gué ; on voit la pile 2, trois cases plus haut |
| 2 | (35, 7) | l'entrée de la Gueule, quatre cases plus haut |

Ces deux cases sont libres et aucun arbre ne les cache. Le bout du chemin, lui, est sous l'arbre-refuge : une pile y
serait invisible. La carte actuelle est une zone de test : dans la vraie Lisière, on gardera la règle (**de chaque
pile on voit la suivante**), pas forcément les cases.

## Caractéristiques (proposition)
| Caractéristique | Valeur |
|---|---|
| Bloque le passage | oui, le bas seulement, comme un rocher moyen |
| Se récolte, se casse | non : le repère ne doit pas pouvoir disparaître |
| Sauvegarde | rien à garder |
| Animaux | ils la contournent |

## Interactions avec le joueur
Aucune : on la voit, on se demande qui l'a posée. (Voir la question 2.)

## Animations et sons
Aucun.

## À créer (petit)
Une image, une lettre de carte, quelques lignes dans `zone.gd`, un test : les deux cases sont atteignables à pied, et
chaque pile est assez près pour voir la suivante à l'écran (320 × 180).

## Questions ouvertes
1. L'apparence te va-t-elle ? Quatre pierres, celle du haut claire et de travers.
2. Action devant la pile : **rien**, ou une courte pensée du héros (« Quelqu'un est passé par ici. ») ? Je propose rien
   pour l'instant : les pensées du héros n'existent pas encore et auront leur propre fiche.
3. Un des quatre signes des Veilleurs gravé sur la pile 2 ? Je propose oui, mais plus tard, quand les signes seront
   dessinés avec la fresque.
4. Et si on la frappe ? Je propose : rien, le coup passe à côté.

## Décisions
- 2026-12-23 : oui à une pile de pierres qui mène à la Gueule.
