# Fiche : les pièges

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + objets
**Statut** : validée (2026-12-07)
**Étape** : V1 (2026-12-07)
Liée à : chasse.md, arc.md, lapin.md, loup.md, ours.md, cerf.md, mouton.md, mitis.md, pioche_pelle.md, etabli.md.

## En une phrase
Des pièges de plus en plus évolués, posés comme l'établi : les simples prennent des lapins pendant la nuit,
les plus forts blessent et retiennent loups, cerfs et ours ; il faut aller les relever.

## Les quatre pièges
| Piège | Fabrication | Ce qu'il prend | Effet |
|---|---|---|---|
| **Collet** | 1 corde + 1 branche, à la main, 2 s | lapin | le lapin est pris (1 viande crue à ramasser) |
| **Assommoir** (pierre en équilibre) | 1 pierre + 2 branches + 1 corde, à la main, 3 s | lapin | pareil ; un mouton ou un cerf qui passe le déclenche mais s'en va, sans mal |
| **Fosse à pieux** | pelle en main, tenir Action 4 s sur une case libre, 4 bâtons taillés dans le sac | loup, cerf, ours | 6 de dégâts, retenue 5 s |
| **Mâchoires** | 2 bois de cerf + 2 cordes + 1 colle + 1 silex, à l'établi, 6 s | loup, cerf, ours, lapin (jamais Mitis ni les moutons) | retenue 10 s, 3 de dégâts par seconde ; l'ours les casse au bout de 3 s |

## Poser, reprendre
- Comme l'établi : depuis le sac, sur la case devant soi. Pas sur un chemin, pas dans l'enclos.
- La fosse se creuse sur place (pas d'objet dans le sac) ; son trou ne se rebouche pas tout seul.
- **Reprendre** : tenir Action 1 s : le piège revient au sac. La fosse : on récupère les bâtons s'ils sont
  intacts, et le trou est rebouché.
- On marche sur un collet, un assommoir ou des mâchoires sans rien sentir (ils ne bloquent pas le passage).

## Les lapins (collet, assommoir)
- Un collet ou un assommoir posé **à moins de 6 cases d'un coin à lapins** a **1 chance sur 2 chaque nuit**
  d'en prendre un. Le lapin est là au matin ; **Action** : 1 viande crue, et le piège est réarmé.
- **Loups et ours évitent** ces pièges (ils font un détour ; s'ils passent dessus, rien ne se passe).
- Mais la nuit, un loup ou l'ours **à moins de 4 cases mange la prise** : le piège reste, vide et armé. Il faut
  relever ses pièges le matin.

## Les grosses bêtes (fosse, mâchoires)
- Une bête qui **passe dessus** est prise : loups qui rôdent ou chargent, cerfs qui détalent, ours qui se
  promène ou charge.
- **Appât** : Action sur le piège avec une viande crue dans le sac : elle est posée dessus. **La nuit**, loups
  et ours **à moins de 10 cases** viennent la manger et marchent dessus.
- **Bête retenue** : elle se débat, ne peut ni fuir ni charger. On peut la frapper ou lui tirer dessus, **sans
  surprise ×2** (elle te voit). Un loup pris fait fuir sa meute. Libérée, elle fuit (loup, cerf) ou charge (l'ours).
- Une bête tuée par le piège laisse son corps, à dépecer (fiche chasse.md).

## Après une prise
- Collet, assommoir : on ramasse la prise, le piège est réarmé (gratuit).
- Mâchoires : réarmées avec Action ; **cassées au bout de 5 prises**, ou tout de suite par l'ours.
- Fosse : **les pieux cassent après une prise** : Action avec 4 bâtons taillés dans le sac pour les remettre.

## Signal
- Un **« clac »** quand un piège prend quelque chose, si le héros est à moins de 12 cases. La prise se voit dans
  le piège. Sinon, il faut aller voir.

## Le héros, Mitis, les moutons
- Seule la **fosse** est dangereuse : en **courant** dessus, il tombe dedans (2 de dégâts, il ressort en 1 s).
  En marchant, il la contourne (elle bloque comme un trou).
- **Mitis** sent les pièges et les évite toujours.
- Les **moutons** de ton troupeau n'ont rien à craindre : ils font tomber l'assommoir sans mal, la fosse et les
  mâchoires ne les prennent pas.

## Apparence (aperçu : art/export/objets/apercu_pieges.png)
- **Collet** : deux piquets et la boucle de corde au ras du sol ; **pris** : un lapin couché dedans.
- **Assommoir** : une pierre plate en équilibre sur des bâtons en « 4 » ; **déclenché** : la pierre à plat ;
  **pris** : le lapin dessous.
- **Fosse** : un trou sombre bordé de terre retournée, les pieux qui pointent ; **cassée** : les pieux brisés.
- **Mâchoires** : deux arcs dentés de bois de cerf liés de corde sur une planchette ; **fermées** ; l'**appât** :
  un morceau de viande rouge posé dessus.
- Icônes 16 × 16 : collet, assommoir, mâchoires.
- Une bête retenue garde son image, et tremble un peu.

## Dans les réglages
- `objets.json` : collet, assommoir, machoires. `recettes.json` : les trois.
- `reglages.json`, section « pieges » : chances par nuit, distances (coin à lapins 6, vol 4, appât 10, clac 12),
  dégâts, temps de retenue, usure des mâchoires, chute dans la fosse.

## Dans le jeu
- Le piège : `scripts/monde/piege.gd` (Piege), posé dans la couche du sol de la zone (`zone.poser_piege`) :
  on marche dessus, il passe sous tout le reste. Sauvegarde : clé « pieges » dans zone.gd.
- Poser : le bouton « Poser » du sac (« a_poser » et « piege » dans objets.json), comme l'établi. La fosse :
  `_commencer_fosse` dans heros.gd (la pelle en main, Action sur rien).
- Action sur un piège : `_commencer_maintien` ; lâché tôt : `interagir()` (ramasser, réarmer, appât, pieux) ;
  tenu 1 s : `maintien_fini()` (le reprendre).
- Une bête prise : `retenu` (loup, cerf, ours : elle ne bouge plus) et `etre_pris()` / `etre_libere()`. Le loup
  et le cerf quittent leur groupe le temps de la retenue (`Meute.loup_pris`, `Harde.cerf_pris`) ; les autres
  fuient. Le piège la blesse comme un coup (`EtatJoueur.degats_force`), sans surprise.
- L'appât : `Piege.appat_proche` ; la meute (quand elle rôde) et l'ours (la nuit) y vont.
- Les loups et l'ours n'ont pas de détour à faire autour des collets et assommoirs : ces pièges ne leur font
  simplement rien.
- Dessins : `art/outils/generer_pieges.py`.

## Décisions (2026-12-07)
- Quatre pièges ; loups et ours évitent les simples ; lapins pris au fil des nuits ; seule la fosse blesse le héros.
- Prises sur leur chemin et avec un appât ; on réarme avec Action ; bête retenue sans surprise.
- Mitis les sent ; moutons épargnés ; reprise comme l'établi ; un « clac » ; les prédateurs mangent les lapins pris.
