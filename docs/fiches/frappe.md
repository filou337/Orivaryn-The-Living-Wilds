# Fiche : la frappe du héros (et la viande crue)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + animation + objet · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/mitis.md (parade « frapper le premier »)

## En une phrase
Un coup de bâton devant le héros : il fait fuir Mitis pendant son signal, chasse l'oiseau en piqué,
tue un lapin (viande crue) et secoue les buissons et les herbes.

## Arme
- Pour la démo, le héros frappe **toujours avec un bâton** (pas besoin de le fabriquer ; il n'est pas dans le sac).
- Plus tard : un bâton à fabriquer (1 brindille), et la hache frappera aussi (avec la fabrication).

## Caractéristiques (réglables dans `reglages.json`, section `frappe`)
| | |
|---|---|
| Portée | **1,5 case** devant lui, dans la direction du regard (un arc) |
| Durée du coup | **0,25 s** ; il ne bouge pas pendant le coup |
| Recharge | **0,5 s** avant le coup suivant |
| Bruit | comme la marche (3 cases pour Mitis) |
| Interdit | pendant une roulade, un dash, en ramassant, projeté |

## Commande
Clavier : **F** (changeable dans Paramètres → Touches). Tactile : un bouton **« poing »** près du bouton main.
Pas sur la touche Action (E), qui sert à ramasser.

## Ce qu'elle touche
| Cible | Effet |
|---|---|
| **Mitis pendant son signal** | elle crie, s'enfuit et revient dans 3 à 5 min (déjà décidé). Hors signal : rien (elle n'a pas de vie). |
| **L'oiseau en piqué** | pas de dégâts ; il s'enfuit (retourne sur Mitis) et ne repique pas avant 20 s. |
| **Un lapin** | il meurt et donne **1 viande crue** ; il réapparaît au terrier plus tard (comme après une fuite). Il faut l'approcher sans bruit. |
| **Buisson, herbes hautes** | les feuilles bougent (effet visuel seulement). |

## Viande crue (nouvel objet)
- Icône 16 × 16 : un morceau rose-brun avec un os clair.
- Se mange crue : **+ 10 faim**, avec le **même risque d'être malade** que l'eau non bouillie (`risque_eau` de la difficulté).
- Pile de 10. La cuisson au feu viendra avec les repas (partie Démo, « Repas cuits au feu »).

## Animation (3 images, 3 directions, jour et nuit)
1. Il lève le bâton (brun bois). 2. Il frappe (bâton tendu devant). 3. Il revient.
- Une **traînée en arc** papier de 1 px montre la zone touchée (dessinée par le jeu, pendant l'image 2).
- Le bâton n'apparaît que pendant le coup.

## Outil
`art/outils/generer_frappe_heros.py` (`--apercu` pour valider) ; icône dans `art/outils/generer_recolte.py`.

## Dans le jeu (fait le 2026-12-07)
- `scripts/heros/heros.gd` : `_peut_frapper`, `_commencer_frappe`, `_frapper`, `_toucher` ; l'arc est dessiné
  dans `_dessiner_indications`. Le coup touche une fois, quand le bâton s'abat (image 2).
- Ce qui peut être frappé est dans le groupe **« frappables »** et a une fonction `recevoir_frappe()` :
  Mitis (`mitis.gd`), l'oiseau (`oiseau_mitis.gd`), le lapin (`lapin.gd`), le buisson (`buisson.gd`),
  les herbes hautes (`herbes_hautes.gd`). `rayon_frappe` (facultatif) : la taille de la cible (Mitis : 14 px).
- Viande crue : `objets.json` (`"crue": true`) ; le risque d'être malade est dans `EtatJoueur.manger`.
- Touche : `commandes.gd` (« frapper », F) ; bouton « poing » : `controles_tactiles.gd`.

## Questions ouvertes
Aucune.
