# Fiche : la pioche, le pic et la pelle

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : système + objets + décor · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/etabli.md (les outils), hache.md, rocher.md

## En une phrase
Pioche en main, on casse les rochers (pierres) ; pic en main, on détache le silex ; pelle en main, on arrache
les souches et on creuse le sol (argile près de l'eau, parfois un ver).

## Le geste (pour les trois)
Le coup actuel (bouton poing / F), l'outil visible en main. Chaque coup : la chose frappée tremble, des éclats
sautent (gris pour la pierre, une étincelle sur le silex, des mottes pour la terre).

## Pioche : casser les rochers
- **Rocher moyen : 4 coups → 4 pierres. Gros rocher : 8 coups → 8 pierres + 1 silex.**
- Il laisse des **éclats gris** au sol (on passe dessus) ; la case devient **libre** (on peut y poser un établi).
- **Ne revient pas** (sauvegardé). Le gros rocher était une cachette : on peut la détruire.
- La pioche ne fait rien au silex, aux cailloux, aux rochers dans l'eau.
- **Bruit fort** (comme la hache) : Mitis entend, les oiseaux posés à moins de 6 cases s'envolent.

## Pic : détacher le silex
- Sur un **affleurement de silex** : **1 silex par coup, 3 au plus** ; puis il est épuisé (message « Plus de
  silex ici ») et **se reforme en 2 jours** (sauvegardé). L'affleurement reste (il bloque toujours).
- Le pic ne casse pas les rochers. Bruit fort.

## Sans le bon outil (validé le 2026-12-23)
- Frapper un rocher sans pioche, ou le silex sans pic : un **choc sourd** (le son de la pierre, plus faible) et
  « **Il faut une pioche** » ou « **Il faut un pic** ». Le rocher ne bouge pas.
- Rien de tout cela si le coup a touché quelque chose de plus proche (une bête, un arbre), si l'on tient la pelle (elle creuse), ou
  quand une bête menace (instinct à partir de 50) : on ne gêne pas un combat.

## Pelle : arracher une souche
- Sur une **souche** (ou une pousse) : **3 coups** → elle disparaît (**+1 bois**), un **tas de terre** reste
  1 jour, la case devient **libre**, plus de repousse (sauvegardé). **Bruit moyen** (comme marcher).

## Pelle : creuser
- Si le coup ne frappe pas une souche, la pelle creuse **la case devant** (même s'il secoue un arbre voisin) (herbe, terre ou chemin, rien dessus) :
  **3 coups → un trou** (il se rebouche en **1 jour** ; pas de nouveau trou sur un trou).
- Gain : **1 argile** si de l'eau est à moins de 2 cases ; sinon **1 chance sur 3 d'un ver**. Bruit moyen.
- Les trous ne sont pas gardés à la sauvegarde (ils durent 1 jour).

## Nouveaux objets (`game/data/objets.json`)
- **Silex** (pile 20) : pour de meilleurs outils plus tard, et allumer un feu (fiche à part, plus tard).
- **Argile** (pile 20) : pour construire plus tard.
- **Ver** (pile 10) : appât plus tard ; se mange cru (faim +2, même risque de maladie que la viande crue).

## Ce qui ne change pas
Les recettes validées (couteau, hache… en pierre) restent telles quelles.

## Dessins (aperçu : `art/export/decors/apercu_sol.png`)
Icônes silex, argile, ver ; au sol : éclats, trou, tas de terre. Outil : `art/outils/generer_sol.py`.

## Réglages (`game/data/reglages.json`, section « outils »)
coups_rocher_moyen 4, coups_gros_rocher 8, pierres_moyen 4, pierres_gros 8, silex_gros 1, silex_max 3,
silex_jours 2, coups_souche 3, coups_trou 3, eau_argile_cases 2, chance_ver 0.33, trou_jours 1.

## Dans le jeu (2026-12-07)
- `rocher.gd` (`recevoir_frappe`, `_casser`, `etat` / `restaurer`) ; `arbre.gd` (`_coup_de_pelle`, `_arracher`) ;
  `zone.gd` (`liberer`, `creuser`, `marquer`, `eau_proche` ; sauvegarde « rochers ») ; `marque_sol.gd` (trou,
  tas de terre) ; `heros.gd` (`_creuser`) ; `EtatJoueur.donner_ou_deposer` (sac, sinon baluchon).
- Ajusté au codage : la pelle creuse même si le coup secoue un arbre voisin (sinon on ne pouvait presque jamais
  creuser près d'une forêt ou de la rivière).

## Questions ouvertes
Aucune.
