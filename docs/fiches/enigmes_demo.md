# Fiche : les énigmes de la démo, et ce qui fait durer le jeu

**Type** : système · **Statut** : **à valider** (proposition du 2026-12-23 ; les énigmes ne sont pas codées, elles attendent dans le kanban) · **Étape** : D, puis V1
Lié à : epreuves_enigmes.md (cadre validé), intrigue.md, gueule.md

## En une phrase
Le jeu dure parce que le joueur **comprend** de nouvelles choses, pas parce que la carte est immense : ce qu'il
apprend rouvre des lieux où il est déjà passé.

## Le principe : la clé, c'est le savoir
Une porte ne demande pas un objet, mais une chose qu'on a observée. Tout est visible dès le début ; on ne savait pas
le lire. Pour ce projet, c'est le meilleur rapport entre durée et travail : un même lieu sert deux ou trois fois.

Cinq règles pour des énigmes dures mais justes :
1. **Tout indice est dans le monde**, jamais dans un menu ni sur internet.
2. **Deux indices séparés** au moins : on les rapproche soi-même.
3. **Réfléchir va plus vite qu'essayer au hasard**, mais se tromper n'est jamais puni.
4. **Une énigme ratée se retente tout de suite, et l'échec apprend quelque chose** ; ce qu'on a compris reste acquis.
5. **Une énigme difficile n'est obligatoire que si elle a deux chemins d'indices.** Les plus dures sont facultatives.

## Les quatre énigmes de la démo
Elles s'enchaînent : la 1 pose la question de la 2, la 2 ouvre la salle de la 3, la 4 donne le nombre de la 3.

### 1. La fresque qui fuit la lumière (lumière et ombre)
- **Lieu** : salle des bassins de la Gueule, près des lucioles.
- **Ce qu'on voit** : une paroi gravée. À la torche, tout est blanc et plat.
- **Indices** : les lucioles s'éteignent quand on court ou qu'on frappe (déjà en jeu) ; un dessin de main fermée sur
  une flamme.
- **Solution** : ranger la torche, attendre sans geste vif que les nuées se rallument. Leur lumière rasante montre
  quatre moments de la journée, dans l'ordre de leurs lampes (aube, jour, crépuscule, nuit), et la question :
  **« De loin, quand sont-ils debout ? »**
- **Pourquoi c'est bien** : tout le jeu dit « la lumière te sauve » ; ici, il faut oser le noir.
- **Échec** : aucun, on attend. **Un signe qu'on est sur la voie** : dès que la torche est rangée, un seul des quatre
  dessins se devine ; les autres viennent avec les lucioles.
- **À créer** (petit) : la fresque (3 états), une règle « torche rangée + lucioles calmes ».

### 2. Les stèles des bêtes (observation et mécanisme)
- **Lieu** : le passage vers la grande salle nord-ouest, aujourd'hui vide, fermé par une porte de pierre.
- **Ce qu'on voit** : trois stèles, **cerf, mouton, loup**. Chacune a quatre petites lampes : aube, jour, crépuscule,
  nuit. Celle de l'aube est brisée sur la stèle du loup. Un levier au milieu.
- **Indices** : la fresque ; et la vraie vie des bêtes dans la Lisière.
- **Solution** (comportements déjà en jeu) :

| | Aube | Jour | Crépuscule | Nuit |
|---|---|---|---|---|
| Cerf | debout | couché | debout | couché |
| Mouton | debout | debout | debout | couché |
| Loup | (lampe brisée) | dort | **assis**, il hurle | debout |

- **Le piège** : au crépuscule, on entend le loup et on le croit debout. Il faut être allé le voir.
- **Pourquoi « de loin »** : une harde qu'on approche se lève, même en plein jour.
- **La lampe brisée** : à l'aube, les loups rentrent ; la réponse serait discutable, on ne la demande donc pas.
- **Échec** (validé le 2026-12-23) : le levier retombe, la torche reste allumée. En facile et moyen, la pierre sonne
  **autant de fois qu'il y a de stèles justes** (0, 1 ou 2), sans dire lesquelles. En difficile, elle ne dit rien.
