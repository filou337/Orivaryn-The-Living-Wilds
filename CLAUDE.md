# Clairsève · règles pour Claude

Jeu d'aventure et de survie tranquille en pixel art 16×16, moteur **Godot 4** (GDScript).
Porteur : une seule personne, 2 à 10 h par semaine. A déjà codé et fait un jeu une fois, sans être développeur :
Claude écrit l'essentiel du code, le porteur relit, donne son avis et corrige.
Cadrage complet : `docs/vision.md`, `docs/perimetre.md` (l'étude `docs/etude/Orivaryn_etude_faisabilite_v0.4.pdf`
date de l'ancien jeu, avec la créature : le 2026-12-14, le jeu a pris une autre tournure et un autre nom).

## Façon de travailler

- Répondre et commenter **en français**.
- **Expliquer** chaque morceau de code ajouté, simplement : le porteur doit pouvoir le comprendre et le modifier.
- Code **simple** avant tout : pas d'abstraction prématurée, pas de plugin sans raison.
- **Mode ponytail** à chaque session (skill `ponytail`, niveau full) : le plus petit changement qui résout tout le
  problème (réutiliser l'existant, rien « pour plus tard ») ; finir chaque réponse en une ou deux lignes sur ce qui a
  été laissé de côté ou pas vérifié, et les risques. Il ne passe jamais avant les règles de ce fichier (fiche validée,
  explications, tests).
- Une tâche par session (voir `docs/kanban.md`). Toute idée hors périmètre va dans `docs/plus-tard.md`.
- Après une session utile, ajouter une ligne dans `docs/journal.md` et cocher `docs/checklist.txt` (date, commit, compteurs).
- **Rien n'est créé sans fiche validée.** Avant de dessiner ou de coder un personnage, une créature, un animal,
  un décor, un objet ou un système, rédiger sa fiche dans `docs/fiches/` (modèle : `_modele.md`) et la faire
  valider par le porteur. Poser beaucoup de questions : apparence, caractéristiques, comportement, interactions.
  Ne jamais inventer un comportement non validé ; en cas de doute, demander.

## Périmètre V1

- **Vue de dessus en 3/4** (style Eastward) : tri par Y (`y_sort_enabled`) pour passer devant/derrière les décors. La vue de côté commence
  **après la démo**, à des endroits précis (fiche `docs/fiches/vue_de_cote.md`) : ne pas la coder avant, mais ne rien
  faire qui l'empêche.
- Survie : vie, faim, soif + **instinct** (gardé pour les animaux dangereux, loup et ours : fiche à faire).
- **Pas de créature cachée** (Mitis retirée le 2026-12-14). Le jeu repose sur la survie, l'exploration, une
  intrigue écrite avec soin, peut-être des énigmes, l'ombre et la lumière, la nature (sons des animaux, des
  végétaux, du temps qu'il fait) et des épreuves : tout cela reste à définir avec le porteur, fiche par fiche.
- Parades face à un animal dangereux : frapper le premier, roulade, grimper à un arbre-refuge.
- Mort : retour au dernier feu de camp, malus temporaire qui s'estompe ; objets laissés sur le lieu de la mort,
  selon la difficulté (facile / moyen / difficile, réglages dans `game/data/difficulte.json`).
- Cycle jour/nuit : les sprites du héros existent en `jour/` (cheveux encre) et `nuit/` (cheveux brun kraft).
- Biome V1 : forêt de lisière, ruines anciennes, grottes.

## Règles d'architecture

- **L'état du joueur est indépendant des scènes** : vie, faim, soif, inventaire et sauvegarde vivent dans
  l'autoload `EtatJoueur` (`game/scripts/autoload/etat_joueur.gd`). Les scènes le lisent et le modifient,
  elles ne le possèdent pas. C'est ce qui permettra d'ajouter la vue de côté sans réécriture.
- **Données hors du code** : objets, recettes, réglages des jauges dans `game/data/`. On équilibre sans toucher au code.
- **Tactile dès le début** : peu de boutons, grandes zones ; toute action doit fonctionner clavier ET tactile.
  Écrans allongés (20:9) : la vue s'élargit (`stretch/aspect = expand`).
- Pixel art : résolution de base 320×180, mise à l'échelle entière, filtrage « Nearest ».
- Renderer `gl_compatibility` (Android et navigateur).

## Conventions

- Fichiers et dossiers en `snake_case`, sans accents. Classes en `PascalCase`.
- Noms de variables et fonctions en français, sans accents (`faim`, `ajouter_objet`).
- Indentation par tabulations (standard Godot).
- Animations nommées `perso_action_direction` (`heros_marche_bas`).

## Arborescence

```
docs/           vision, périmètre, checklist.txt, art-bible, journal, kanban, plus-tard, étude
art/source/     fichiers .aseprite
art/export/     PNG exportés (planches)
art/palette/    palettes .gpl (orivaryn.gpl = palette maîtresse)
audio/          sons et musiques sources + CREDITS.md
game/           projet Godot (ouvrir game/project.godot)
  scenes/  scripts/  assets/  data/
outils/tests/   tests automatiques (scripts Godot) : outils/tests/lancer_tests.sh [test_x …]
                (protège la sauvegarde ; à lancer avant chaque commit, et ajouter un test par fonctionnalité)
```

## Licences

Toute ressource externe : uniquement CC0, CC-BY ou OFL, notée dans `audio/CREDITS.md` **au moment de l'ajout**.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- Orivaryn : graphify ne connaît pas GDScript (`.graphifyrc` lui fait lire les `.gd` comme du texte, `.graphifyignore`
  écarte images et sons). `graphify update .` ne met donc à jour que les outils Python ; pour les `.gd` et les fiches,
  c'est `/graphify . --update` (passe par le modèle, coûte des tokens) : seulement quand le porteur le demande.
  Le graphe peut donc être en retard sur le code : en cas de doute, le code fait foi.
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
