# Fiche : le loup

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : animal dangereux · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/cerf.md (même base), mitis.md, torche.md, arbre_refuge.md, indices_mitis.md.

## En une phrase
Une petite meute qui dort le jour, hurle au crépuscule et rôde la nuit ; elle suit le héros, gronde (sauf en
difficile), puis charge et mord ; le feu, la torche, l'arbre-refuge et deux bons coups la repoussent.
Moins dangereuse que Mitis, qui reste la menace du jeu.

## Apparence (aperçu : `art/export/personnages/loup/apercu_loup.png`)
- ≈ 24 × 16 px de profil (case de 32 × 20), retourné pour aller à gauche. Version détaillée (2026-12-07, demandée
  par le porteur) : tête dessinée pixel par pixel (oreilles pointues, museau long, truffe, joue claire), pelage en
  4 gris (dos sombre en « selle », flancs gris, poitrail et ventre clairs frangés), cuisses épaisses et pieds clairs,
  pattes du côté loin plus sombres, queue touffue au bout foncé ; au grognement, babines retroussées et crocs.
  Œil **abricot** : la nuit, ses **yeux brillent** (2 pixels visibles même dans le noir ; pas quand il dort).
- Animations : marche (6, fiche cycle_marche.md), course (4 : trot, charge, fuite), assis (1), hurle (2), gronde (2, poils hérissés),
  dort (1). Outil : `art/outils/generer_loup.py`.

## Où et quand
- Nouvelle lettre **« W »** = la tanière ; la meute compte **2 ou 3 loups**. Une tanière dans la zone de test.
- **Jour** : ils dorment à la tanière (invisibles). **Crépuscule** : assis devant la tanière, ils **hurlent**.
  **Nuit** : la meute **rôde** en groupe sur un grand cercle (≈ 10 cases) autour de la tanière. **Aube** : retour.

## Le hurlement (avant que les sons existent)
- Si le héros est à moins de **20 cases** : de **petits arcs papier** montent au bord de l'écran, du côté de la
  meute, pendant 2 s ; l'**instinct frémit** (monte un peu, puis redescend). Plus tard : un vrai hurlement.

## Face au héros (la nuit, ou s'il réveille la tanière en passant à moins de 3 cases le jour)
| Distance | Ce qui se passe |
|---|---|
| ≤ 8 cases | La meute le **repère** et le **suit** à 6 cases (yeux qui brillent) |
| ≤ 4 cases, **facile et moyen** | Un loup **gronde** 1,5 s (pose basse, poils hérissés) : on peut reculer, frapper, montrer une torche |
| ≤ 4 cases après le grognement, ou **difficile** (sans grognement) | Il **charge** (120 px/s, plus vite que la course) |
- **Un seul loup charge à la fois**, les autres restent en cercle.
- **Morsure** : **15 de vie** (facile 10, difficile 20), le héros est un peu projeté, vibration. Puis le loup
  **recule de 3 cases** et peut recharger **4 s** plus tard. Après **2 morsures**, la meute repart.
- **Facile** : les loups ne mordent plus quand il reste **20 de vie** ou moins (ils repartent) : on ne meurt pas
  des loups en facile.
- **La roulade** esquive la charge (comme pour Mitis).

### Le héros reste immobile (validé le 2026-12-15 ; beta-test n°2, point 2.3)
Aujourd'hui la meute le suit sans fin s'il ne bouge plus. Désormais :
- Après **30 s** de suivi sans que le héros s'approche, **le loup le plus proche s'avance** jusqu'à 4 cases et
  **gronde** (1,5 s, comme d'habitude) : c'est une intimidation.
- Si le héros **tient bon** pendant ce grognement (il ne **court** pas, ne fait pas de roulade) : le loup recule et
  **la meute repart**, comme devant un feu : elle rentre à sa tanière jusqu'au soir suivant (si elle se remettait à
  rôder, elle le repérerait aussitôt et recommencerait toutes les 30 s).
- S'il **fuit en courant** : le loup **charge** (comme aujourd'hui).
- Il peut aussi frapper ou montrer une torche, comme d'habitude. En **difficile** (pas de grognement), l'intimidation
  est quand même un grognement : c'est le seul moment où le loup prévient.
- Réglages : `reglages.json`, section « loup » : `immobile_s` 30.

## Se défendre
- **Frapper** : **2 coups** (ou **1** avec le bâton taillé ou un outil en main) → le loup **glapit** et **toute la
  meute s'enfuit** jusqu'à la nuit suivante. On ne le tue pas.
- **Feu allumé ou torche** : ils restent à **3 cases** (hors du halo), tournent, puis repartent après **20 s**.
- **Perché** sur l'arbre-refuge : ils s'assoient au pied, puis repartent après **20 s**.

## Indice de Mitis
- Si Mitis est à moins de **10 cases**, ils **se taisent** (un hurlement qui s'arrête net) et **partent** la queue
  basse, vers la tanière. Ils ne la combattent pas.

## Réglages
- `game/data/reglages.json`, section « loup » : repere_cases 8, suivi_cases 6, gronde_cases 4, gronde_s 1.5,
  vitesse_marche 40, vitesse_rode 30, vitesse_charge 120, recul_cases 3, recharge_s 4, morsures_max 2,
  coups_fuite 2, distance_feu_cases 3, attente_abri_s 20, mitis_cases 10, hurlement_cases 20, cercle_cases 10.
- `game/data/difficulte.json` : degats_loup (10 / 15 / 20), loup_previent (oui / oui / non), loup_vie_min
  (20 / 0 / 0).
- La meute n'est pas sauvegardée (recréée à la tanière).

## Dans le jeu (2026-12-07)
- `game/scripts/faune/meute.gd` (classe `Meute` : la tanière, décide pour le groupe) et `loup.gd` (classe `Loup` :
  un animal, son dessin, ses yeux la nuit, ses pas) ; lettre « W » dans `zone.gd` et `zone_test.txt` (une tanière
  au nord, dans la clairière à l'est du départ, à ≈ 13 cases).
- Un coup qui touche deux loups à la fois ne compte qu'une fois.
- En attendant près du feu ou de la torche, chaque loup garde son côté et tourne lentement autour du héros.
- Le loup ne bloque pas le passage (pas de collision) : il ne doit pas coincer le héros.

## Questions ouvertes
Aucune.
