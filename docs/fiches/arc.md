# Fiche : arc et flèches (armes et chasse, 2e partie)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + objets
**Statut** : validée (2026-12-07)
**Étape** : V1 (2026-12-07)
Liée à : chasse.md, frappe.md, impact.md, etabli.md, mitis.md, oiseau.md, lapin.md.

## En une phrase
L'arc tue de loin, sans bruit s'il est bon : on le bande en tenant Frapper, on tire en relâchant, et on va
ramasser ses flèches. Trois arcs, de plus en plus forts et silencieux, demandent d'avoir déjà chassé.

## Tirer (clavier et tactile)
- Arc en main : **tenir Frapper** bande l'arc (0,6 s pour être bandé à fond ; 0,4 s avec l'arc de chasseur).
- Pendant qu'il bande, le héros **ne marche plus** ; le joystick ou les flèches du clavier le **tournent**
  (gauche, droite, haut, bas).
- **Relâcher** tire droit devant. Relâché trop tôt : dégâts 1 et moitié de la portée.
- **Aide à la visée** : si une bête **visible** est presque dans l'axe (à moins de 25°) et à portée, la flèche
  part vers elle. La nuit, « visible » veut dire dans la lumière (torche, feu) ou à 3 cases.
- Il faut une **flèche dans le sac** : chaque tir en prend une. Sans flèche : « Plus de flèches », rien ne part.
- Le nombre de flèches s'affiche sur la case de la main.
- L'arc ne frappe pas au corps à corps.

## L'arc prend les deux mains
- Le prendre en main **range au sac** ce que tenait l'autre main.
- Mettre quelque chose dans l'autre main **range l'arc** au sac.
- La nuit, il faut donc choisir : la torche ou l'arc.

## Les trois arcs (à l'établi)
| Arc | Recette | Durée | Portée | Dégâts | Bande en | Bruit du tir |
|---|---|---|---|---|---|---|
| **Arc simple** | 1 branche + 2 cordes + 1 colle | 4 s | 8 cases | 3 | 0,6 s | comme une marche |
| **Arc renforcé** | arc simple + 1 bois de cerf + 2 cordes + 1 colle | 6 s | 9 cases | 4 | 0,6 s | comme rester immobile |
| **Arc de chasseur** | arc renforcé + 2 bois de cerf + 1 graisse + 1 peau de cerf | 8 s | 10 cases | 5 | 0,4 s | aucun |

- **Flèches** : 1 branche + 1 silex + 1 fibre → **5 flèches**, à l'établi, 3 s. Pile de 20 dans le sac.
- Bander ne fait pas de bruit : seul le tir s'entend (selon l'arc).
- **Coup par surprise ×2**, comme à la lance.
- Exemples (arc simple, bandé à fond) : un cerf calme meurt d'une flèche (3 × 2 = 6) ; un loup qui rôde en
  prend 2 ; l'ours 10 (moins par surprise).

