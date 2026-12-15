# Fiche : le cycle de marche des animaux (quadrupèdes)

**Type** : animal (animation) · **Statut** : validée (2026-12-15) · **Étape** : D
Lié à : docs/beta_test/2026-12-14.md (point 1.2 et proposition 6), docs/fiches/loup.md, ours.md, mouton.md, cerf.md

## En une phrase
Les animaux à quatre pattes **marchent vraiment** : chaque patte se lève, avance et se pose, au lieu de glisser
sur des pattes raides. On commence par le **loup** ; l'ours, le mouton et le cerf suivront, chacun avec sa section
ici, validée à son tour.

## Règles communes (décidées le 2026-12-14 avec le loup)
- **6 images** par pas complet (au lieu de 4).
- **Pattes en diagonale** : l'avant gauche bouge avec l'arrière droite, puis l'avant droite avec l'arrière gauche.
- Les articulations plient : le **genou** des pattes avant (vers l'arrière), le **jarret** des pattes arrière
  (vers l'avant) ; la patte levée est plus courte (repliée), la patte au sol est tendue.
- Le **corps monte et descend d'1 pixel** : en haut quand les pattes d'appui sont droites sous lui.
- Les pattes du côté loin restent plus sombres (comme aujourd'hui).
- La durée d'un pas reste la même qu'aujourd'hui (les pieds ne doivent pas « patiner ») : seules les images sont
  plus nombreuses, donc chacune plus courte.

## Le loup
- **Marche** : refaite en 6 images, avec en plus :
  - **la tête qui balance** : elle descend d'1 pixel à chaque pas (le nez un peu bas) ;
  - **la queue qui balance** : elle oscille d'1 pixel.
- La nuit, **les yeux qui brillent suivent la tête** image par image (petit changement dans `loup.gd` : une
  position des yeux par image pour la marche).
- **Course** (trot, charge, fuite) : **gardée telle quelle**.
- Les autres animations (assis, hurle, gronde, dort, mort) ne changent pas.
- Outil : `art/outils/generer_loup.py` (aperçu avant d'écrire les planches).

## L'ours (validée le 2026-12-15)
- **Marche** : refaite en 6 images, **lourde et lente** : petits pas, les pattes se lèvent peu (1 à 2 pixels),
  avec en plus :
  - **la bosse qui roule** : la bosse des épaules monte d'1 pixel au pas d'une patte avant, puis redescend ;
  - **la tête basse qui balance** : elle descend d'1 pixel à chaque pas ;
  - **le ventre qui ballotte** : le bas du ventre descend d'1 pixel juste après chaque pose.
- Même durée de pas qu'aujourd'hui (0,18 s × 4 images → 0,12 s × 6 images).
- **Charge** et autres animations (dressé, grogne, patte, mange…) : **gardées telles quelles**.
- Yeux : rien ne change (ils ne brillent pas la nuit).
- Outil : `art/outils/generer_ours.py` (aperçu avant d'écrire les planches).

## Le cerf et la biche (validée le 2026-12-15)
- **Nouvelle animation « marche »** (il n'en avait pas : il glissait en jouant « repos », beta-test n°2, point 2.1),
  6 images, pour le cerf et la biche :
  - **pas hauts et fins** : pattes fines qui se lèvent de 3 pixels ;
  - **la tête qui balance** : elle descend d'1 pixel à chaque pas (les bois du cerf suivent) ;
  - **la queue qui remue** : la petite queue claire bat d'1 pixel.
- La harde joue « marche » quand elle avance au pas (`harde.gd`), au lieu de « repos ».
- Durée d'une image : 0,12 s (pas lent, la harde avance à 12 px/s).
- Les autres animations (repos, broute, alerte, pied, course, couché, mort) ne changent pas.

## Les moutons (validée le 2026-12-15)
- **Marche** refaite en 6 images pour la brebis, le bélier, l'agneau, tondus ou non :
  - **petits pas rapides** : pattes courtes qui se lèvent d'1 pixel ;
  - **la laine qui ballotte** : le bas de la toison descend d'1 pixel juste après chaque pose (pas pour les tondus :
    leur corps monte et descend seulement) ;
  - **la tête qui balance** : elle descend d'1 pixel à chaque pas ;
  - **l'agneau sautille** : tout son corps monte d'1 pixel de plus au milieu du pas.
- Même durée de pas qu'aujourd'hui (4 images → 6 images plus courtes).
- Trot et autres animations : gardés tels quels.

## Questions ouvertes
Aucune pour le loup ni pour l'ours, le cerf ni les moutons.
