# Passation — 2026-12-23

Pour reprendre le projet sans rien connaître de son histoire récente. En cas de doute, le code fait foi.

## Où on en est
**Clairsève** : aventure et survie en pixel art, vue de dessus, Godot 4 (GDScript), PC puis Android.
Checklist : prototype 64/75, démo 34/65, V1 12/56.

- **Jouable** : la Lisière et la grotte la Gueule, jour et nuit, vie / faim / soif, récolte, 27 recettes, établi,
  cabane, feu, cuisine, soins, torche, armes, pièges, arc, moutons, cerfs, lapins, oiseaux, loups, ours, sauvegarde,
  menu, tactile.
- **Manque pour la démo** : l'histoire, la première épreuve, les énigmes, le tutoriel, la Lisière définitive, les
  sons des animaux.
- **Git** : branche `dev`. L'analyse du 2026-12-23 est le commit f2e849b ; la difficulté, le suivant.

## Par où commencer
1. `CLAUDE.md` : les règles, dont la plus importante : **rien ne se crée sans fiche validée**.
2. `docs/a_verifier.md` : ce que le porteur doit regarder ou décider.
3. `docs/beta_test/2026-12-23.md` : la dernière analyse.
4. `docs/fiches/enigmes_demo.md` : la proposition en attente.

## Commandes
| Pour | Commande |
|---|---|
| Jouer | ouvrir `game/project.godot` dans Godot, F5 |
| Tous les tests | `outils/tests/lancer_tests.sh` |
| Un test | `outils/tests/lancer_tests.sh test_arc` |
| Outils d'essai en jeu | T tenue : le temps accélère ; F9 : partie neuve, **efface la sauvegarde** |

## Comment le code est rangé
| Dossier | Rôle |
|---|---|
| `game/scripts/autoload/` | Ce qui vit pendant tout le jeu : `EtatJoueur`, `Temps`, `Reglages`, `Commandes`, `Parametres`, `Sons`, `Impact` |
| `game/scripts/monde/` | Les zones, les décors, la sauvegarde |
| `game/scripts/heros/`, `faune/`, `interface/` | Le héros, les bêtes, les fenêtres |
| `game/data/` | Les chiffres, les objets, les recettes et les cartes : on équilibre sans toucher au code |

**`EtatJoueur`** est lu par presque tout le jeu, et c'est voulu : il garde l'état du joueur et ne connaît ni la zone
ni le héros. La vue de côté (1.1) pourra donc le reprendre tel quel. Le travail de la 1.1 sera dans `heros.gd`
(plus de 1 500 lignes) et `zone.gd`, faits pour la vue de dessus.

## Pièges connus
- « ok » à un test veut parfois dire seulement « n'a pas planté » : 13 tests ne vérifient aucune valeur.
- Un réglage absent de `game/data/` vaut 0 sans prévenir.
- Une ligne oblique de 1 pixel (`draw_line`) peut ne pas s'afficher : dessiner des carrés.
- Une classe qui utilise un autoload ne peut pas être nommée dans un script lancé avec `-s` : passer par les groupes.
- Le graphe `graphify-out/` ne suit pas les fichiers `.gd` sans `/graphify . --update`.
- Une partie neuve commence 2 min avant le soir : réglage d'essai (`heure_depart_s`), à remettre avant la démo.

## Décisions en attente
- La fiche des énigmes (rangées dans le kanban, pour plus tard).
- Le point de départ du héros et l'histoire des ruines : tout le récit en dépend.
- La fiche `menu_principal.md`, toujours « à valider ».
- Rochers moyens et silex traversables ; rôle des herbes hautes contre les loups.
- Le nom « Clairsève » dans les registres de marques.
- L'audit de sécurité, arrêté après sa première phase : à reprendre. Décidé : les joueurs pourront s'échanger des sauvegardes.

## Suite conseillée
1. Jouer avec la nouvelle difficulté (moyen et difficile plus durs).
2. Essayer sur un vrai téléphone : l'établi et les boutons viennent d'être corrigés, vus en capture seulement.
3. Répondre aux questions de `enigmes_demo.md`, puis coder une seule énigme et la faire essayer.
4. Le tutoriel discret, avant de faire tester des proches.
