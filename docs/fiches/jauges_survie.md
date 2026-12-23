# Fiche : jauges de survie (vie, faim, soif), boire, manger, maladie

**Type** : système · **Statut** : validée (2026-12-06) — chiffres = réglages de départ (`reglages.json`, section
`survie` ; `objets.json` ; `difficulte.json`) · **Étape** : P

## En une phrase
Trois jauges toujours visibles en haut à gauche : la faim et la soif baissent lentement, on boit à la rivière et on
mange ce qu'on a récolté ; si on se néglige, le héros s'affaiblit puis perd de la vie.

## Les jauges
| Jauge | De pleine à vide | Remarques |
|---|---|---|
| Soif | **1 jour de jeu** (≈ 20 min) | 2 × plus vite en courant, 2 × plus vite si malade |
| Faim | **2 jours de jeu** (≈ 40 min) | idem |
| Vie | — | baisse si faim ou soif à 0 ; remonte seule si faim **et** soif > 50 % |

- **Sous 15 %** de faim ou de soif : le héros marche **25 % moins vite** et **ne peut plus courir** ; la jauge clignote.
- **À 0** : la vie baisse (réglage de départ : une jauge vide vide la vie en ½ jour ; les deux vides, 2 × plus vite).
- **Soin** : faim et soif au-dessus de 50 % → la vie remonte (réglage de départ : de 0 à pleine en 1 jour).

## Affichage
En haut à gauche : **cœur** (vie), **cuisse/pain** (faim), **goutte** (soif), chacun suivi d'une petite barre.
Icône **« malade »** (verte) à côté quand on est malade.

## Boire
- Au bord de l'eau (ou dans le gué), la main apparaît au-dessus de l'eau ; chaque appui sur Action = **une gorgée,
  +30 de soif** (le héros se baisse, message « +30 soif »).
- Chaque gorgée a un **risque de rendre malade** selon la difficulté : facile 0 %, **moyen 15 %**, difficile 25 %
  (`difficulte.json`, `risque_eau`). Difficulté utilisée pour l'instant : **moyen** (`reglages.json`).
- Soif déjà pleine : « Plus soif », rien ne se passe.

## Manger
- Dans le **sac** : choisir une place (clic / toucher, ou touches 1 à 8), puis **Action** (E / Espace / bouton main)
  ou toucher **« Manger »** sous la grille. Le jeu continue pendant ce temps.
- **Champignon** (des bûches) : comestible, **+15 faim**. **Baie** : **+8 faim, +3 soif**.
- Les champignons toxiques viendront avec le Bois-Noir (fiche à part).

## Malade
- Pendant **½ jour de jeu** : faim et soif baissent **2 × plus vite** ; icône « malade » près des jauges.
  Pas de perte de vie directe.

## À 0 de vie (provisoire, en attendant le feu de camp — semaine 4)
L'écran s'assombrit, le héros réapparaît au **point de départ**, jauges pleines, **sac gardé**, maladie effacée.

## Questions ouvertes
Aucune.
