# Fiche : les meubles de la cabane

**Type** : objets + système
**Statut** : validée (2026-12-25)
**Étape** : après la démo, avec la cabane en vue de côté (vue_de_cote.md, étape 2)
Liée à : vue_de_cote.md, cabane.md, etabli.md, fabrication.md, recolte.md.

## En une phrase
La cabane finie est vide : le joueur fabrique ses meubles, les pose où il veut et les reprend quand il veut.

## Décidé par le porteur (2026-12-25)
- **Rien au départ** : ni paillasse, ni coffre. La paillasse se fabrique, par exemple avec des herbes.
- On pose les meubles **n'importe où**.
- Les premiers : **lit, boîte de rangement, porte-outils** (en plus de la paillasse).
- On peut les **reprendre** pour les changer de place.

## Les meubles
| Meuble | Où on le fabrique | Matériaux | Durée | Taille (cases) | Ce qu'il apporte |
|---|---|---|---|---|---|
| **Paillasse** | à la main | 10 fibres | 3 s | 2 × 1 | dormir comme aujourd'hui : +30 de vie |
| **Lit** | établi | 6 planches + 2 cordes + 6 fibres | 6 s | 2 × 1 | dormir mieux : +60 de vie |
| **Boîte de rangement** | établi | 6 planches + 1 colle | 5 s | 1 × 1 | 16 places, comme le coffre actuel |
| **Porte-outils** | établi | 3 planches + 1 corde | 4 s | 2 × 1, au mur | 6 outils ou armes, qu'on voit accrochés |

- Les **fibres** viennent des herbes hautes, comme aujourd'hui.
- Dormir coûte toujours 15 de faim et de soif ; avec la cheminée allumée, la vie remonte toujours complètement.
- Sans paillasse ni lit : on ne peut pas dormir dans la cabane (« Il te faut une paillasse »).

## Poser
- Dans la cabane, vue de côté : sac → **Poser**, comme l'établi. Un **fantôme** du meuble suit le héros, papier si la
  place est libre, abricot sinon. **Action** : posé. **Rouvrir le sac** : annulé.
- **N'importe où** sur le sol ou la mezzanine, calé sur les cases de 16 px pour que ce soit facile au doigt.
- Interdit : l'un sur l'autre, devant la porte, sur l'échelle, sur la cheminée.
- Le porte-outils s'accroche au mur, à hauteur du héros : on peut passer dessous et poser un meuble bas dessous.
- Un meuble ne bloque pas le passage : on marche devant.
- Pas de nombre maximal : la place dans la cabane sert de limite.
- Dehors, un meuble ne se pose pas (« À poser dans la cabane »).

## S'en servir et reprendre
- **Action (appui court)** devant : dormir, ouvrir la boîte, ouvrir le porte-outils.
- **Action tenue 1 s**, cercle qui se remplit : le meuble revient **entier** dans le sac.
- Une boîte ou un porte-outils se reprend **vide** seulement (« Vide-la d'abord ») : rien ne se perd.
- Sac plein : on ne peut pas le reprendre (« Sac plein »).

## Ce que ça change dans la cabane
- Le toit ne donne plus la paillasse ni le coffre : il donne l'abri et le droit de poser des meubles.
- La **réapparition devant la porte** ne demande toujours que le toit, pas de lit.
- **Démonter la cabane** : les meubles et leur contenu tombent dans le baluchon, comme le coffre aujourd'hui.
- Après la mort, rien ne bouge dans la cabane.
- **Parties déjà commencées** (cabane avec toit) : elles reçoivent une paillasse et une boîte déjà posées, la boîte
  avec tout le contenu de l'ancien coffre.

## Apparence (style de la cabane : aplats, contour encre)
- **Paillasse** : un tas d'herbes sèches aplati, quelques brins qui dépassent.
- **Lit** : un cadre de planches, des cordes tendues, l'herbe dessus.
- **Boîte** : des planches, un couvercle ; il se lève quand on l'ouvre.
- **Porte-outils** : une planche au mur et ses chevilles ; chaque outil rangé y est dessiné.
- Une icône de sac pour chacun.

## Dans le jeu (piste, à vérifier au moment de coder)
- `recettes.json` et `objets.json` : les 4 meubles ; `reglages.json`, section « cabane » : places, vie rendue.
- La boîte reprend le code du coffre (`panneau_cabane.gd`) ; la cabane sauvegarde une liste de meubles.
- Test : fabriquer, poser, place refusée, reprendre, boîte pleine refusée, ancienne sauvegarde sans objet perdu.

## Décisions (2026-12-25)
- Les coûts et la vie rendue (paillasse +30, lit +60) : validés, à ajuster en jouant.
- Le porte-outils prend les outils **et** les armes (lance, arcs).
- Autant de boîtes qu'on veut : la place dans la cabane est la seule limite.
