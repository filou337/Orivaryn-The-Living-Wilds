# Fiche : les sons (lot 1)

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système · **Statut** : validée (2026-12-14) · **Étape** : D

## En une phrase
Un premier lot de sons qui donne vie au monde et à la peur : ambiances de forêt et de grotte, pas et feu, le cœur
de l'instinct, et Mitis (frôlement, souffle, cri, sommeil).

## D'où viennent les sons
- **Mélange** : packs libres **CC0** (Kenney, comme les impacts) pour les pas ; **sons fabriqués par un script**
  (`art/outils/` → `audio/`, comme les dessins) pour les ambiances, le cœur, le feu et Mitis.
- Tout son externe est noté dans `audio/CREDITS.md` au moment de l'ajout. Les sons fabriqués sont à nous (rien à
  créditer) ; le script qui les fabrique est gardé, pour les retoucher.

## Volume (Paramètres)
- **Volume des effets** (existe) : pas, feu, cœur, Mitis, impacts.
- **Volume de l'ambiance** (nouveau, mêmes paliers 100 / 75 / 50 / 25 / 0 %) : les ambiances ; plus tard la musique.

## Ambiances (en boucle, en fond)
| Ambiance | Quand | Ce qu'on entend |
|---|---|---|
| Forêt de jour | dehors, le jour | vent léger dans les feuilles, quelques chants d'oiseaux espacés |
| Forêt de nuit | dehors, la nuit | grillons, vent plus froid, presque pas d'oiseaux |
| Grotte | dans la Gueule | **silence lourd** : un grondement très bas, des gouttes espacées qui résonnent |
- Le jour et la nuit se fondent l'un dans l'autre au crépuscule et à l'aube (comme la lumière).
- Au passage surface ↔ grotte, l'ambiance change pendant le fondu au noir.
- Pendant la pause (Paramètres), les ambiances baissent de moitié.
- Dans le menu aussi, on entend la forêt (selon l'heure du décor).

## Pas du héros
- Un pas à chaque fois qu'un pied touche le sol (marche et course), selon le sol sous lui :
  **herbe** (dehors), **terre** (chemins, berges), **pierre** (grotte), **eau** (gué).
- Courir : plus fort. Pas de pas pendant la roulade, perché, dans la cabane.

## Feu de camp
- Un crépitement en boucle, **placé dans le monde** : on l'entend jusqu'à environ **6 cases**, plus fort en
  s'approchant. Braises (presque éteint) : plus faible. Éteint : rien.

## Cœur de l'instinct
- Un battement de cœur (deux coups : « poum-poum ») qui tombe **pile avec la vibration et la pulsation du voile**
  déjà en place (fiche instinct) : dès le seuil d'alerte (**50 %**), de plus en plus **rapide** (≈ 67 à 171 par
  minute, réglages de la section « instinct ») et **fort**.
- Pendant le signal de Mitis (juste avant le bond) : au plus fort.

## Mitis
| Son | Quand |
|---|---|
| **Frôlement** (très faible) | elle bouge à moins de **4 cases** du héros **dans un buisson ou des herbes hautes** |
| **Souffle** (feulement grave) | pendant son signal (0,5 s avant le bond) |
| **Cri** | au bond |
| **Fuite** (froissement rapide qui s'éloigne) | quand elle s'enfuit (touchée ou après son attaque) |
| **Sommeil** (respiration lente et grave) | elle dort dans sa couche : audible à environ **5 cases**, plus fort en s'approchant |

## Réglages
Les distances, seuils et volumes de cette fiche sont dans `game/data/reglages.json` (section « sons »), pour
équilibrer sans toucher au code.

## Questions ouvertes
Aucune.

## Décisions
- 2026-12-14 : lot 1 : ambiances, cœur de l'instinct, pas et feu, Mitis ; sources mélangées (packs CC0 + sons
  fabriqués par script) ; deux volumes (effets, ambiance) ; grotte en silence lourd ; Mitis : frôlement très faible
  dans la végétation à moins de 4 cases, souffle lent quand elle dort.
- 2026-12-14 : le son du cœur suit le battement existant (50 %, même rythme que la vibration) ; ambiance de la forêt
  dans le menu aussi.
