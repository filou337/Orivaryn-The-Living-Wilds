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

## L'ours, le mouton, le cerf (plus tard)
Mêmes règles communes ; leurs particularités (lourdeur de l'ours, petites pattes sous la laine du mouton, pattes
fines du cerf) se décideront avec chacun.

## Questions ouvertes
Aucune pour le loup.