## Sur quoi on tire
- **Loup, cerf, ours, mouton** : mêmes vies et même surprise que la lance (fiche chasse.md).
- **Lapin** : une flèche le tue, 1 viande crue va dans le sac (comme à la frappe aujourd'hui).
- **Oiseau de Mitis en piqué** : touché, il retourne à son perchoir (comme la frappe).
- **Mitis pendant son signal** : touchée, elle fuit longtemps (comme la frappe). Hors du signal, la flèche
  passe à côté.
- **Réaction d'une bête touchée mais vivante : comme un coup** : le cerf détale, l'ours charge vers le héros,
  la meute compte le coup (fuit au 2e) et sinon vient vers lui, le mouton s'éloigne.
- Le poids des coups (fiche impact.md) joue à l'arrivée de la flèche : son de chair, poils, flash ; **pas
  d'arrêt sur image ni de tremblement** (on est loin).

## La flèche en vol
- Elle file vite (environ 14 cases par seconde), en ligne droite.
- Elle s'arrête sur un **arbre**, un **rocher**, un mur : elle s'y **plante**.
- Au bout de sa portée, elle **tombe au sol** et s'y plante.
- Dans l'**eau** : perdue.
- Une flèche qui rate fait un petit bruit là où elle tombe (les bêtes proches regardent par là ; Mitis
  l'entend comme une marche, à cet endroit).

## Ramasser ses flèches
- Une flèche plantée (sol, arbre, rocher) se ramasse avec **Action**, comme une récolte instantanée.
- En touchant une bête : **1 fois sur 3 elle se casse** ; sinon elle tombe au sol à l'endroit touché.
- Les flèches plantées disparaissent au bout d'**1 jour**. Elles sont sauvegardées.

## Apparence (aperçu : art/export/objets/apercu_arc.png)
- **Arc tenu** (11 × 16) : debout devant le héros, corde claire, bois qui bombe vers l'avant ; **bandé** : la
  corde tirée en V jusqu'à la main, la flèche encochée.
- **Arc simple** : branche brune, poignée de corde. **Renforcé** : bouts et liens en bois de cerf / caramel.
  **De chasseur** : bois sombre, bouts en bois de cerf clair, poignée de cuir.
- **Icônes** 16 × 16 : les trois arcs debout ; les flèches en faisceau (pointes de silex, empennage clair).
- **Flèche en vol** (9 × 3) tournée dans sa direction ; **flèche plantée** (5 × 7), penchée.
- De dos (regard vers le haut), l'arc est caché derrière le héros ; de face, devant lui.

## Dans les réglages
- `objets.json` : arc, arc_renforce, arc_chasseur (portée, dégâts, temps pour bander, bruit), fleche.
- `recettes.json` : les trois arcs et les flèches.
- `reglages.json`, section « arc » : vitesse de la flèche, aide à la visée (25°), visible la nuit (3 cases),
  relâché trop tôt (dégâts 1, portée ½), casse 1 sur 3, durée au sol 1 jour.

## Dans le jeu
- Le héros : `_utiliser_arc` (bander, se tourner, « Plus de flèches »), `_tirer` (la flèche part du sac), `viser`
  (l'aide à la visée) dans heros.gd. Tant qu'il tient un arc, Frapper ne frappe plus : il bande.
- La flèche en vol : `scripts/heros/fleche.gd` (Fleche) ; plantée : `scripts/monde/fleche_plantee.gd`
  (FlechePlantee, ramassée avec Action, sans attente). Sauvegarde : clé « fleches » dans zone.gd.
- Les dégâts de l'arc passent par `EtatJoueur.degats_force` : la bête est frappée comme d'habitude
  (`recevoir_frappe`), mais avec les dégâts de la flèche.
- Deux mains : `EtatJoueur.placer_en_main` range l'autre main (« deux_mains » dans objets.json) ; une torche
  allumée au feu ne va pas dans la main libre à côté de l'arc.
- Poids du coup de loin : `Impact.frappe(cible, depuis, true)`. Mitis entend une flèche qui tombe :
  `Mitis.entendre_fleche`.
- Une meute touchée sans avoir vu le héros (elle rôde, hurle, chasse) vient vers lui (SUIT).
- Le nombre de flèches s'affiche en bas à droite de la case de la main (jauges.gd).
- Dessins : `art/outils/generer_arc.py`.
- Au passage, la surprise ×2 sur les moutons (fiche chasse.md) manquait : un mouton qui ne fuit pas est surpris.

## Décisions (2026-12-07)
- Tenir Frapper, relâcher pour tirer ; aide à la visée sans voir dans le noir.
- Trois arcs de plus en plus forts et silencieux, fabriqués l'un à partir de l'autre.
- Deux mains. On ramasse les flèches (1 sur 3 cassée sur une bête, perdue dans l'eau).
- Cibles : loup, cerf, ours, mouton, lapin, oiseau de Mitis en piqué, Mitis pendant son signal.
