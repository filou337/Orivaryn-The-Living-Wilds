# Fiche : la cabane

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : construction + système
**Statut** : validée (2026-12-07)
**Étape** : V1 (2026-12-07). Après la démo : l'intérieur en vue de côté (vue_de_cote.md) et les meubles à fabriquer,
qui remplaceront la paillasse et le coffre donnés avec le toit (meubles_cabane.md). D'ici là, rien ne change.
Liée à : etabli.md, feu_de_camp.md, torche.md, mitis.md, instinct.md, mort_reapparition.md, hache.md,
pioche_pelle.md, jauges_survie.md.

## En une phrase
On bâtit sa cabane par étapes, là où on veut : un refuge sûr où dormir, ranger ses affaires et revenir après
la mort ; Mitis vient parfois gratter aux murs.

## Commencer : le plan
- **Plan de cabane** : 4 branches + 1 corde, à la main, 2 s.
- On le **pose comme l'établi**, avec un fantôme de **3 × 3 cases** : les 9 cases libres (herbe ou terre, pas de
  chemin, pas d'eau, pas près de l'enclos).
- **Une seule cabane par partie** : avec une cabane (même en chantier), le plan ne se pose pas (« Tu as déjà une
  cabane »).
- Le chantier : quatre piquets et une corde. Le plan s'étend **devant le héros** (sa porte du côté opposé).
- La **case devant la porte** doit être libre (sinon on ne pourrait pas entrer).

## Les étapes
| Étape | Matériaux | Ce qu'elle apporte |
|---|---|---|
| 1. **Sol** | 6 planches + 4 pierres | on peut poser un feu de camp dessus : il brûle 2 fois plus longtemps (abrité du vent) |
| 2. **Charpente** | 8 bois + 4 cordes | les poteaux et les traverses |
| 3. **Murs** | 12 planches + 2 colles | la cabane bloque le passage (héros, bêtes) ; une porte devant ; les loups ne passent pas |
| 4. **Toit** | 10 écorces + 6 fibres + 4 planches | **le refuge complet** : on peut entrer |
| 5. **Cheminée** (en option) | 10 pierres + 4 argiles | un feu à l'intérieur |

- **Apporter** : Action (appui court) sur le chantier : on y dépose ce qu'on a dans le sac pour l'étape en cours,
  en plusieurs fois si besoin. Un message dit ce qui manque.
- **Construire** : **tenir Action 6 s, la hache en main** ; ce qui n'a pas été déposé est pris dans le sac. S'il
  manque quelque chose, un message le dit.
- On agit avec la cabane **par l'avant** (devant la porte, au milieu du bord avant).
- La **cheminée** : une fois le toit posé, l'appui court fait entrer ; on la bâtit donc directement à la hache, avec
  les matériaux dans le sac.

## Entrer, sortir
- Toit posé : **Action devant la porte** : le héros entre et disparaît ; l'écran s'assombrit doucement.
- Dedans : **personne ne peut l'atteindre** (ni Mitis, ni les loups, ni l'ours) ; les bêtes ne l'entendent pas.
  Le temps continue, la faim et la soif aussi.
- Un **panneau papier à gros boutons** (tactile ; flèches + Action au clavier) :
  - **Dormir** (la nuit seulement) ;
  - **Coffre** ;
  - **Allumer le feu** / **Nourrir le feu** (avec la cheminée : 3 bois, puis 1 bois, comme un feu de camp) ;
  - **Allumer une torche** (cheminée allumée, une branche ou une torche éteinte) ;
  - **Sortir** : il ressort devant la porte.

## La vue de l'intérieur (petite vignette de côté)
- Au-dessus des boutons du panneau, une **petite vue de côté de l'intérieur** (112 × 56 px) : le mur de planches,
  la fenêtre (on y voit le ciel du moment : jour, crépuscule, nuit), la paillasse, le coffre, et le héros assis.
- Avec la cheminée : elle remplace le mur de droite ; le feu y brûle et éclaire la pièce la nuit.
- C'est une simple image (on ne s'y déplace pas) ; la vraie vue de côté reste pour la 1.1.
- Aperçu : art/export/decors/apercu_cabane_interieur.png.

## Dormir
- La nuit, dans la cabane : fondu au noir, **réveil à l'aube**.
- Faim et soif **baissent de 15** ; la vie **remonte de 30**, ou **complètement** si le feu de la cheminée brûle.
- La partie est **sauvegardée**.

## Le coffre
- **16 places** (deux fois le sac) ; on y range et on y reprend : le sac et le coffre côte à côte ; une place choisie, Action (ou la toucher deux fois) la fait passer de l’autre côté.
- Rien ne s'y abîme ; il **reste après la mort** (ce qui est dans le coffre n'est jamais perdu).

