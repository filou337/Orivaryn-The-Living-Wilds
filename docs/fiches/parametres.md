# Fiche : menu Paramètres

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
| **Nouvelle partie** | toucher deux fois (« Sûr ? Toucher encore ») | — | — |
| **Reprendre** | ferme la fenêtre | — | — |

- **Difficulté** : modifiable à tout moment, elle vaut dès la prochaine mort. Une nouvelle partie démarre en « Moyen ».
- **Taille de l'interface « Grande »** : le jeu s'affiche en 320 × 180 pixels agrandis ; tout doubler ne tiendrait pas
  à l'écran. « Grande » double donc les **petits éléments** : jauges, horloge, engrenage et bouton sac.
  La fenêtre du sac et celle des paramètres restent à leur taille.
- Le bouton « Nouvelle partie » **quitte le sac** et vient ici.
- Les paramètres (tout sauf la difficulté) sont gardés dans `user://parametres.json`, même après une nouvelle partie.

## Questions ouvertes
Aucune : fiche validée le 2026-12-06.
