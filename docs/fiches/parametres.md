# Fiche : menu Paramètres

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système / interface · **Statut** : validée (2026-12-06) · **Étape** : P

## En une phrase
Un engrenage en haut à droite ouvre une fenêtre Paramètres qui met le jeu en pause : difficulté, commandes
tactiles, affichage, vibrations et nouvelle partie.

## Ouvrir / fermer
- **Engrenage** (papier et encre) en haut à droite, à gauche du sac. Clavier : **Échap** ou **P**, ou **Entrée**
  (ajouté le 2026-12-07 ; une fois la fenêtre ouverte, Entrée **valide la ligne choisie**, comme E / Espace).
- Le **jeu se met en pause** (jauges, temps, animaux, feux) ; il reprend à la fermeture (bouton « Reprendre », Échap, P).
- Fenêtre papier au centre de l'écran, contour encre, une ligne par réglage.
- **Tactile / souris** : toucher une ligne fait défiler sa valeur. **Clavier** : haut / bas pour choisir la ligne,
  gauche / droite ou Action (E, Espace) pour changer la valeur.

## Les réglages
| Ligne | Valeurs | Par défaut | Gardé dans |
|---|---|---|---|
| Difficulté | Facile / Moyen / Difficile | Moyen | la sauvegarde de la partie |
| Gaucher | Non / Oui (joystick à droite, boutons Action et Courir à gauche) | Non | les paramètres |
| Taille des boutons | Petite / Normale / Grande (× 0,75 / 1 / 1,25) | Normale | les paramètres |
| Boutons visibles | Peu / Moyen / Beaucoup (transparence) | Moyen | les paramètres |
| Boutons tactiles sur PC | Auto (après un premier toucher) / Toujours / Jamais — *PC seulement* | Auto | les paramètres |
| Plein écran | Non / Oui (aussi **F11**) — *PC seulement* | Non | les paramètres |
| Taille de l'interface | Normale / Grande | Normale | les paramètres |
| Horloge | Oui / Non | Oui | les paramètres |
| Vibrations | Oui / Non (préparé : rien ne vibre encore, l'instinct s'en servira) | Oui | les paramètres |
| Volume des effets | 100 / 75 / 50 / 25 / Coupé (pas, chocs, feu, cœur, Mitis) | 100 | les paramètres |
| Volume de l'ambiance | 100 / 75 / 50 / 25 / Coupé (forêt, grotte ; plus tard la musique) — ajouté le 2026-12-14, fiche sons.md | 100 | les paramètres |
| **Menu principal** | toucher deux fois (« Sûr ? Toucher encore ») ; ne sauvegarde pas (fiche menu_principal.md) | — | — |
| **Reprendre** | ferme la fenêtre | — | — |

- **Difficulté** : modifiable à tout moment, elle vaut dès la prochaine mort. Elle se choisit au début d'une nouvelle partie (menu principal).
- **Taille de l'interface « Grande »** : le jeu s'affiche en 320 × 180 pixels agrandis ; tout doubler ne tiendrait pas
  à l'écran. « Grande » double donc les **petits éléments** : jauges, horloge, engrenage et bouton sac.
  La fenêtre du sac et celle des paramètres restent à leur taille.
- « Nouvelle partie » est dans le menu principal (avec le choix de la difficulté) depuis le 2026-12-07.
- Les paramètres (tout sauf la difficulté) sont gardés dans `user://parametres.json`, même après une nouvelle partie.

## Changer les touches (PC seulement) — ajouté le 2026-12-07
- Ligne **« Touches »** dans les Paramètres (PC seulement) : elle ouvre une seconde fenêtre (le jeu reste en pause).
- Une ligne par commande : **haut, bas, gauche, droite, courir, dash / roulade (C), action, sac, paramètres**, avec **deux touches**
  chacune (principale et seconde). Les outils de test (T, F9), F11 et Entrée ne changent pas.
- Toucher une case (ou la choisir au clavier puis Action / Entrée) : elle affiche « Appuie sur une touche... » ;
  la touche suivante la remplace. **Échap annule.** **Retour arrière** vide la case (sauf si c'est la dernière
  touche de la commande : il en faut au moins une).
- **Touches réservées** (refusées, message « Touche réservée ») : Échap (annuler), Entrée (valider), F9, F11, T.
- Si la touche sert déjà à une autre commande : **échange automatique** (l'autre commande récupère l'ancienne touche).
- Boutons **« Touches par défaut »** (deux touches pour confirmer) et **« Retour »**.
- Les touches sont reconnues par leur **position sur le clavier** (comme aujourd'hui) et affichées avec le nom
  de ton clavier (Z en AZERTY, W en QWERTY). Gardées dans `user://parametres.json`, même après une nouvelle partie.
- Par défaut : haut Z / flèche haut, bas S / flèche bas, gauche Q / flèche gauche, droite D / flèche droite,
  courir Maj, action E / Espace, sac I / Tab, paramètres Échap / P (positions AZERTY).

## Questions ouvertes
Aucune : fiche validée le 2026-12-06.