## Après la mort
- La cabane finie (toit posé) : on **réapparaît devant sa porte**, plutôt qu'au dernier feu de camp.

## Mitis autour de la cabane
- Elle ne peut pas entrer. Parfois, **la nuit**, pendant que le héros est dedans, elle vient tourner autour :
  on l'**entend gratter aux murs** (son et petit tremblement de l'écran), l'**instinct monte**.
- Si on sort à ce moment-là, elle est tout près.
- **La cheminée allumée** : elle ne s'approche pas (et de la **fumée** sort du toit : on retrouve sa cabane de loin).

## Démonter
- **Tenir Action 5 s avec la pioche en main** devant la cabane : elle est démontée. On récupère **la moitié des
  matériaux** des étapes construites, et **tout** ce qui était déposé pour l'étape en cours ; le contenu du coffre
  tombe dans un baluchon.
- Le plan seul (aucune étape construite) : tenir Action 1 s (sans outil) le reprend, avec ce qui était déposé.
- Ce qui ne rentre pas dans le sac est posé au sol, devant la porte.

## Les bêtes
- Le héros dedans : Mitis ne l'entend pas et ne bondit pas ; son oiseau ne le voit pas ; la meute reste à distance
  comme devant un feu, puis s'en va ; l'ours attend devant en grognant, puis rentre ; la fosse ne le concerne pas.
- On peut **mourir de faim ou de soif dedans** : on réapparaît devant la porte (le baluchon y est posé).

## Apparence (aperçu : art/export/decors/apercu_cabane.png)
- 52 × 78 px, vue de dessus en 3/4, 3 × 3 cases au sol.
- **Plan** : quatre piquets, la corde caramel. **Sol** : un plancher de planches, une pierre à chaque coin.
  **Charpente** : quatre poteaux, les traverses en haut. **Murs** : planches en long, une porte au milieu du mur de
  devant, sa poignée sable. **Toit** : écorce en rangs qui se chevauchent, le faîte clair, il déborde un peu.
  **Cheminée** : en pierres, à droite du toit ; la fumée (petites bouffées grises) quand le feu brûle.
- Icône du **plan de cabane** : une feuille de papier avec une maison dessinée à l'encre.

## Dans les réglages
- `objets.json` : plan_cabane (à poser). `recettes.json` : le plan.
- `reglages.json`, section « cabane » : les matériaux de chaque étape, durées (construire 6 s, démonter 5 s),
  dormir (faim, soif, vie), coffre (16 places), feu sur le sol (×2), Mitis qui gratte (chances, durée).

## Dans le jeu
- La cabane : `scripts/monde/cabane.gd` (Cabane). Plan et plancher dans la couche du sol de la zone (on marche
  dessus) ; poteaux, murs, toit sur le nœud, trié avec le héros. Collision dès les murs.
- Zone (`zone.gd`) : `cabane`, `peut_poser_cabane`, `poser_cabane`, `retirer_cabane`, `plancher_libre` (un feu sur
  le plancher), `feu_sur` ; les cases des murs sont bloquées pour les bêtes et pour Mitis ; sauvegarde : clé « cabane » ;
  réapparition : `point_de_reapparition` (la porte d'abord).
- Héros (`heros.gd`) : `case_de_cabane` (le plan devant lui), `entrer_cabane`, `sortir_cabane`, `dans_cabane()` ;
  Action sur la cabane : `duree_maintien()` choisit l'appui long (hache, pioche, plan).
- Le panneau : `scripts/interface/panneau_cabane.gd` (vignette, boutons, coffre, dormir).
- Mitis : `_visiter_cabane` et `_gratter_cabane` (mitis.gd). Les autres bêtes : `dans_cabane()` à côté de
  `est_perche()` (meute, ours, oiseau de Mitis, fosse).
- Le feu de camp sur le plancher : `FeuDeCamp._duree()` (× feu_sol_facteur).
- Dormir fait aussi brûler les feux de camp allumés du temps sauté.
- Dessins : `art/outils/generer_cabane.py` ; test : `outils/tests/test_cabane.gd`.

## Décisions (2026-12-07)
- Cinq étapes (sol, charpente, murs, toit, cheminée) ; plan, apports, Action avec la hache.
- Refuge sûr, dormir, réapparition, coffre ; chaque étape apporte un peu ; une seule cabane, où on veut.
- Panneau à gros boutons ; dormir et coffre comme proposé ; Mitis rôde autour ; cheminée : Mitis loin, torche,
  fumée, mieux dormir ; la cabane se démonte.
