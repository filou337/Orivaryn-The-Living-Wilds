# Fiche : apparence de Mitis et de son oiseau

> **Fiche retirée le 2026-12-14** : Mitis (et ses indices) ne fait plus partie du jeu (nouvelle tournure, voir docs/vision.md). Gardée pour mémoire ; le code, les images et les sons ont été supprimés.

**Type** : créature (dessin, animations) · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Concept : docs/fiches/mitis.md

## Mitis
- Quadrupède maigre et bas, long cou, **cases de 32 × 24** (deux fois la masse du héros ; agrandie le 2026-12-07
  pour être plus imposante) ; contour encre.
- **Épaules massives, dos voûté**, hanches maigres ; pattes avant plus épaisses, avec des **griffes couleur os** ;
  **cou épais**.
- **Tête cachée sous une crinière** vert nuit : on ne voit que les **yeux sable pâle** qui dépassent.
- Corps écorce sombre, dessus taupe ; **crête de pointes** sur le dos, plus haute sur les épaules, qui se **dresse pendant le signal** ;
  **mousse et petites feuilles** sur le dos (camouflage) ; **longue queue fine** qui ondule.
- **Les yeux brillent la nuit** : dessinés à part par le jeu, ils ne sont pas assombris par la nuit.

### Animations (3 directions : côté, face, dos ; le côté est retourné pour aller à gauche)
| Animation | Images | Ce qu'on voit |
|---|---|---|
| tapie | 2 | couchée au sol, cou allongé devant ; la queue bouge, les yeux clignent |
| rode | 4 | marche lente, pattes en alternance, tête qui balance |
| signal | 2 | ramassée, pointes du dos dressées, crinière gonflée, yeux grands ouverts |
| bond | 2 | étirée en l'air (pattes devant / derrière), puis pattes ramenées à l'atterrissage |
| touchee | 1 | recule, tête rejetée en arrière, yeux fermés |
| fuit | 4 | les images de « rode » jouées plus vite |

## L'oiseau de Mitis
- Petit oiseau sombre comme une **corneille miniature** (≈ 7 × 6 px), couleurs de Mitis, **mêmes yeux sable**.
- Perché sur le dos de Mitis ; on le voit souvent **avant** elle (indice).
- Animations : perché (2 : repos, tourne la tête), vol (2 : ailes haut / bas), piqué (1).
- Rôle **selon la difficulté** :
  - **Facile** : les **yeux de Mitis** : s'il voit le héros (assez près, en vue), il crie et Mitis sait où il est,
    même s'il ne fait pas de bruit ; il n'attaque pas.
  - **Moyen** : il **attaque** : piqué en vol, ≈ − 10 vie, une fois, puis il retourne sur Mitis ; il ne repère pas.
  - **Difficile** : **les deux**.
- Une frappe ou une roulade évite son piqué ; frappé, il s'enfuit. Comme Mitis, il **fuit le feu et la torche**.
- Ses chiffres (distance de vue, dégâts) iront dans la fiche des chiffres, avec ceux de Mitis.

## Outil
`art/outils/generer_mitis.py` → `art/export/creatures/mitis/` et `game/assets/sprites/mitis/`
(`--apercu` pour valider). Les formes sont décrites par des ellipses et des traits ; le contour encre est ajouté seul.

## Questions ouvertes
Aucune : aperçu validé le 2026-12-07 (planches écrites ; pas encore dans le jeu).