- **À créer** (gros) : 3 stèles, 1 levier, 1 porte, la paroi à resserrer sur la carte (le passage est large
  aujourd'hui), l'état « ouverte » dans la sauvegarde.

### 3. L'eau qui pèse (mécanisme)
- **Lieu** : la salle nord-ouest, une fois ouverte.
- **Ce qu'on voit** : une vasque marquée de **cinq** traits, au bout d'un contrepoids ; un filet d'eau ; une cruche
  enchaînée, marquée de **trois** traits. (Pas la gourde : en y buvant une gorgée, on tricherait.)
- **Indices** : les traits ; la page trouvée à l'énigme 4 dit « quatre ».
- **Solution** : verser 3 ; remplir, verser 2 (la vasque est pleine, il reste 1) ; vider la vasque ; verser ce 1 ;
  remplir, verser 3. Il y a **4**.
- **Échec** : la vasque se vide, on recommence.
- **À créer** (moyen) : la vasque (6 niveaux), la cruche (4 niveaux). Action sur l'eau remplit la cruche ; Action sur
  la vasque verse ; tenir Action la vide. Clavier et tactile : le même bouton.

### 4. Le carnet du veilleur (textes et observation)
- **Lieu** : la Lisière. Deux pages : une près de l'enclos, une près de l'arbre-refuge.
- **Page A** : « Place-toi où ils chantent le soir, et descends droit jusqu'au chemin. »
- **Page B** : « Du gué, tourne le dos aux pins. Ce que je cache, tout le monde marche dessus. »
- **Solution** : au crépuscule, repérer où les loups s'assoient pour hurler (rien d'autre ne montre leur tanière) ;
  descendre vers le sud jusqu'au chemin qui part du gué vers l'ouest ; creuser à la pelle au croisement.
- **Ce qu'on trouve** : la dernière page : « Quatre, pas une goutte de plus. »
  (« Suis le soleil qui se couche » demandait de savoir où est l'ouest : le jeu ne le montre nulle part.)
- **Échec** : un trou pour rien. À moins de 2 cases du bon endroit, « La terre a déjà été remuée » au lieu de « Rien ».
- **À créer** (moyen) : 2 pages, leur affichage, 1 objet enterré. Creuser existe déjà.

**Récompense de la suite** : un sac plus grand (déjà prévu en V1), et la première réponse sur les ruines.

### L'aide (réglages à mettre dans `difficulte.json`)
| | Facile | Moyen | Difficile |
|---|---|---|---|
| Première pensée du héros | après 2 min près de l'énigme | après 8 min | jamais |
| Seconde pensée, plus claire | après 5 min | jamais | jamais |

## Une difficulté élevée, même en moyen (validée et en jeu le 2026-12-23)
| Réglage | Moyen avant | Moyen en jeu | Difficile avant | Difficile en jeu |
|---|---|---|---|---|
| Faim et soif après la mort | 100 | **50** | 100 | **30** |
| Morsure de loup | 15 | **20** | 20 | **28** |
| Coup d'ours | 25 | **35** | 35 | **50** |
| Risque de l'eau de rivière | 5 % | **15 %** | 10 % | **25 %** |
| Vie maximale après la mort | 70 | **60** | 40 | 40 |
| Durée du malus | 3 min | **4 min** | 6 min | 6 min |

Le facile ne change pas. Je ne propose **pas** d'accélérer la faim et la soif : cela occuperait les mains sans rendre
le jeu plus intéressant, et presserait le joueur pendant les énigmes.

## Ce qui fait durer la V1
1. **Trois couches par lieu** : le chemin de l'histoire ; des secrets pour les curieux ; une énigme très dure.
2. **Une grande énigme sur tout le jeu** : chaque zone cache un signe des Veilleurs. Ensemble, ils se lisent
   autrement et ouvrent la vraie fin.
3. **Des lieux qui changent de sens** : la nuit, le crépuscule ou un savoir nouveau montrent autre chose.
4. **Un carnet qui se remplit seul** de ce qu'on a observé, sans jamais donner la conclusion.
5. **Deux ou trois fins** (déjà validées), dont une liée aux secrets.

## Deux tensions à trancher
- **« Survie tranquille » et « difficulté élevée ».** Ma proposition : dur à comprendre, calme à jouer. La
  difficulté vient des énigmes et des nuits, pas d'un stress permanent.
- **« Beaucoup d'énigmes » et « petit mais fini ».** Ma proposition : ces quatre énigmes pour la démo, puis on
  regarde des joueurs les faire avant d'en écrire d'autres.

La démo est prévue pour 15 à 20 min ; avec ces quatre énigmes, elle sera sans doute plus longue. Combien : à mesurer
avec des testeurs.

## Questions
1. Ces quatre énigmes te plaisent-elles ? Laquelle coder en premier ? (Je propose la 1 : la moins longue, et elle
   dit vite si le ton plaît.)
2. La suite est-elle obligatoire pour finir la démo, ou facultative ?
3. (réglé le 2026-12-23) Les chiffres de la difficulté.
4. Le sac agrandi comme récompense : d'accord ?
5. (vu plus tard, avec le porteur) Qui étaient les Veilleurs ? Les textes des énigmes en dépendent.
6. (réglé le 2026-12-23) Les stèles aident après une erreur en facile et moyen, pas en difficile. Au hasard : 2 048
   réglages sans aide, une quarantaine d'essais patients avec.
7. (réglé le 2026-12-23) Les quatre signes de la fresque sont l'écriture des Veilleurs dans tout le jeu (intrigue.md).

(Corrigée le 2026-12-23 d'après les articles de `inspi_sci/` : échecs utiles et non punis ; idées liées dans
`docs/idees_recherche.txt`.)
