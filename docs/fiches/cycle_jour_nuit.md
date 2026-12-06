# Fiche : cycle jour / nuit

**Type** : système · **Statut** : validée (2026-12-06) — les valeurs chiffrées sont des réglages de départ, dans `game/data/reglages.json` · **Étape** : P (build n°1)

## En une phrase
Une journée complète dure 20 minutes ; la nuit assombrit le monde et les cheveux du héros passent au brun.

## Caractéristiques
| Caractéristique | Valeur proposée |
|---|---|
| Durée totale | 20 min réelles |
| Jour | ~13 min |
| Crépuscule | ~1 min (fondu) |
| Nuit | ~5 min |
| Aube | ~1 min (fondu) |
| Début de partie | réglable (`heure_depart_s`) ; pour les tests du prototype : 2 min avant le crépuscule (décidé le 2026-12-06), le matin plus tard |
| Debug | touche T : le temps passe 20 × plus vite |

## Rendu
- Le jour : couleurs normales.
- Crépuscule : teinte chaude (abricot / caramel).
- Nuit : le monde s'assombrit et bleuit vers le **bleu nuit #2E3A55** (ajouté à la palette ; servira aussi à l'eau et aux grottes).
- Cheveux du héros : fondu de l'encre (jour) vers le brun kraft (nuit) pendant le crépuscule, et l'inverse à l'aube.

## Effets sur le jeu (plus tard, rappel)
Créatures plus actives la nuit, dormir au feu pour passer la nuit, lucioles, oiseaux absents.

## Interface
- Une petite icône soleil / lune en haut à droite indique le moment de la journée.
