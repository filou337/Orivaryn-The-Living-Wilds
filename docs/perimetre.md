# Périmètre

Toute idée hors de ce périmètre va dans [plus-tard.md](plus-tard.md), sans exception.

## Étapes

| Étape | Contenu | Heures cumulées | Critère de passage |
|---|---|---|---|
| **Prototype** | Vue de dessus : déplacement, eau et baies, faim et soif, un feu. Formes simples. | 60–90 h | Boire, manger et survivre une nuit est agréable 5 min pour 3 personnes extérieures. |
| **Démo itch.io** | 1 zone extérieure + 1 grotte sombre + la créature cachée et l'instinct. Graphismes finaux, sauvegarde, 15–20 min. | ~220–300 h | Les joueurs remarquent et apprécient l'instinct ; la grotte crée de la tension. |
| **V1 PC** | 1 biome, 3 zones extérieures, 3 grottes/intérieurs, 10–15 recettes, une fin. 1–2 h de jeu. | ~480–720 h | Jeu complet sans bug bloquant ; 12 testeurs Android identifiés. |
| **Play Store** | Tactile, interface adaptée, test fermé (12 testeurs × 14 j), publication. | ~550–850 h | Test fermé réussi ; tactile validé sur 3 téléphones. |
| **Mise à jour 1.1** | Vue de côté : grottes, intérieurs, falaises, sous l'eau, nouveau contrôleur, second tileset. | +120–170 h | — |

## Dans la V1

- Vue de dessus **en 3/4** (comme Eastward), héros en 4 directions.
- Un biome : **forêt de lisière, ruines anciennes et grottes**.
- Cycle jour/nuit ; les cheveux du héros changent de couleur (encre le jour, brun kraft la nuit).
- Vie, faim, soif + instinct.
- Créature cachée qui craint la lumière (signature du jeu) : version simple dans la démo (rôder, attaque
  surprise, fuir la lumière), puis plus fine par étapes. Elle s'appelle **Mitis** (fiche mitis.md).
  Sanglier ; grizzly après la V1 (animaux dangereux à part, pas la créature).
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

## La créature cachée (décidé le 2026-12-06)

- Si le joueur s'approche trop, la créature **surprend** : l'instinct de peur monte au maximum juste avant.
- Le joueur a trois réponses :
  1. **Frapper le premier**, avant que la créature n'attaque (combat simple : une seule attaque).
  2. **Esquiver** l'attaque surprise par une **roulade**.
  3. **Se mettre hors d'atteinte** : grimper à un arbre, seulement à certains endroits et contre certaines créatures.
- *Proposition, à valider* : dans la V1, frappe, roulade et arbres-refuges marqués. La **garde (se protéger)**
  va dans `plus-tard.md`, sauf si la frappe et la roulade ne suffisent pas en test.

## Hors V1

Construction libre, monde procédural, multijoueur, combats élaborés, plusieurs espèces de créatures,
plusieurs biomes, saisons, durabilité des outils, quêtes à dialogues ramifiés, vue de côté.
