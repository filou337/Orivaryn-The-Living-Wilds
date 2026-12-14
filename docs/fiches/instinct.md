# Fiche : l'instinct (face aux animaux dangereux)

**Type** : système · **Statut** : validée (2026-12-14) · **Étape** : D
Lié à : docs/fiches/loup.md, docs/fiches/ours.md
Historique : la première version (2026-12-07) servait à sentir Mitis, retirée le 2026-12-14 ; elle est dans git.

## En une phrase
Une jauge invisible (0 à 100) qui monte quand un loup ou l'ours **menace** le héros : le joueur la **ressent**
par l'écran, le son et la vibration, sans jamais voir de chiffre ni de barre.

## Ce qui la fait monter
- **Seulement un animal qui menace** le héros (pas un animal tranquille) :

| Animal | Compte comme une menace | Ne compte pas |
|---|---|---|
| Loups (la meute) | le suivent, grondent, chargent, reculent après une morsure, l'attendent à distance (il est à l'abri) | dorment, hurlent, rôdent autour de la tanière, encerclent les moutons, fuient, sont partis |
| Ours | se dresse, grogne, le fixe, charge, le chasse de son coin, recharge, l'attend devant le feu, secoue l'arbre-refuge | vit (mange, pêche, se repose), dort, rentre, est parti |

- **La distance** à cet animal : l'instinct commence à monter à une **portée** qui dépend de la difficulté
  (facile **10 cases**, moyen **8**, difficile **6**) ; plus l'animal est proche, plus le niveau visé est haut.
  Avec plusieurs animaux, c'est le plus proche qui compte.
- **Juste avant une charge** : d'un coup au **maximum** (100), le temps de rouler ou de frapper :
  le loup qui gronde ou qui charge ; l'ours qui charge, qui va charger dans son coin, ou qui recharge.
- **À l'abri** (près d'un feu allumé, torche allumée en main, perché dans l'arbre-refuge, dans la cabane) :
  l'instinct monte quand même (on les sent là), mais **jamais au maximum** : il est plafonné (70, réglable),
  et il n'y a pas de saut à 100.
- **Le hurlement** des loups au crépuscule (héros à moins de 20 cases) : un **frisson**, l'instinct monte à 30
  puis redescend (déjà en jeu, gardé).
- Elle **redescend doucement** quand la menace s'éloigne ou cesse (pas de coupure brutale).
- Elle vit dans l'autoload `EtatJoueur` (`instinct`), comme les autres jauges ; la scène la calcule.

## Signaux (tous gardés)
| Niveau | Écran | Héros | Son | Vibration (téléphone) |
|---|---|---|---|---|
| dès qu'elle monte | voile sombre sur les bords, de plus en plus large ; **plus épais du côté de l'animal** | — | — | — |
| à partir de 50 | les **couleurs pâlissent** un peu | un **« ! »** 1 s au-dessus de lui (une fois) ; immobile, il **tourne la tête** vers l'animal | **battement de cœur**, de plus en plus fort et rapide | une petite vibration à chaque battement |
| au maximum | le voile **pulse** au rythme du cœur | — | cœur rapide | idem, plus rapide |

- Le « ! » ne revient qu'après que l'instinct est redescendu sous 25 (pas en boucle).
- Vibration : seulement si le réglage « Vibrations » est sur Oui (Paramètres).
- Tout est dans le code (« tourner la tête » remis le 2026-12-14, vers l'animal).

## Réglages
- `reglages.json`, section `instinct` : vitesse de montée (35 points/s), de descente (12 points/s), seuils
  (50, 25), plafond à l'abri (`abri_max` : 70), largeur du voile, pâleur, rythme du cœur.
- `difficulte.json` : la portée (`portee_instinct` : 10 / 8 / 6 cases).

## Essai (test automatique)
Un loup qui suit le héros fait monter l'instinct (voile du bon côté) ; un loup qui gronde : 100 ; l'ours qui mange
à 5 cases : rien ; l'ours dressé : il monte ; au feu avec les loups qui attendent : il monte sans dépasser 70 ;
tout s'éloigne : il redescend.

## Questions ouvertes
- Le son de l'ambiance qui baisse quand l'instinct monte (prévu, pas encore fait).
- D'autres animaux dangereux plus tard (sanglier ?) : à voir avec leurs fiches.

## Décisions (2026-12-14, avec le porteur)
Déclencheur : « quand ils menacent » ; portée selon la difficulté ; avant une charge : d'un coup au maximum ;
signaux : tous gardés ; à l'abri : il monte sans aller au maximum ; hurlement : gardé ; loups qui rôdent ou
chassent les moutons sans s'occuper du héros : ne comptent pas.
