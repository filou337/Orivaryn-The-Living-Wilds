# Fiche : les chiffres de Mitis et de son oiseau

> **Fiche retirée le 2026-12-14** : Mitis (et ses indices) ne fait plus partie du jeu (nouvelle tournure, voir docs/vision.md). Gardée pour mémoire ; le code, les images et les sons ont été supprimés.

**Type** : créature (réglages) · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Concept : docs/fiches/mitis.md · Apparence : docs/fiches/mitis_apparence.md · Instinct : docs/fiches/instinct.md

Tous ces chiffres iront dans `game/data/reglages.json` (section `mitis`), sauf ceux qui changent avec
la difficulté (`game/data/difficulte.json`) : on les équilibre sans toucher au code. 1 case = 16 px.

## Ouïe (elle repère le héros au bruit)
| Le héros… | Elle l'entend à |
|---|---|
| est immobile | 1 case |
| marche (ou roule) | 3 cases |
| court ou dashe | 7 cases |
| récolte (cueillir, couper, casser) | 4 cases |

## Déplacements
| | |
|---|---|
| Rôde | 20 px/s (le héros marche à 56) |
| S'approche d'un bruit, en silence | 45 px/s (on peut s'éloigner en marchant) |
| Fuit | 110 px/s (plus vite que la course, 96) |
| Perd la trace | elle va là où elle a entendu le bruit, cherche **8 s**, puis repart rôder |

## Attaque surprise
| | |
|---|---|
| Déclenche le signal | quand le héros est à **3 cases** ou moins (et qu'elle l'a repéré) |
| Durée du signal | **0,5 s** (l'instinct est au maximum) |
| Bond | **3 cases en 0,25 s**, vers là où était le héros **au début du signal** (on peut s'écarter) |
| Dégâts (selon la difficulté) | facile **30**, moyen **40**, difficile **55** ; le héros est projeté d'**1 case** |

## Après une attaque
| | |
|---|---|
| Touché ou esquivée (roulade) | elle s'enfuit et revient dans **40 à 60 s** |
| Frappée pendant le signal | elle crie, s'enfuit et revient dans **3 à 5 min** |

## Lumière
- Feu allumé (changé le 2026-12-07) : en entrant dans sa lumière (2 à 4 cases selon le bois), elle **recule 3 à 5 s**,
  une fois par poursuite, puis elle peut revenir et attaquer. Le feu ne protège plus, il fait gagner du temps.
- Poursuite : **30 / 45 / 60 s** au plus selon la difficulté, puis elle renonce (ignore le héros **20 s**).
  Elle contourne les obstacles et traverse l'eau.
- Torche allumée : elle reste à **3 cases** au moins, tourne autour sans bondir (quand la torche existera).
- Le jour : elle reste dans sa cachette (le fourré le plus sombre de la zone) et ne sort presque pas.

## L'oiseau de Mitis
| | |
|---|---|
| Vue (facile, difficile) | **5 cases**, s'il n'est pas caché dans les herbes hautes : il crie, Mitis sait où est le héros |
| Piqué (moyen, difficile) | **− 10 vie**, déclenché à **4 cases** quand Mitis approche, au plus **une fois toutes les 20 s** |
| Lumière | comme Mitis : fuit le feu et la torche |

## Questions ouvertes
Aucune : chiffres validés le 2026-12-07 et écrits dans les réglages (pas encore utilisés par le code).
