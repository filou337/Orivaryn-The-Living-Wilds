# Checklist de production — Orivaryn · Hushwild

Tout ce qui doit être fait jusqu'au Play Store. On coche au fur et à mesure.

**Étape** où l'élément doit exister au plus tard :
`P` prototype · `D` démo itch.io · `V1` version PC complète · `PS` Play Store
❓ = à décider (voir la fin du document).

Règle : dans le prototype, tout est en **formes simples** (carrés de couleur). Le pixel art final arrive à la démo.

---

## 1. Héros

Chaque animation existe en 4 directions (bas, haut, côté ; le côté gauche est retourné par le jeu)
et en 2 versions de cheveux (`jour/` encre, `nuit/` brun kraft).

- [x] `P` Repos (respiration)
- [x] `P` Marche
- [x] `D` Course (marche + course)
- [ ] `D` Roulade (esquive)
- [ ] `D` Frappe (une attaque)
- [x] `D` Récolter : cueillir / ramasser
- [ ] `D` Récolter : couper (hache), casser (pioche)
- [x] `D` Boire, manger
- [ ] `D` Tenir la torche (marche + repos avec torche)
- [ ] `D` Grimper à l'arbre-refuge, rester perché, redescendre
- [ ] `D` Touché (dégât), mort
- [ ] `D` Allumer le feu de camp, s'asseoir près du feu (la pose « assis » existe déjà)
- [ ] `V1` Dormir au feu de camp (passer la nuit)
- [ ] `V1` Fabriquer (animation courte)
- [ ] `V1` Animations de joie / ambiance : bâillement, regarder autour (réutiliser la mascotte)

## 2. Créatures dangereuses

Des animaux de la forêt (grizzly, sanglier / phacochère…) et des créatures plus étranges, pas forcément
réelles, qui **craignent la lumière**. Combien d'espèces dans la V1 : ❓ (voir la fin du document).

**La créature cachée (signature du jeu, craint la lumière)**
- [ ] `D` Concept : apparence, habitat, ce qu'elle cherche
- [ ] `D` Indices avant qu'elle se montre : buissons qui bougent, yeux dans le noir, traces au sol, silence des oiseaux
- [ ] `D` Animations : cachée, rôde, soupçonne (s'arrête, écoute), traque, attaque surprise, touchée, fuit, perd la trace
- [ ] `D` Version simple : rôder → attaque surprise si on s'approche trop → fuir la lumière
- [ ] `V1` Version complète (mises à jour 1.0.x) : soupçonner, traquer, perdre la trace
- [ ] `D` Réactions aux parades : frappée avant l'attaque, esquivée par roulade, bloquée par l'arbre-refuge
- [ ] `D` Fuit la lumière (torche, feu, lanterne)
- [ ] `D` Sons : bruissements, souffle, cri d'attaque
- [ ] `V1` Ne repère pas le héros caché dans les herbes hautes, sauf s'il l'avait déjà vu

**Animaux dangereux (chaque espèce : concept, ~6 animations, comportement, sons)**
- [ ] `V1` Sanglier (Bois-Noir) : charge en ligne droite, on l'esquive par une roulade
- Grizzly et autres créatures étranges : mise à jour après la V1 (voir `plus-tard.md`)

## 3. Faune et habitants (non dangereux)

- [ ] `V1` Lapins, cerfs : fuient quand le héros approche
- [ ] `V1` Oiseaux qui s'envolent (et qui se taisent quand une créature approche : indice d'instinct)
- [ ] `V1` Papillons, lucioles la nuit, poissons
- [ ] `V1` Personnages secondaires (recolorations du héros) : survivant, marchand
- [ ] `V1` Chasse (lapin, cerf) et pêche

## 4. Décors (tilesets 16 × 16, vue 3/4)

**Surface : forêt de lisière**
- [x] `P` Herbe, terre, chemin (formes simples)
- [ ] `D` Herbe (2–3 variantes), terre, chemin, transitions entre eux
- [ ] `D` Rivière / étang : eau animée, berges, gué ou pierres de passage
- [ ] `D` Falaises et dénivelés vus en 3/4 (bords, angles, escaliers naturels)
- [ ] `D` Entrée de grotte
- [ ] `D` **La Lisière** : clairière, rivière claire, ruines effondrées, baies
- [ ] `V1` **Le Bois-Noir** : forêt dense et sombre même le jour, brouillard, champignons
- [ ] `V1` **Le Marais des Brumes** : eau non potable, sol qui ralentit, roseaux, arbre géant

**Ruines anciennes**
- [ ] `D` Dalles, murets écroulés, colonnes, débris
- [ ] `V1` Statues, inscriptions des « veilleurs », autel / mécanisme de progression
- [ ] `V1` Intérieur de ruine (sol, murs, porte)

