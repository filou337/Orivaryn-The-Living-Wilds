# Fiche : les moutons ensauvagés (et l'ancien enclos)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : animal + décor + objet (laine) · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : cerf.md, loup.md, ours.md, buisson_baies.md, fabrication.md, indices_mitis.md.

## En une phrase
Un petit troupeau resté d'un ancien élevage vit autour d'un enclos de pierre en ruine : méfiant au début, on
l'apprivoise avec des baies, puis on tond la laine au couteau (2 laines = 1 corde) ; il bêle quand un prédateur
approche, et la nuit les loups peuvent en tuer un si l'enclos n'est pas protégé.

## Apparence (aperçu : `art/export/personnages/mouton/apercu_mouton.png`, gros plan `gros_plan_mouton.png`)
- ≈ 18 × 13 px de profil (case de 24 × 18), plus petits que le cerf, retournés pour aller à gauche.
- **Brebis** : toison crème en boucles (dessus clair, dessous ombré, quelques mèches grises sales), tête et pattes
  taupe, oreilles tombantes. **Bélier** : pareil, avec une corne enroulée sable. **Agneau** : plus petit, tout blanc,
  tête claire. **Tondus** : corps fin, gris clair (brebis et bélier ; l'agneau n'a pas assez de laine).
- Animations : repos (1), broute (2), marche (4), trotte (4), bêle (2, bouche ouverte), couché (1).
- **Bêlement** (avant les sons) : 2 petits traits papier au-dessus de la tête, 1 s.
- **Laine** : nouvel objet (icône pelote crème), pile de 10 comme les fibres.
- Outil : `art/outils/generer_mouton.py`.

## L'ancien enclos
- Nouvelle lettre **« m »** = un morceau de **muret** en pierres sèches (3 variantes, dont une écroulée), vu de 3/4,
  moussu ; il **bloque** le passage (héros et animaux). Les murets forment un enclos de 6 × 4 cases avec une
  **brèche** de 2 cases au sud. Lettre **« Y »** = le troupeau, dans l'enclos.
- Zone de test : au sud-est du départ, juste sous le chemin (≈ 7 cases du départ) ; deux grands chênes qui
  cachaient l'enclos ont été retirés de la carte.

## Le troupeau
- Au début : **1 bélier, 2 brebis, 1 agneau**. Au plus **5**.
- **Jour** : il broute en groupe à moins de **6 cases** de l'enclos (chacun près du centre du groupe, qui se déplace
  lentement). **Nuit** : il rentre dans l'enclos et se couche.
- **Méfiant (sauvage)** : si le héros marche vers eux à moins de **3 cases** (ou court à moins de 5), ils
  **trottinent** à 2 cases plus loin (ce n'est pas une vraie fuite).
- **Apprivoiser** : avec des **baies dans le sac**, rester **immobile 2 s** à moins de 5 cases : le mouton le plus
  proche s'approche prudemment. À côté de lui, **Action** (icône main) = il mange **1 baie** et bêle. Au bout de
  **3 baies** (sur un ou plusieurs moutons), le troupeau est **apprivoisé** (« Le troupeau vous fait confiance »).
- **Apprivoisé** : ils ne fuient plus ; après une baie, le troupeau te **suit** 30 s (à 2 cases), puis retourne
  brouter. La nuit, ils rentrent quand même à l'enclos.
- **Frapper** un mouton : il trottine plus loin, et la confiance baisse d'un cran (redevient sauvage sous 3).
- Ils ne bloquent pas le passage.

## Tondre
- Troupeau apprivoisé, **couteau en main**, Action à côté d'un mouton en laine (pas l'agneau) = **1 laine** ; il
  devient tondu ; la laine **repousse en 3 jours**.
- **Recette** à la main : **2 laines = 1 corde** (une 2e façon d'en faire, à côté de 3 fibres).
- (L'icône main propose « tondre » si on tient le couteau et qu'il a de la laine, sinon « nourrir » si on a des baies.)

## Indice : ils bêlent
- Un **loup visible**, l'**ours** qui s'énerve (dressé, grogne, charge) ou **Mitis** (pas absente) à moins de
  **8 cases** du troupeau : ils **bêlent** et se **serrent** les uns contre les autres (même la nuit, debout dans
  l'enclos).

## Les loups
- La meute **sent le troupeau à 12 cases** la nuit. Si aucun **feu allumé** n'est à moins de **4 cases** de
  l'enclos, elle vient : les moutons bêlent **10 s** (le temps d'arriver), les loups tournent autour.
- Le héros peut les chasser comme d'habitude (2 coups, torche → ils partent ; ou ils se tournent vers lui).
- Sinon, au bout des 10 s, **un mouton est tué** (un agneau s'il y en a, sinon un autre) :
  il disparaît et laisse **2 laines** à terre (un petit tas qu'on ramasse). Puis la meute repart. **Au plus 1 mouton
  par nuit.**
- **Naissance** : tous les **5 jours**, si le troupeau a au moins 2 moutons (et moins de 5), un **agneau** naît le
  matin dans l'enclos ; un agneau devient brebis au bout de 5 jours.

## Sauvegarde
- Le troupeau est sauvegardé : chaque mouton (modèle, âge, laine repoussée quand), la confiance, la dernière
  naissance, la dernière nuit d'attaque.

## Réglages
- `game/data/reglages.json`, section « mouton » : mefiance_cases 3, mefiance_course_cases 5, trot_cases 2,
  vitesse_marche 14, vitesse_trot 45, broute_cases 6, approche_cases 5, approche_attente_s 2, baies_confiance 3,
  suivre_s 30, laine_jours 3, alerte_cases 8, loup_odeur_cases 12, feu_protege_cases 4, attaque_s 10,
  laine_perdue 2, naissance_jours 5, croissance_jours 5, troupeau_max 5.
- `objets.json` : « laine » ; `recettes.json` : « corde_laine » (2 laines → 1 corde, à la main).

## Plus tard (noté dans plus-tard.md)
- Chasse (viande, peau) avec la lance ou le couteau ; fermer la brèche de l'enclos (planches) ; couverture et
  vêtements en laine ; vrai son de bêlement.

## Dans le jeu (2026-12-07)
- `game/scripts/faune/troupeau.gd` (classe `Troupeau` : décide pour le groupe, sauvegarde) et `mouton.gd` (classe
  `Mouton` : un animal, son image selon modèle et tonte, son bêlement, l'Action du héros) ; muret :
  `game/scripts/monde/muret.gd` (classe `Muret`) ; lettres « m » et « Y » dans `zone.gd` et `zone_test.txt` ;
  la meute : état CHASSE dans `meute.gd` ; sauvegarde : clé « troupeau » de la zone.
- Le muret : chaque morceau dessiné selon ses voisins (côtés en bande continue, coins, bouts de brèche en escalier),
  voir `muret.md` (2026-12-14).
- Le mouton curieux s'approche à 21 px/s (1,5 × la marche), pour arriver en ≈ 3 s.
- La laine laissée par un mouton tué est un petit tas (comme un baluchon) qu'on ramasse ; il n'est pas sauvegardé.

## Questions ouvertes
Aucune.
