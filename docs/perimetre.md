# Périmètre

Toute idée hors de ce périmètre va dans [plus-tard.md](plus-tard.md), sans exception.

## Étapes

| Étape | Contenu | Heures cumulées | Critère de passage |
|---|---|---|---|
| **Prototype** | Vue de dessus : déplacement, eau et baies, faim et soif, un feu. Formes simples. | 60–90 h | Boire, manger et survivre une nuit est agréable 5 min pour 3 personnes extérieures. |
| **Démo itch.io** | 1 zone extérieure + 1 grotte sombre + le début de l'histoire. Graphismes finaux, sauvegarde, 15–20 min. | ~220–300 h | Les joueurs ont envie de continuer l'histoire ; la grotte et la nuit créent de la tension. |
| **V1 PC** | 1 biome, 3 zones extérieures, 3 grottes/intérieurs, 10–15 recettes, une fin. 1–2 h de jeu. | ~480–720 h | Jeu complet sans bug bloquant ; 12 testeurs Android identifiés. |
| **Play Store** | Tactile, interface adaptée, test fermé (12 testeurs × 14 j), publication. | ~550–850 h | Test fermé réussi ; tactile validé sur 3 téléphones. |
| **Mise à jour 1.1** | Vue de côté (la cabane commence juste après la démo, fiche vue_de_cote.md) : grottes, intérieurs, falaises, sous l'eau, nouveau contrôleur, second tileset. | +120–170 h | — |

## Dans la V1

- Vue de dessus **en 3/4** (comme Eastward), héros en 4 directions.
- Un biome : **forêt de lisière, ruines anciennes et grottes**.
- Cycle jour/nuit ; les cheveux du héros changent de couleur (encre le jour, brun kraft la nuit).
- Vie, faim, soif + instinct (gardé pour les loups et l'ours qui menacent : docs/fiches/instinct.md).
- **Plus de créature cachée** (décidé le 2026-12-14 : Mitis est retirée). Le jeu repose sur la survie,
  l'exploration, une intrigue écrite avec soin, beaucoup d'énigmes, les jeux d'ombre et de lumière, le contact
  avec la nature (sons des animaux, des végétaux, du temps qu'il fait) et des épreuves. Cadres validés :
  docs/fiches/intrigue.md et docs/fiches/epreuves_enigmes.md ; chaque chapitre, épreuve et énigme aura sa fiche.
- Animaux dangereux : loups, ours (déjà en jeu). Frapper, roulade et arbres-refuges restent des parades.
- 3 zones : la Lisière (+ grotte la Gueule), le Bois-Noir (+ Sanctuaire des Veilleurs),
  le Marais des Brumes (+ grotte les Racines, la fin). Chasse et pêche.
- Faune paisible (lapins, cerfs, oiseaux…), personnages secondaires (survivant, marchand).
- Ressources qui repoussent, champignons toxiques, torche qui s'use, dormir au feu, carte et boussole,
  inventaire qui s'agrandit, météo (pluie, brouillard), marche + course, herbes hautes comme cachette.
- Mort : retour au dernier feu de camp, malus temporaire qui s'estompe petit à petit. Les objets perdus
  restent **là où le héros est mort**, selon la difficulté :

| Difficulté | Inventaire à la mort | Objets récupérables sur place | Malus |
|---|---|---|---|
| Facile | une partie est gardée | oui (le reste) | normal |
| Moyen | tout tombe | oui | normal |
| Difficile | tout est perdu | non | plus fort, s'estompe plus lentement |

  Réglages dans `game/data/difficulte.json`.

## Les parades (décidé le 2026-12-06, gardées sans la créature le 2026-12-14)

- Face à un animal dangereux, le joueur a trois réponses : **frapper le premier**, **esquiver par une roulade**,
  **se mettre hors d'atteinte** sur un arbre-refuge. La **garde (se protéger)** reste dans `plus-tard.md`.

## Hors V1

Construction libre, monde procédural, multijoueur, combats élaborés, créatures cachées,
plusieurs biomes, saisons, durabilité des outils, quêtes à dialogues ramifiés, vue de côté (sauf les endroits de
la fiche vue_de_cote.md, après la démo).
