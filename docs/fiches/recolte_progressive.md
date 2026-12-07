# Fiche : récolte progressive et branches des arbres

**Type** : système + animation + objet · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/recolte.md, docs/fiches/frappe.md, docs/fiches/mitis.md

## En une phrase
On ne ramasse plus d'un coup : on **maintient Action**, le héros se penche puis s'accroupit, un cercle se remplit ;
et on peut **frapper un arbre** pour en faire tomber une **branche**, au risque d'attirer Mitis le soir.

## Récolte progressive
- **Maintenir Action** (clavier ou bouton main) : un petit **cercle papier se remplit** au-dessus de l'objet.
  Cercle plein → l'objet est ramassé (« +1 pierre »).
- **Lâcher** la touche ou **bouger** avant la fin : rien n'est ramassé, le cercle se vide.
- Pose : **penché** pendant la première moitié du temps (nouvelle image), puis **accroupi** (la pose actuelle).
  3 directions, jour et nuit.
- Pendant la récolte, Mitis l'entend comme avant (`alerte_recolte`, 4 cases).
- Ne change pas : boire, allumer le feu, reprendre le baluchon et manger depuis le sac restent immédiats.

### Durées (réglables dans `objets.json`, champ `duree_s` de chaque source)
| Source | Durée |
|---|---|
| Brindilles | 0,4 s |
| Caillou, champignons | 0,5 s |
| Herbes hautes, roseaux | 0,6 s |
| Buisson à baies | 0,8 s |
| Branche tombée | 0,4 s |

## Frapper un arbre (avec la frappe, touche F)
- Chaque coup sur un arbre le fait **trembler** et **tomber quelques feuilles** (ou des aiguilles de pin).
- **Au 3e coup, une branche tombe** au pied de l'arbre ; on la ramasse (récolte progressive, 0,4 s).
- **Au plus 2 branches par arbre** ; elles **repoussent en 1 jour de jeu**. Un arbre sans branche tremble quand même.
- Le compte des coups et des branches n'est **pas sauvegardé** (pour la démo) : il repart à zéro au rechargement.

## Le bruit d'un coup sur un arbre
- **Le jour** : il s'entend comme une **course** (Mitis à 7 cases ; les oiseaux posés autour s'envolent).
- **Le soir et la nuit** (dès le crépuscule) : il s'entend en plus **jusqu'à 15 cases**. Mitis ne réagit **pas tout de
  suite** : **10 à 20 s plus tard**, si elle n'est pas déjà en chasse, elle part vers **l'endroit du coup** et y cherche.
  Le joueur a le temps de partir ou de rester près du feu (elle n'entre jamais dans sa lumière).
- Réglages (`reglages.json`, section `mitis`) : `appel_cases` 15, `appel_delai_min_s` 10, `appel_delai_max_s` 20.

## Branche (nouvel objet)
- Différente du bois (les brindilles) : elle servira plus tard pour le bâton, la torche et les outils.
- Icône 16 × 16 : une branche brun bois en diagonale, une **fourche**, **deux petites feuilles** vert tendre.
- Au sol, au pied de l'arbre : la même en plus petit (12 × 8).
- Pile de 10.

## Outils
`art/outils/generer_branche_et_penche.py` (`--apercu` pour valider) : l'icône, la branche au sol, la pose « penché ».

## Dans le jeu (fait le 2026-12-07)
- `heros.gd` : `_recolter`, `_duree_recolte`, `_annuler_recolte` ; le cercle est dessiné dans `_dessiner_indications`.
  Une roulade, un dash, une frappe ou une projection annulent la récolte en cours.
- `arbre.gd` : `recevoir_frappe` (coups, branches, repousse) ; `branche_tombee.gd` : la branche qui tombe et se ramasse.
- `mitis.gd` : `entendre_coup` (l'appel, avec son délai).
- Ajouté en route (pour que l'appel marche vraiment) : Mitis **longe les obstacles** (arbres, rochers) au lieu de
  s'arrêter net, et **renonce après 15 s** si elle n'arrive pas à atteindre l'endroit d'un bruit
  (de l'autre côté de la rivière, par exemple : elle ne traverse pas l'eau). Elle cherche alors sur place.

## Questions ouvertes
Aucune.
