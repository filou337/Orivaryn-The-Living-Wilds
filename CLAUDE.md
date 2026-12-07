# Orivaryn — Hushwild · règles pour Claude

Jeu d'aventure et de survie tranquille en pixel art 16×16, moteur **Godot 4** (GDScript).
Porteur : une seule personne, 2 à 10 h par semaine. A déjà codé et fait un jeu une fois, sans être développeur :
Claude écrit l'essentiel du code, le porteur relit, donne son avis et corrige.
Cadrage complet : `docs/etude/Orivaryn_etude_faisabilite_v0.4.pdf`, `docs/vision.md`, `docs/perimetre.md`.

## Façon de travailler

- Répondre et commenter **en français**.
- **Expliquer** chaque morceau de code ajouté, simplement : le porteur doit pouvoir le comprendre et le modifier.
- Code **simple** avant tout : pas d'abstraction prématurée, pas de plugin sans raison.
- Une tâche par session (voir `docs/kanban.md`). Toute idée hors périmètre va dans `docs/plus-tard.md`.
- Après une session utile, ajouter une ligne dans `docs/journal.md` et cocher `docs/checklist.txt` (date, commit, compteurs).
- **Rien n'est créé sans fiche validée.** Avant de dessiner ou de coder un personnage, une créature, un animal,
  un décor, un objet ou un système, rédiger sa fiche dans `docs/fiches/` (modèle : `_modele.md`) et la faire
  valider par le porteur. Poser beaucoup de questions : apparence, caractéristiques, comportement, interactions.
  Ne jamais inventer un comportement non validé ; en cas de doute, demander.

## Périmètre V1

- **Vue de dessus en 3/4** (style Eastward) : tri par Y (`y_sort_enabled`) pour passer devant/derrière les décors. La vue de côté est prévue pour la mise à jour 1.1 : ne pas l'implémenter,
  mais ne rien faire qui l'empêche.
- Survie : vie, faim, soif + **instinct** (jauge invisible qui monte près d'une créature cachée ;
  signaux visuels, sonores, vibration).
- Une seule espèce de créature cachée (machine à états : rôder, soupçonner, traquer, perdre la trace).
  Elle surprend si on s'approche trop ; parades : frapper avant elle, roulade, grimper à un arbre-refuge.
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
