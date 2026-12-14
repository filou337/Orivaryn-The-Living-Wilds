# Fiche : Mitis, la créature cachée (concept)

> **Fiche retirée le 2026-12-14** : Mitis (et ses indices) ne fait plus partie du jeu (nouvelle tournure, voir docs/vision.md). Gardée pour mémoire ; le code, les images et les sons ont été supprimés.

**Type** : créature
**Statut** : validée (2026-12-07) — concept : pas encore de dessin ni de code
**Étape** : D

## En une phrase
Mitis (« la douce », en latin : un nom ironique) est une bête mystérieuse, presque aveugle, qui chasse au bruit
dans le sous-bois et les grottes, surtout la nuit, et qui bondit par surprise sur ceux qui s'approchent trop.

## Apparence
- **Pas un vrai animal** : une bête qu'on ne sait pas nommer. Quadrupède **maigre et bas, long cou**,
  entre un loup très maigre et un gros lézard ; elle se faufile dans les fourrés.
- Taille : **32 × 24 px** (deux fois la masse du héros ; d'abord 24 × 16, agrandie le 2026-12-07).
- Couleurs de sous-bois : **vert nuit, écorce sombre, taupe** ; elle se fond dans la forêt.
  Seuls ses **yeux clairs** (sable ou vert lumière) se voient dans le noir.
- Le dessin viendra avec sa propre fiche d'animations (cachée, rôde, signal, bond, touchée, fuit).

## Où on la trouve
- **Une seule** Mitis par zone.
- Le jour : au fond des grottes et dans les fourrés les plus sombres, **très rare dehors**, peu active.
- La nuit : elle rôde dans toute la forêt.

## Comportement
- **Elle chasse ce qui fait du bruit** (presque aveugle, elle chasse à l'oreille) : courir, dasher, récolter
  l'attirent ; marcher doucement ou rester immobile aide à passer. Elle utilise le bruit déjà calculé pour les
  lapins et les oiseaux (`heros.portee_bruit`).
- **La lumière** (changé le 2026-12-07 par le porteur) : le feu ne lui fait pas vraiment peur. Quand elle entre dans
  sa lumière, elle **recule 3 à 5 s** (une fois par poursuite), puis elle peut revenir et attaquer, même près du feu.
  Le feu fait gagner du temps, il ne protège plus. Une **torche** tenue
  la fait reculer : elle n'ose pas bondir de face, tourne autour et attend que la torche s'use.
- **L'attaque surprise** : quand le héros est trop près, l'instinct monte au maximum, puis un **signal court**
  (≈ 0,5 s : yeux qui s'allument, souffle), puis elle **bondit** de 2 à 3 cases en ligne droite.
- **Si elle touche** : grosse perte de vie (≈ − 40, réglable selon la difficulté), le héros est un peu projeté ;
  elle repart se cacher et revient plus tard. Deux attaques ratées d'affilée peuvent tuer.

## Parades du joueur
1. **Frapper pendant le signal** (avant le bond) : elle crie, s'enfuit et ne revient que **bien plus tard**
   (plusieurs minutes). **Pas de points de vie** : on ne peut pas la tuer dans la démo, le mystère reste.
2. **Roulade** au bon moment : le bond est esquivé (le héros est invulnérable pendant la roulade).
3. **Arbre-refuge** : grimper la met hors d'atteinte (fiche à faire).
4. **La lumière** : feu allumé, torche.

## Indices avant qu'elle se montre
- Les **oiseaux** proches se taisent et s'envolent.
- **Buissons et herbes hautes** qui remuent sans vent là où elle passe.
- La nuit, des **yeux** dans le noir qui apparaissent puis disparaissent.
- Des **traces de pattes** au sol qui s'effacent lentement.

## Questions ouvertes (fiches suivantes, avant le code)
- Ses animations et son dessin exact (fiche d'apparence, avec aperçu).
- Les chiffres : distance à laquelle elle entend chaque bruit, distance du bond, durée du signal, dégâts par
  difficulté, temps avant son retour après une fuite.
- L'instinct (jauge invisible, signaux : bord d'écran, battement, son, vibration) : sa propre fiche.
- Ses sons (bruissements, souffle, cri) : sources libres (CC0 / CC-BY) à trouver.

## Décisions
- 2026-12-07 : bête mystérieuse (pas un vrai animal ; sanglier et grizzly restent des animaux à part),
  quadrupède maigre et bas à long cou, 24 × 16, couleurs de sous-bois et yeux clairs, sous-bois et grottes
  surtout la nuit, chasse au bruit, bond depuis sa cachette, grosse perte de vie puis fuite, frappée = fuit
  longtemps (pas de points de vie), feu = refuge, torche = recul, jour = très rare, indices : oiseaux, buissons,
  yeux, traces. Une seule. Nom : **Mitis** (ironique : « la douce »).

## Code (version simple, 2026-12-07)
`game/scripts/creatures/mitis.gd` : machine à états (cachée le jour, rôde la nuit, s'approche d'un bruit,
cherche puis perd la trace, signal, bond, fuite, absente). Cachette : lettre **M** dans la carte
(`zone_test.txt`, dans les pins à l'est de la rivière). Son oiseau : `oiseau_mitis.gd` (fait le 2026-12-07). Indices, frappe, arbre-refuge : faits le 2026-12-07
(voir indices_mitis.md, frappe.md, arbre_refuge.md). Torche : faite le 2026-12-07 (torche.md). Pas encore fait : les grottes.

## Mitis « libre » (2026-12-07, demandé par le porteur)
- Elle **contourne les obstacles** (vrai chemin calculé par la zone, `Zone.chemin_mitis`) et **traverse l'eau**.
- Une **poursuite** dure au plus **30 / 45 / 60 s** (facile / moyen / difficile, `difficulte.json`, `poursuite_s`),
  au total (le temps ne repart pas à zéro quand elle réentend le héros). Ensuite elle **renonce** : elle cherche sur place,
  repart rôder, et **ignore le héros 20 s** (`renonce_s`), même s'il fait encore du bruit.
- Le feu : voir « La lumière » plus haut (`recul_min_s` / `recul_max_s`).
- L'arbre-refuge : voir docs/fiches/arbre_refuge.md (elle tourne au pied et gratte le tronc, sans attaquer).

