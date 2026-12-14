# Fiche : l'instinct

> **Fiche à refaire (2026-12-14)** : Mitis est retirée. L'instinct est gardé pour les animaux dangereux (loup, ours) : nouvelle fiche à écrire avec le porteur. En attendant, la jauge, le voile, le cœur et le « ! » existent dans le code, mais rien ne fait monter l'instinct.

**Type** : système · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Lié à : docs/fiches/mitis.md

## En une phrase
Une jauge invisible (0 à 100) qui monte quand Mitis est proche, même cachée : le joueur la **ressent**
par l'écran, le son et la vibration, sans jamais voir de chiffre ni de barre.

## Ce qui la fait monter
- **La distance à Mitis**, même cachée : elle commence à monter à une **portée** qui dépend de la difficulté
  (facile **10 cases**, moyen **8**, difficile **6** ; dans `difficulte.json`), et plus Mitis est proche, plus le
  niveau visé est haut.
- Elle monte **plus vite si Mitis a repéré** le héros.
- **Pendant son signal** (juste avant le bond) : d'un coup au **maximum**.
- Elle **redescend doucement** quand on s'éloigne (pas de coupure brutale).
- Elle vit dans l'autoload `EtatJoueur` (`instinct`), comme les autres jauges ; la scène la calcule.

## Signaux
| Niveau | Écran | Héros | Son | Vibration (téléphone) |
|---|---|---|---|---|
| dès qu'elle monte | voile sombre sur les bords, de plus en plus large ; **plus épais du côté de Mitis** | — | les sons de la forêt baissent | — |
| à partir de 50 | les **couleurs pâlissent** un peu | un **« ! »** 1 s au-dessus de lui (une fois) ; immobile, il **tourne la tête** vers elle | **battement de cœur**, de plus en plus fort et rapide | une petite vibration à chaque battement |
| au maximum | le voile **pulse** au rythme du cœur | — | cœur rapide | idem, plus rapide |

- Le « ! » ne revient qu'après que l'instinct est redescendu sous 25 (pas en boucle).
- Vibration : seulement si le réglage « Vibrations » est sur Oui (Paramètres).
- Sons : battement de cœur et ambiance de forêt à trouver en **CC0 / CC-BY** (notés dans `audio/CREDITS.md`) ;
  tant qu'ils n'existent pas, les signaux à l'écran et la vibration suffisent.

## Réglages (`reglages.json`, section `instinct`)
Vitesse de montée, vitesse de montée si repéré, vitesse de descente, largeur max du voile, seuils (50, 25),
rythme du cœur (lent → rapide). La portée est dans `difficulte.json` (`portee_instinct`).

## Essai
Touche de test **F8** : fait venir Mitis 6 cases à droite du héros ; pendant 60 s elle se comporte comme
la nuit (elle rôde, écoute, attaque). (Avant que Mitis soit codée, F8 posait une « Mitis fantôme » immobile.)

## Questions ouvertes
Les sons (cœur, ambiance) attendent des sources libres ; le reste est codé (2026-12-07).
