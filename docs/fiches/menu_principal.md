# Fiche : menu principal

**Type** : interface · **Statut** : à valider · **Étape** : D (fait en avance, 2026-12-07)

## En une phrase
Le premier écran du jeu : la forêt qui vit en fond, le titre, et quatre boutons.

## Fond
- La zone du jeu (forêt de test), **sans le héros** : lapins, oiseaux, rivière, feux éteints.
- La caméra glisse très lentement d'un bout à l'autre de la carte, et revient.
- Le cycle jour/nuit tourne (même lumière qu'en jeu), mais **rien ne compte** : faim, soif et heure de la partie
  ne bougent pas pendant le menu (l'heure de la partie est reprise de la sauvegarde).

## Titre (fiche titre.md)
Le logo dessiné « ORIVARYN » (×2, lierre), « — HUSHWILD — » dessous, des lucioles autour : voir docs/fiches/titre.md.

## Boutons (au centre, l'un sous l'autre, grandes zones tactiles)
| Bouton | Quand | Ce qu'il fait |
|---|---|---|
| **Continuer** | seulement s'il y a une sauvegarde | reprend la partie (au dernier feu, comme aujourd'hui) |
| **Nouvelle partie** | toujours | ouvre le choix de difficulté ; s'il y a une sauvegarde, d'abord « Sûr ? Toucher encore » (elle sera effacée) |
| **Paramètres** | toujours | la fenêtre Paramètres, sans les lignes « Difficulté » et « Menu principal » |
| **Quitter** | seulement sur ordinateur | ferme le jeu (sur téléphone : bouton retour du téléphone) |

Clavier : haut / bas pour choisir, Entrée / Action pour valider. Souris et tactile : toucher le bouton.

## Choix de la difficulté (après « Nouvelle partie »)
Trois boutons **Facile / Moyen / Difficile** (Moyen choisi d'avance) avec une ligne d'explication sous celui
qui est choisi, et **Retour**. Toucher un niveau lance la partie (elle commence 2 min avant le soir, comme aujourd'hui).
- Facile : « En mourant, tu gardes la moitié du sac. L'eau ne rend pas malade. »
- Moyen : « En mourant, ton sac t'attend là où tu es tombé. »
- Difficile : « En mourant, ton sac est perdu. Malus plus fort, eau risquée. »
(textes tirés de `difficulte.json` ; à changer dans `menu.gd` si on change les réglages)

## Retour au menu depuis le jeu
- Dans les Paramètres, la ligne **« Nouvelle partie » est remplacée par « Menu principal »**, avec
  « Sûr ? Toucher encore ».
- **On ne sauvegarde pas en revenant au menu** : la partie ne se sauvegarde qu'aux feux de camp (règle actuelle).
  « Continuer » reprend donc au dernier feu, comme quand on ferme le jeu.

## Lancement
Le jeu s'ouvre toujours sur ce menu (plus de reprise automatique de la partie).
F9 (outil de test) garde son rôle : nouvelle partie immédiate.

## Questions ouvertes
Validation de la fiche.
