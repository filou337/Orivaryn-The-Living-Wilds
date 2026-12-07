# Fiche : cuisine et soins

**Type** : système + objets
**Statut** : validée (2026-12-07)
**Étape** : V1 (2026-12-07)
Liée à : feu_de_camp.md, cabane.md, eau.md, jauges_survie.md, frappe.md (viande crue), fabrication.md, torche.md.

## En une phrase
Au feu, on fait griller ce qu'on a cueilli ou chassé (plus nourrissant, sans risque), on fait bouillir l'eau de sa
gourde ; et un bandage remonte la vie.

## Les plats
| Cru | Cuit (4 s au feu) | Ce que ça rend |
|---|---|---|
| 1 viande crue (+10 faim, risque d'être malade) | 1 **viande grillée** | +30 faim, sans risque |
| 2 champignons (+15 faim chacun) | 1 **champignons grillés** | +35 faim |
| 3 baies (+8 faim, +3 soif chacune) | 1 **baies cuites** | +20 faim, +10 soif, +5 vie |
| 1 ver (+2 faim, risque) | 1 **ver grillé** | +5 faim, sans risque |

- Les plats cuits se mangent depuis le sac, comme le cru (« Manger »). Piles de 10. Rien ne pourrit.

## Cuire au feu
- Devant un **feu allumé** (feu de camp), **tenir Action**. L'appui court garde son rôle (allumer, nourrir le feu).
- **S'il y a plusieurs choses possibles**, une petite **rangée d'icônes** apparaît au-dessus du feu : allumer une
  torche, viande, champignons, baies, ver, faire bouillir la gourde (seulement ce qu'on a). **Gauche / droite**
  (ou toucher l'icône) pour choisir ; on garde Action tenue, le cercle se remplit, ça cuit.
  **S'il n'y a qu'une chose possible**, ça commence tout de suite (comme aujourd'hui pour la torche).
- Pendant la cuisson : le héros accroupi, une **broche** en travers du feu, le morceau dessus.
- **Un morceau toutes les 4 s** tant qu'on tient Action et qu'il reste du cru (le cercle repart à chaque morceau).
  Lâcher : on s'arrête (ce qui est cuit reste cuit). Bouger (haut / bas) annule.
- Le bruit : comme rester immobile.

## Dans la cabane (cheminée)
- Un bouton **« Cuire »** dans le panneau, quand le feu de la cheminée brûle : la même rangée de choix (sans la
  torche, qui a déjà son bouton), puis la cuisson se fait sous nos yeux dans la vignette (la broche au-dessus du
  feu), un morceau toutes les 4 s, jusqu'à ce qu'il n'y ait plus de cru ou qu'on appuie sur **« Arrêter »**.

## La gourde
- Fabriquée à l'établi (déjà là). Elle contient **3 gorgées**.
- **À la rivière, Action** : on boit (comme avant) tant qu'on a soif ; si on n'a plus soif, la gourde se remplit.
  **Tenir Action** à la rivière (1 s) : remplit la gourde directement.
- **Faire bouillir** : au feu (dans la rangée de choix), **6 s** ; dans la cabane, avec « Cuire ».
- **Boire** depuis le sac (bouton « Boire ») : **+30 soif** par gorgée ; **non bouillie**, le même risque d'être malade
  que la rivière ; **bouillie, aucun risque**.
- Remplir une gourde d'eau bouillie avec de l'eau de la rivière : toute l'eau redevient non bouillie.
- L'icône : gourde vide, gourde d'eau (eau visible), gourde d'eau bouillie (un filet de vapeur) ; une petite barre
  montre les gorgées qui restent (comme la torche).

## Le bandage
- Recette à la main : **2 fibres + 1 laine → 2 bandages** (ou **2 fibres + 1 peau de cerf → 2 bandages**), 3 s.
- Depuis le sac, bouton **« Soigner »** : la vie remonte de **25, doucement en 10 s**. Pas si la vie est pleine
  (« Pas blessé »).
- On peut **marcher** pendant ce temps ; **courir, frapper, ou être touché** l'arrête (ce qui est soigné le reste).
- Pendant le soin : une petite **croix sable** au bout de la barre de vie.

## Apparence (aperçu : art/export/objets/apercu_cuisine.png)
- De gauche à droite : viande crue (pour comparer), viande grillée (dorée, traits du gril), champignons grillés sur
  une brochette, baies cuites dans un bol de bois, ver grillé, bandage (rouleau clair, croix sable), gourde vide,
  d'eau, d'eau bouillie.
- La rangée de choix : des cadres papier, le choisi bordé d'abricot. La broche : deux fourches de bois et une tige.

## Dans les réglages
- `objets.json` : les plats (« nourrit », « soin » pour les baies cuites), bandage, gourde (gorgées).
- `recettes.json` : les bandages. Une nouvelle section « au_feu » (cru → cuit, quantités, durée).
- `reglages.json`, section « cuisine » : cuire_s (4), bouillir_s (6), gorgees_gourde (3), remplir_s (1),
  bandage_vie (25), bandage_s (10).

## Dans le jeu
- L'état : `etat_joueur.gd` — `manger` (avec la vie), `choses_au_feu`, `cuire`, `place_gourde`, `gourde_a_remplir`,
  `remplir_gourde`, `boire_gourde`, `bouillir_gourde`, `soigner`, `arreter_soin`, `soin_reste` ; `est_unique` (une
  torche ou une gourde garde sa place entière : sac, coffre, baluchon).
- Au feu : `heros.gd` — `_commencer_au_feu`, `_choisir_au_feu`, `_fini_au_feu` (la cuisson qui s'enchaîne :
  `_maintien_suite`), la rangée et la broche (`_dessiner_au_feu`), le toucher (`_input`). À la rivière : tenir Action
  sur soi (`interagir()` pour l'appui court). Frapper et être touché arrêtent le bandage.
- Le sac : boutons « Boire » et « Soigner » (`inventaire.gd`), la barre des gorgées. La croix : `jauges.gd`.
- La cabane : « Cuire », les choix, « Arrêter » (`panneau_cabane.gd`), la broche dans la vignette.
- Données : `recettes.json` (« au_feu », les bandages), `objets.json` (les plats, le bandage), `reglages.json`
  (section « cuisine »). Dessins : `art/outils/generer_cuisine.py` ; test : `outils/tests/test_cuisine.gd`.

## Décisions (2026-12-07)
- Cuire en tenant Action au feu, avec un petit choix s'il y a plusieurs choses ; un bouton « Cuire » dans la cabane.
- Plats : comme proposé. Gourde à remplir, bouillir au feu, boire depuis le sac ; on boit d'abord à la rivière.
- Bandage : 25 vie en 10 s, on peut marcher.