**Grottes**
- [ ] `D` Sol, murs, bords, entrée vue de l'intérieur
- [ ] `D` Obscurité (le décor n'est visible qu'à la lumière)
- [ ] `D` Stalagmites, flaques, eau souterraine
- [ ] `V1` Cristaux lumineux, champignons de grotte, passages étroits
- [ ] `V1` Variantes pour 3 grottes / intérieurs

**Éléments animés**
- [ ] `D` Eau, feu de camp, herbes hautes qui bougent au passage
- [ ] `V1` Feuilles qui tombent, lucioles, poussière dans les grottes

## 5. Arbres et végétation

- [x] `P` Arbre (forme simple), buisson à baies
- [ ] `D` Arbre feuillu (2 tailles), conifère, arbre mort
- [ ] `D` **Arbre-refuge** (on peut y grimper) : reconnaissable sans être trop évident
- [ ] `D` Souche (arbre coupé), jeune pousse, arbre qui repousse
- [x] `D` Buisson à baies : plein, vide, qui repousse
- [ ] `D` Herbes hautes : cachette (efficace seulement si la créature n'a pas déjà vu le héros)
- [ ] `D` Buissons, fougères, fleurs, champignons, roseaux au bord de l'eau
- [ ] `V1` Lianes, racines, arbres géants près des ruines

## 6. Matières premières (ressources)

- [x] `P` Eau (rivière)
- [x] `P` Baies
- [x] `P` Bois (branches au sol, puis arbre coupé à la hache)
- [x] `D` Pierre (rochers, cailloux au sol)
- [ ] `D` Silex (pour le feu et les outils)
- [ ] `D` Fibres : herbes et branches souples de saule (osier) → cordes, bandages, paniers, sacs
- [ ] `D` Écorce de bouleau (allume-feu, récoltée sans abattre l'arbre)
- [ ] `D` Champignons comestibles et champignons toxiques (à apprendre à reconnaître)
- [ ] `V1` Résine de pin (torches qui durent plus longtemps)
- [ ] `D` Pommes de pin (tombent au pied des pins ; petit combustible)
- [ ] `V1` Ressource rare de grotte (×3, une par grotte) : **ouvre la zone suivante**
- [ ] `V1` Viande (chasse), poisson (pêche)
- [ ] `V1` Eau du marais (non potable : à faire bouillir)

Pour chaque ressource : sprite dans le monde + icône d'inventaire 16 × 16 + entrée dans `game/data/objets.json`.

## 7. Objets fabriqués (10 à 15 recettes en V1)

- [x] `P` Feu de camp (point de réapparition)
- [ ] `D` Gourde (transporter de l'eau)
- [ ] `D` Torche (lumière, éloigne les créatures, s'use)
- [ ] `D` Hache (couper le bois)
- [ ] `D` Bâton / lance (la frappe)
- [ ] `V1` Pioche (casser la pierre, accès à la ressource rare)
- [ ] `V1` Corde (fibres)
- [ ] `V1` Bandage (soigne la vie)
- [ ] `V1` Repas cuits au feu : baies cuites, champignons grillés, viande, poisson (rassasient plus)
- [ ] `V1` Canne à pêche, piège ou arc simple pour la chasse
- [ ] `V1` Eau bouillie (marmite ou gourde chauffée au feu)
- [ ] `V1` Lanterne (lumière durable)
- [ ] `V1` Sacs successifs : l'inventaire s'agrandit
- [ ] `V1` 2 à 4 objets liés à la progression (clés, offrandes aux ruines ❓)

Pour chaque objet : icône 16 × 16, sprite tenu en main si besoin, recette dans `game/data/recettes.json`.

## 8. Systèmes de jeu (code)

**Prototype**
- [x] `P` Déplacement 4 directions, clavier + joystick tactile
- [x] `P` Collisions, caméra qui suit, tri par Y (passer devant / derrière)
- [x] `P` Interagir (un seul bouton contextuel)
- [x] `P` Ramasser, inventaire minimal
- [x] `P` Jauges vie, faim, soif qui baissent
- [x] `P` Boire, manger
- [x] `P` Feu de camp, mort, réapparition
- [x] `P` Cycle jour / nuit simple

**Démo**
- [ ] `D` Fabrication (recettes lues depuis les données)
- [ ] `D` Outils : hache, pioche ; récolte selon l'outil
- [ ] `D` Cheveux du héros qui changent avec le jour et la nuit
- [ ] `D` Lumière : torche, feu, obscurité des grottes
- [ ] `D` Passage surface ↔ grotte (changement de scène, l'état du joueur suit)
- [ ] `D` IA de la créature (machine à états)
- [ ] `D` Instinct : jauge invisible + signaux (bord d'écran, battement, son, vibration)
- [ ] `D` Frappe, roulade (invulnérable pendant la roulade), grimper à l'arbre-refuge
- [x] `D` Mort selon la difficulté : objets gardés / laissés sur place / perdus, sac à récupérer
- [ ] `D` Malus temporaire qui s'estompe
- [ ] `D` Sauvegarde et chargement (+ sauvegarde auto quand le téléphone interrompt) — fait : au feu et à la mort ; reste : quand le téléphone interrompt
- [ ] `D` Menu principal, pause, choix de la difficulté

**V1**
- [ ] `V1` Progression : ressource rare → nouvelle zone
- [ ] `V1` Repousse des ressources (arbres, buissons)
- [ ] `V1` Carte et boussole
- [ ] `V1` Fin du jeu, générique
- [ ] `V1` Options : volume, vibration, taille de l'interface, commandes — fait (menu Paramètres) sauf le volume
- [ ] `V1` Équilibrage dans les fichiers de données

## 9. Interface

- [x] `P` Jauges vie / faim / soif (formes simples)
- [ ] `D` Jauges finales en pixel art
- [ ] `D` Inventaire, fenêtre de fabrication
- [x] `D` Icône « interagir » au-dessus des objets
- [x] `D` Message de ramassage (« +3 baies »)
- [ ] `D` Indicateur de malus actif
- [ ] `D` Écran de mort, écran de chargement
- [ ] `D` Menu principal (titre Orivaryn · Hushwild), menu pause
- [ ] `D` Police pixel (licence OFL)
- [ ] `PS` Joystick et boutons tactiles finaux, tailles adaptées aux téléphones
- [ ] `V1` Panneaux / inscriptions lisibles (textes des ruines)

## 10. Effets visuels

- [ ] `D` Instinct : bord d'écran qui s'assombrit, pulsation
- [ ] `D` Halo de la torche et du feu, nuit teintée
- [ ] `D` Particules : feu, éclaboussures, poussière de roulade, feuilles
- [ ] `D` Impact de frappe, flash quand on est touché
- [x] `D` Sac d'objets au sol après la mort
- [ ] `V1` Transitions (fondu entre zones)
- [ ] `V1` Météo : pluie, brouillard (le brouillard réduit la vue : l'instinct compte encore plus)

## 11. Audio (CC0 / CC-BY, tout noté dans `audio/CREDITS.md`)

- [ ] `D` Ambiances : forêt de jour, forêt de nuit, grotte
- [ ] `D` Musique calme d'exploration
- [ ] `D` Instinct : battement de cœur, tension qui monte
- [ ] `D` Créature : bruissements, souffle, cri
- [ ] `D` Pas (herbe, pierre), récolte, coupe, cueillette
- [x] `D` Boire, manger, fabriquer, feu qui crépite
- [ ] `D` Frappe, roulade, dégât, mort
- [ ] `D` Interface : clic, ouvrir l'inventaire, objet fabriqué
- [ ] `V1` Musique du menu, musique de fin

## 12. Monde, niveaux et histoire

- [x] `P` Une petite zone de test : rivière, buissons, arbres, un feu
- [ ] `D` Zone 1 : la Lisière (tutoriel discret : boire, manger, fabriquer)
- [ ] `D` Grotte 1 : **la Gueule**, sombre, torche indispensable
- [ ] `V1` Zone 2 : le Bois-Noir ; intérieur 2 : **le Sanctuaire des Veilleurs**
- [ ] `V1` Zone 3 : le Marais des Brumes ; grotte 3 : **les Racines** (la fin)
- [ ] `V1` Secrets (coins cachés, objets bonus)
- [ ] `V1` Histoire des veilleurs : inscriptions dans les ruines, révélation de la fin
- [ ] `V1` Placement de toutes les ressources, équilibrage du parcours (1 à 2 h)

## 13. Production et publication

- [ ] `P` Vérifier le nom Orivaryn / Hushwild (INPI, EUIPO, Steam, itch.io)
- [ ] `P` Build PC et build Android dès la semaine 2
- [ ] `D` Page itch.io : texte, captures, GIF ; build web
- [ ] `D` Liste des futurs testeurs Android (12 minimum)
- [ ] `V1` Bande-annonce courte, captures finales
- [ ] `PS` Icône de l'application, visuels Play Store
- [ ] `PS` Compte Play Console (25 $), vérification d'identité
- [ ] `PS` Politique de confidentialité, formulaire de sécurité des données, questionnaire IARC
- [ ] `PS` Test fermé : 12 testeurs pendant 14 jours
- [ ] `PS` Tests sur 3 téléphones différents, performances
- [ ] `PS` Publication

---

## Questions ouvertes (❓)

Aucune pour l'instant.

## Décisions déjà prises

Marche + course · faune non dangereuse et personnages secondaires en V1 · ressources qui repoussent ·
herbes hautes = cachette si la créature ne l'a pas vu · champignons toxiques · torche qui s'use ·
dormir au feu de camp · carte et boussole · inventaire qui s'agrandit · météo en V1 · chasse et pêche ·
sanglier en V1, grizzly après · zones : Lisière → Bois-Noir → Marais des Brumes ·
identifiant Android `com.orivaryn.hushwild` (validé le 2026-12-06, définitif une fois publié).
