# Fiche : passage surface ↔ grotte

**Type** : système · **Statut** : validée (2026-12-13) · **Étape** : D

## En une phrase
Le héros entre dans la Gueule en marchant dans son ouverture sombre : un fondu au noir, et il est sous terre,
avec tout ce qu'il porte ; il ressort de la même façon, en marchant vers la lumière de l'entrée.

## Apparence
- **Entrée, côté surface** : un amas rocheux de **3 cases de large sur 2 de haut**, en vue 3/4 (on voit le dessus
  moussu et la face avant), avec une **ouverture sombre** au milieu, en bas (1 case). Couleurs des rochers
  (pierre sombre, pierre claire, gris, taupe), mousse (vert mousse, vert profond), ouverture encre et bleu nuit.
- **Entrée, côté grotte** : la même ouverture vue de l'intérieur, avec la **lumière du jour** qui entre
  (un éventail clair sur le sol, qui devient bleu sombre la nuit). Dessinée avec le décor de la Gueule (fiche gueule.md).

## Où on le trouve
- Sur la carte de surface : au **nord-est**, dans les pins, de l'autre côté de la rivière (on traverse le gué),
  **à la place de la cachette actuelle de Mitis** (lettre `M`). Nouvelle lettre de carte : `E` (la case de l'ouverture).
- Dans la Gueule : l'ouverture, en bas de la carte de la grotte.

## Fonctionnement
- **Entrer / sortir** : il suffit de **marcher dans l'ouverture**. Aucun bouton (même chose au clavier et au tactile).
- **Fondu au noir** : l'écran s'assombrit en 0,5 s, la zone change, puis il se rallume en 0,5 s. Le jeu est figé
  pendant le fondu (Mitis ne peut pas bondir à ce moment-là).
- Le héros arrive **juste devant l'ouverture**, tourné vers l'intérieur de la zone (il entre vers le haut de la
  grotte ; il ressort vers le bas de la surface). Il faut s'éloigner d'une case puis revenir pour repasser.
- **Ce qui le suit** : tout l'état du joueur (vie, faim, soif, maladie, malus, sac, mains, torche allumée et
  son usure). Les bêtes de la surface (loups, ours, cerfs, moutons, lapins) **ne le suivent pas**.
- **Le temps continue** dans les deux zones : heures, faim, soif, usure des torches. Dans la grotte il fait
  toujours sombre, de jour comme de nuit ; en ressortant, on découvre l'heure qu'il est dehors.
- **Chaque zone garde son état** quand on la quitte : feux (allumés, combustible), objets récoltés et leur
  repousse, arbres coupés, rochers cassés, ce qu'on a posé, pièges, corps, flèches, baluchon. On le retrouve
  en revenant, comme on l'a laissé (un feu laissé allumé continue de brûler pendant qu'on n'est pas là).

## Sauvegarde, mort, reprise
- La sauvegarde garde **chaque zone à part**, et **la zone où est le héros**.
- **Feu dans la grotte** : permis, comme dehors (il éclaire, sauvegarde, devient le point de réapparition).
- **Mort** : réapparition au **dernier feu**, **dans sa zone** (on peut mourir dehors et réapparaître dans la
  grotte, ou l'inverse). Le baluchon reste dans la zone de la mort. Sans aucun feu : au point de départ, dehors.
  Une cabane finie compte comme avant (on réapparaît devant sa porte), si elle est dans la zone du dernier feu.
  Un dernier feu démonté est oublié : on réapparaît alors au point de départ, dehors.
- **Reprise** (sauvegarde d'interruption) : on reprend dans la bonne zone, à la bonne place.
- Une ancienne sauvegarde (une seule zone) se relit comme « la surface ».

## Mitis et les deux zones
> En attendant l'étape 4 de gueule.md (Mitis dans la Gueule), elle garde une cachette de surface provisoire,
> au sud-est de l'entrée (`M`, à 4 cases de l'arrivée : hors de portée d'écoute quand on sort en marchant ;
> loin des loups et du foyer du sud-est).

- **Une seule Mitis** pour la Lisière et la Gueule.
- **Le jour** : elle est dans la Gueule (fiche gueule.md). Il n'y a plus de Mitis à la surface le jour.
- **Au crépuscule**, elle sort ; **à l'aube**, elle rentre. Si le héros est dans la grotte à ce moment-là, elle
  **traverse vraiment** la grotte, du fond à l'ouverture (ou l'inverse) : on peut la croiser. Sinon, elle change de
  zone sans qu'on la voie.
- **La nuit** : elle rôde à la surface comme aujourd'hui, à partir de l'entrée de la Gueule, qui remplace sa
  cachette (`M`) : il n'y a plus de cachette de surface.
- **La nuit, si elle poursuit le héros** et qu'il entre dans la Gueule : elle le **suit** si elle est à moins de
  **6 cases** de l'entrée quand il passe ; elle arrive **2 à 3 s** après lui. Sinon elle reste dehors.

## Interactions avec le joueur
- Marcher dans l'ouverture : changer de zone.

## Animations et sons
- Pas d'animation du héros (il marche dans le noir de l'ouverture pendant le fondu).
- Son : plus tard, avec les ambiances (forêt / grotte), dans la fiche des sons.

## Questions ouvertes
Aucune.

## Décisions
- 2026-12-13 : entrer en marchant dedans ; fondu au noir ; le temps continue ; entrée au nord-est, chez Mitis ;
  feu permis dans la grotte ; Mitis passe vraiment au crépuscule et à l'aube ; pas d'aide à l'orientation
  (la carte et la boussole viendront en V1).
- 2026-12-13 : Mitis suit le héros dans la grotte si elle est proche ; sa cachette `M` devient l'entrée de la Gueule.
- 2026-12-13 (après l'étape 1, validé par le porteur) : cachette provisoire de Mitis à 4 cases de l'arrivée (jusqu'à
  l'étape 4) ; une cabane finie compte pour la réapparition si elle est dans la zone du dernier feu ; un dernier feu
  démonté est oublié ; en revenant dans une zone, les bêtes sont à leur place de départ (la grotte sert de fuite) ;
  sous terre, le héros a toujours ses cheveux de nuit ; l'entrée dessinée est gardée telle quelle.
