# Clairsève

Une aventure de survie et d'exploration en pixel art. Un petit voyageur traverse une région sauvage, de la
lisière aux grottes les plus sombres. Il doit boire, manger, rester en vie et affronter les épreuves de la
nature, pendant qu'une histoire se dévoile. La lumière et l'ombre, les bruits des bêtes, des feuilles et du temps
qu'il fait le guident autant que ses yeux.

- **Survie douce** : vie, faim et soif qui baissent lentement. On a le temps d'explorer.
- **Nature vivante** : une faune qui vit sa vie ; loups et ours à éviter, à fuir ou à affronter.
- **Récolter et fabriquer** : gourde, torche, outils, feu de camp.
- **Bientôt** : une mise à jour en vue de côté pour les grottes, les intérieurs, les falaises et le monde sous l'eau.

Facile, moyen ou difficile : on choisit ce qu'on risque de perdre à la mort.

PC d'abord, puis Android (Play Store).

## Statut

Mise en place. Prochaine étape : le prototype (déplacement, faim, soif, feu de camp). Voir [docs/kanban.md](docs/kanban.md).

## Ouvrir le projet

1. Installer [Godot 4.7](https://godotengine.org/download) (version standard, pas .NET).
2. Dans Godot : **Importer** → choisir `game/project.godot`.

## Jouer au prototype

- Depuis le terminal : `godot --path game`
- Ou dans l'éditeur Godot : ouvrir `game/project.godot`, puis F5.

| Action | Clavier | Mobile |
|---|---|---|
| Se déplacer | ZQSD ou flèches | joystick (pouce gauche, n'importe où sur la moitié gauche) |
| Courir | Maj (maintenir) | bouton en bas à droite (maintenir) |
| Accélérer le temps (test) | T (maintenir) | — |

Réglages (vitesses, durée du jour, distances d'alerte des animaux) : `game/data/reglages.json`.
Carte de test : `game/data/zone_test.txt`.

## Organisation

| Dossier | Contenu |
|---|---|
| `docs/` | Vision, périmètre, bible artistique, journal, kanban, étude de faisabilité |
| `art/` | Sources `.aseprite`, exports PNG, palettes |
| `audio/` | Sons, musiques, `CREDITS.md` |
| `game/` | Projet Godot |
