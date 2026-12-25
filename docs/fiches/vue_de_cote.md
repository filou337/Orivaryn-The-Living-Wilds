# Fiche : la vue de côté

**Type** : système
**Statut** : validée (2026-12-25), sauf les bêtes de côté ; les meubles ont leur fiche (meubles_cabane.md)
**Étape** : après la démo, la cabane d'abord ; falaises et sous l'eau restent en 1.1
Liée à : cabane.md, passage_grotte.md, arbre_refuge.md, instinct.md, sol.md (herbes hautes), epreuves_enigmes.md.

## En une phrase
À certains endroits, le jeu passe en vue de côté : on y saute, on y grimpe, et on découvre ce que la vue de dessus
cachait (un objet derrière un arbre, une bête dans les herbes hautes, la clé d'une énigme).

## Décidé par le porteur (2026-12-25)
- **Le mélange** : la vue change à des endroits précis, et le joueur y choisit de changer de vue. Pas de bascule
  partout.
- **Elle sert à** : résoudre certaines énigmes ; voir des bêtes cachées (herbes hautes ou autres) ; atteindre un
  objet que la vue de dessus ne montre pas, parce qu'un arbre ou autre chose le cache.
- **Premier lieu** : la cabane.
- **Saut et escalade**, tous les deux. **Une chute blesse.**
- **Il y a des bêtes** dans cette vue.
- **Le moment** : laissé au choix de Claude → après la démo (voir le kanban).

## Deux sortes d'endroits
| | Un lieu | Un point de vue |
|---|---|---|
| Exemple | l'intérieur de la cabane, plus tard une grotte | un gros arbre, un carré d'herbes hautes |
| Entrer | Action devant la porte, comme aujourd'hui | Action sur l'endroit marqué |
| Ce qu'on voit | une pièce entière | une petite scène de côté de ce coin-là |
| Sortir | la porte | les bords de la scène, ou Action au point d'entrée |

- Passage : le fondu au noir de la grotte (0,5 s + 0,5 s).
- **Un indice vu d'en haut** à chaque point de vue (un reflet, une trace, l'herbe qui bouge) : sans lui, personne ne
  penserait à changer de vue.
- Un objet caché ne se ramasse **que de côté** ; d'en haut, on n'en voit que l'indice.

## Le premier lieu : la cabane
- Une pièce qui tient dans l'écran (320 × 180), avec les décors de la vignette : mur de planches, fenêtre et son
  ciel, cheminée si elle est bâtie.
- Pour sauter et grimper : une **échelle** et une **mezzanine** sous le toit, vide au départ.
- **Les meubles** : le joueur les fabrique et les installe (lit, boîte de rangement…). La cabane est vide
  au départ. Fiche : meubles_cabane.md (validée).
- Dormir, coffre, feu, torche, sortir : on va **devant** la chose et on fait Action, au lieu du panneau à boutons.
- Rien d'autre ne change : le temps, la faim et la soif continuent, dormir sauvegarde, on réapparaît devant la porte.
- **Pas de bête dangereuse dedans.** La fiche cabane.md (validée) en fait un refuge où personne ne peut atteindre le
  héros. On y apprend les gestes au calme ; les bêtes sont dans les endroits suivants.

## Commandes (aucun bouton en plus)
| Geste | Clavier | Tactile |
|---|---|---|
| Marcher, courir | gauche / droite, Courir | joystick, Courir |
| **Sauter** | la touche Élan (C) | le bouton Élan |
| **Grimper, descendre** | haut / bas devant une échelle | joystick haut / bas |
| Agir, frapper | comme aujourd'hui | comme aujourd'hui |

Dans cette vue, l'élan et la roulade laissent donc la place au saut.

## Caractéristiques (à régler en jouant, dans `game/data/reglages.json`)
| Caractéristique | Valeur proposée |
|---|---|
| Hauteur de saut | 2 cases |
| Chute sans mal | jusqu'à 3 cases |
| Chute qui blesse | 10 de vie par case au-delà de 3 ; peut tuer |
| Vitesse d'escalade | la moitié de la marche |

## Les bêtes
- Seulement des **animaux déjà dans le jeu** (lapin, loup…), pas de nouvelle créature.
- Point de vue sur des herbes hautes : on voit ce qui s'y cache avant d'y entrer (rien, un lapin, un loup tapi).
- Quelles bêtes attaquent de côté, et comment : à décider avec le premier point de vue dehors.

## Dessins à faire
- Héros : les profils existent (repos, marche, course, frappe, ramasse, roulade) et une escalade de dos en 2 images.
  Il manque le **saut** et la **chute**. (`heros_tombe_cote` le montre renversé, après un coup.)
- Cabane : la pièce de côté, l'échelle, la mezzanine.

## Dans le code (piste, à vérifier au moment de coder)
- Un script à part pour le héros de côté (gravité, saut, échelle), qui lit et modifie `EtatJoueur`.
- `heros.gd` (plus de 1 500 lignes) garde la vue de dessus ; on n'en sort que ce que les deux vues partagent.

## Étapes
1. La cabane : marcher, sauter, grimper, tomber, ressortir. **On la joue, et on décide si on continue.**
2. La cabane complète : dormir, coffre, feu, torche, et les meubles à fabriquer (meubles_cabane.md).
3. Un point de vue dehors : un objet caché derrière un arbre.
4. Les herbes hautes et leurs bêtes.
5. Une énigme qui demande de changer de vue.

## Questions ouvertes
1. Les bêtes de côté : lesquelles attaquent, et comment (avec le premier point de vue dehors).
2. Les herbes hautes cachent-elles aussi le héros des loups ? (déjà posée dans a_verifier.md)

## Décisions (2026-12-25)
- La cabane reste calme ; les bêtes sont dans les autres endroits.
- Chute : sans mal jusqu'à 3 cases, puis 10 de vie par case en plus ; **elle peut tuer** (mort normale).
- La mezzanine est vide au départ : **le joueur fabrique lui-même ses rangements et ses meubles** (lit, boîte de
  rangement…).
