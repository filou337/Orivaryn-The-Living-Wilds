# Fiche : armes et chasse (1re partie : la lance)

**Type** : système + objets
**Statut** : validée (2026-12-07)
**Étape** : V1 (2026-12-07)
Liée à : frappe.md, impact.md, etabli.md, loup.md, ours.md, cerf.md, mouton.md, herbes hautes (oiseau.md).
L'arc et les flèches viendront dans une 2e session (fiche à part).

## En une phrase
Chaque arme fait des dégâts ; les bêtes ont de la vie ; on peut tuer loups, cerfs, ours et moutons, puis les
dépecer au couteau pour leur peau et leur viande. La lance, fabriquée à l'établi, est la première vraie arme.

## Les armes (dégâts par coup)
| En main | Dégâts | Portée | Recharge |
|---|---|---|---|
| Rien (poing) | 1 | 1,5 case | 0,5 s |
| Bâton taillé, couteau, pic, pelle | 2 | 2 cases | 0,5 s |
| Hache, pioche | 3 | 2 cases | 0,5 s |
| **Lance** | **4** | **3 cases** | **0,8 s** |

- **Coup par surprise ×2** : une bête qui ne t'a pas repéré prend double dégâts
  (cerf calme, loup qui rôde ou chasse sans t'avoir vu, ours qui mange, pêche, se repose ou dort, mouton).
- La lance ne coupe pas d'arbre et ne casse pas de pierre (comme le bâton taillé).
- **Recette** : bâton taillé + silex + corde, à l'établi, 4 s.

## La vie des bêtes
| Bête | Vie | Ce qu'il faut (exemples) |
|---|---|---|
| Loup | 8 | 2 coups de lance ; 3 de hache ; 4 de bâton |
| Cerf (et biche) | 6 | 1 coup de lance **par surprise** |
| Ours | 30 | 8 coups de lance ; 10 de hache |
| Mouton (et agneau) | 4 | 1 coup de lance ; 1 de hache par surprise (2 s'il fuit) |

- **Loups** : comme aujourd'hui, la meute fuit après 2 coups (tous loups confondus). Une arme faible les chasse ;
  2 coups de lance sur le même loup le tuent avant la fuite. Un loup blessé qui fuit guérit.
- **Ours** : il charge à chaque coup comme aujourd'hui. Sous **1/3 de sa vie** (10), il s'enfuit, disparaît et
  revient **guéri 2 jours** plus tard.
- **Cerf** : touché sans mourir, il détale (la harde part) et guérit.
- **Mouton** : un mouton tué fait fuir les autres, la **confiance retombe à 0** (il faut les ré-apprivoiser aux baies).

## Approcher le cerf sans bruit
- **Caché dans les herbes hautes** : la harde ne te repère qu'à **3 cases** et ne détale qu'à **2** (la lance
  touche à 3).
- Ailleurs, comme aujourd'hui : elle se fige quand tu marches à 6 cases ; si tu t'arrêtes, elle se calme et tu
  peux avancer encore, mais elle détale toujours à 4 cases.

## Mort et dépeçage
- La bête **tombe sur le flanc**, à plat, yeux fermés, immobile. **Pas de sang.**
- **Couteau en main + Action** à côté du corps : il se penche (barre de progression, comme la récolte) :
  **3 s** pour loup, cerf et mouton, **6 s** pour l'ours. Sans couteau : « Il faut un couteau ».
- **Butin** (dans le sac, ou en baluchon s'il est plein) :
| Bête | Butin |
|---|---|
| Loup | 1 peau de loup, 2 viandes crues |
| Cerf / biche | 1 peau de cerf, 3 viandes crues, 1 bois de cerf (le cerf seulement) |
| Ours | 1 peau d'ours, 5 viandes crues, 1 graisse |
| Mouton | 2 viandes crues, + 1 laine s'il n'était pas tondu |
- Après le dépeçage reste un **petit tas d'os** qui disparaît en 1 jour.
- Un corps **non dépecé disparaît au bout d'1 jour** (les charognards).
- Peaux, bois de cerf et graisse : gardés pour plus tard (couverture, vêtements, lampe, cabane).
- Tout est **sauvegardé** (corps, os, bêtes mortes ou parties).

## Retour des bêtes
- Une meute dont tous les loups sont morts revient **complète 5 jours** après ; un loup mort manque à la meute
  jusque-là.
- Un ours mort : un **nouvel ours 5 jours** après. Les cerfs aussi (la harde se reforme en 5 jours).
- Les moutons ne reviennent pas tout seuls (les agneaux naissent comme aujourd'hui).

## Apparence (aperçu : art/export/objets/apercu_chasse.png)
- **Bêtes mortes** : une pose « mort » de plus pour chaque bête (loup, cerf, biche, ours, brebis, bélier, agneau,
  tondus compris), dessinée par leurs générateurs : couchée à plat, pattes raides, œil fermé.
- **Tas d'os** (12 × 7) : deux os croisés, une côte, un petit crâne, papier et gris clair.
- **Icônes** 16 × 16 : lance (pointe de silex liée de corde), peau de loup (grise), peau de cerf (fauve, ventre
  clair), peau d'ours (brune, griffes claires), bois de cerf (ramure sable), graisse (pain crème dans une feuille).
- **Lance tenue en main** : 7 × 22, la pointe au-dessus de la tête du héros.

## Dans les réglages
- `objets.json` : `degats` de chaque arme ; nouveaux objets lance, peau_loup, peau_cerf, peau_ours, bois_cerf,
  graisse. `recettes.json` : la lance.
- `reglages.json`, section « chasse » : vie de chaque bête, surprise ×2, durées de dépeçage, butin, corps 1 jour,
  os 1 jour, retour 5 jours, fuite de l'ours sous 1/3, guérison 2 jours, herbes hautes (repère 3, fuite 2).

## Dans le jeu
- Dégâts : `EtatJoueur.degats_frappe()` (le plus fort des objets tenus, « degats » dans objets.json) ; la
  recharge : `EtatJoueur.recharge_frappe()` (« recharge_frappe_s », la lance 0,8 s).
- Chaque bête a sa `vie` ; c'est son groupe qui décide : `Meute.loup_frappe`, `Harde.cerf_frappe`,
  `Troupeau.mouton_frappe`, `Ours.recevoir_frappe`. Les cerfs sont maintenant « frappables » (avant, on ne
  pouvait pas les toucher).
- **Changement** : avant, avec un outil en main, la meute fuyait dès le 1er coup ; c'est maintenant toujours au
  2e coup (sinon la lance ne pourrait jamais tuer un loup sans surprise). Un loup tué fait fuir la meute.
- Le corps : `scripts/faune/corps.gd` (Corps) ; le dépeçage : `scripts/faune/depecage.gd` (Depecage, une
  récolte comme les autres, qui demande le couteau en main : `refus()` dans recoltable.gd).
- Images « mort » : générateurs du loup, de l'ours, du cerf et du mouton ; lance, peaux, bois, graisse, os :
  `art/outils/generer_chasse.py`.
- Sauvegarde : clés « faune » (meute, ours, harde : vivants, dernier tué, retour) et « corps » dans zone.gd.
- Le cerf touché a son poids de coup (section « impact », profil « cerf »).

## Décisions (2026-12-07)
- Découpage : la lance et le dépeçage d'abord, l'arc ensuite.
- Valeurs de dégâts et de vie proposées : validées. Ton sobre, sans sang. Moutons tuables (4 PV).
