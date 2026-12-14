# Fiche : la torche et les mains

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : objet + système + petit dessin · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/mitis.md (« une torche tenue la fait reculer »), mitis_chiffres.md (3 cases), feu_de_camp.md,
recolte_progressive.md (la branche)

## En une phrase
Une branche allumée à un feu de camp devient une torche, qu'on tient dans une main : elle éclaire la nuit
et tient Mitis à distance pendant 3 minutes, puis s'éteint.

## Les mains (système)
- **Deux places** à l'écran, sous les jauges : **main gauche** et **main droite** (cadre encre, fond papier, l'icône
  de l'objet tenu). Objets « plaçables » : la torche maintenant ; plus tard bâton, hache, pioche, gourde…
- **Placer** : dans le sac, choisir l'objet → boutons **« Main gauche »** / **« Main droite »** (comme « Manger »).
  Si la main est déjà prise, les deux objets s'échangent.
- **Ranger** : toucher la place d'une main (ou **G** / **H** au clavier) : l'objet retourne dans le sac. Sac plein :
  message « Sac plein », il reste en main.
- Mains vides : on frappe avec le bâton de base, comme aujourd'hui.
- Mort : ce qu'on tient compte comme le contenu du sac (laissé sur place ou non, selon la difficulté).
- Sauvegardé avec le reste (dans `EtatJoueur`).

## Obtenir une torche
- Près d'un **feu allumé**, **appui long sur Action (0,5 s, avec le cercle de la récolte)** :
  1. si l'on tient une **torche éteinte**, elle se rallume ;
  2. sinon, s'il y a **1 branche** dans le sac, elle devient une **torche allumée**, placée dans une main libre
     (gauche d'abord) ; si les deux mains sont prises, elle va dans le sac, éteinte.
- **Appui court** : nourrir le feu, comme avant.
- Plus tard (autre fiche) : fabriquer une torche à la main sans feu (branche + écorce + …, barre de chargement).

## La torche
- **Brûle 3 min** (tenue allumée). **Halo de 2,5 cases** (le feu : 4), chaud, visible la nuit.
  Les **30 dernières secondes**, le halo rétrécit et vacille : elle va s'éteindre. Usée jusqu'au bout, elle disparaît.
- **Rangée dans le sac, elle s'éteint** et garde ce qui lui reste ; on la **rallume à un feu**. Une torche éteinte
  tenue en main n'éclaire pas.
- **Plusieurs torches** : chacune garde sa durée ; une place du sac chacune (pas d'empilement), avec une petite barre
  de durée sous l'icône.
- Torche en main, le héros peut **tout faire** : marcher, courir, rouler, récolter, grimper (elle reste allumée dans
  l'arbre), traverser l'eau (pour l'instant elle ne s'éteint pas). **Frapper** avec la torche = comme le bâton.

## Mitis et son oiseau
- Torche **allumée** en main : Mitis reste à **3 cases** au moins (`distance_torche_cases`), **tourne autour** du héros
  sans signal ni bond, et attend. Sa poursuite reste limitée (30 / 45 / 60 s) : si la torche tient plus longtemps,
  elle renonce.
- Torche **éteinte** (usée ou rangée) pendant la poursuite : elle peut faire son signal et bondir **aussitôt**.
- **Son oiseau** ne pique pas sur un héros qui tient une torche allumée.

## Dessin (aperçu : `art/export/objets/torche/apercu_torche.png`)
- Le héros ne change pas : une **petite torche 7 × 14** est posée dans sa main (coude plié, 2 px au-dessus de la main
  au repos) : manche bois, tête enroulée (écorce, kraft, caramel), **flamme de 3 images** (caramel, abricot, sable,
  papier au cœur). De profil, la main du fond passe **derrière** le corps.
- Éteinte : tête noircie, un fil de fumée.
- **2 icônes de sac** 16 × 16 : torche allumée, torche éteinte.
- Outil : `art/outils/generer_torche.py` (`--apercu` pour valider).

## Réglages (`reglages.json`, section `torche`)
`duree_s` 180 · `halo_cases` 2,5 · `fin_s` 30 · `allumer_s` 0,5. Mitis : `distance_torche_cases` 3 (section `mitis`).

## Dans le jeu (fait le 2026-12-07)
- `autoload/etat_joueur.gd` : `mains`, `placer_en_main`, `ranger_main`, `allumer_torche`, `peut_allumer_torche`,
  `main_torche_allumee`, `ajouter_place` (une place entière : la torche garde ce qui lui reste), `_bruler_torches`.
  Les mains sont sauvegardées ; à la mort, elles comptent comme le sac (`vider_sac_a_la_mort`).
- `interface/jauges.gd` : les deux places des mains (toucher ou G / H) ; `interface/inventaire.gd` : boutons
  « Gauche » / « Droite » (le mot « Main » devant : « Main gauche » ne tenait pas sur une ligne), barre de durée.
- `heros/heros.gd` : `_allumer` (appui court / long près du feu), `_animer_torches` (la torche dans la main,
  le halo `PointLight2D`), `torche_allumee()`.
- `creatures/mitis.gd` : `_tourner_autour_torche` ; ni signal ni bond sur un héros à la torche.
  `creatures/oiseau_mitis.gd` : ne pique pas.
- Touches : `main_gauche` (G), `main_droite` (H), modifiables dans Paramètres › Touches.

## Questions ouvertes
Aucune.
