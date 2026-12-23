# Protocole de test — prototype (build n°2)

But (critère de passage du prototype, `perimetre.md`) : **boire, manger et survivre une nuit est agréable
pendant 5 minutes** pour 3 personnes extérieures.

## Avant la séance
- **PC** : `builds/linux/clairseve.sh`. **Téléphone** : copier `builds/android/clairseve_debug.apk` sur le téléphone,
  l'ouvrir, autoriser « installer des applis inconnues » quand Android le demande.
- Partie neuve pour chaque testeur : au menu principal, **Nouvelle partie** (toucher deux fois s'il y a une sauvegarde), puis la difficulté (ou **F9** au PC, en jeu).
- Préparer un papier pour noter. Ne pas expliquer le jeu : dire seulement « tu es seul dans la forêt, essaie de survivre ».

## Pendant (5 à 10 min) — on regarde, on n'aide pas
Noter ce que le testeur fait **sans qu'on le lui dise** :
1. Trouve-t-il comment se déplacer, courir, ouvrir le sac ?
2. Remarque-t-il les jauges ? Comprend-il qu'il faut boire (bord de la rivière) et manger (buissons à baies) ?
3. Ramasse-t-il du bois et pense-t-il à allumer un feu (3 bois) ?
4. La partie commence **2 minutes avant le soir** : a-t-il bu, mangé et allumé un feu avant la nuit ?
   Comment vit-il la nuit (5 min) ? (Au PC, maintenir **T** accélère le temps.)
5. S'il meurt : retrouve-t-il son baluchon ?

6. Quitte-t-il le chemin ? Vers quoi ? Trouve-t-il l'entrée de la grotte ?

Vers 1, 3 et 5 minutes, demander seulement : « **en un mot, comment tu te sens ?** » (curieux, perdu, ennuyé…). Noter
l'heure et le lieu : après la partie, on ne se souvient plus que de la fin.

N'aider qu'au bout de 2 minutes de blocage, et noter **où** il était bloqué.

## Après — 6 questions
1. Qu'as-tu le plus aimé ? Le moins ?
2. Tu avais envie de continuer ? (oui / un peu / non)
3. Qu'est-ce qui n'était pas clair ?
4. Le héros allait-il trop vite, trop lentement ? La caméra te gênait-elle ?
5. (Téléphone) Les boutons sont-ils bien placés, assez grands ? Le texte est-il lisible ?
6. Qu'est-ce qui t'a donné envie de quitter le chemin ? As-tu été déçu quelque part ?

## À noter soi-même
- Temps de démarrage sur le téléphone, saccades éventuelles, bugs (avec ce qui s'est passé juste avant).
- **Sauvegarde sur téléphone** (pas encore vérifiée) : allumer un feu, fermer complètement l'appli, la rouvrir :
  la partie reprend-elle au feu ? Puis **Menu principal** (Paramètres) → **Nouvelle partie** : repart-on de zéro ?
- **Paramètres** : le jeu se met-il bien en pause ? Le mode gaucher et la taille des boutons sont-ils utiles ?

## Le GIF (semaine 4)
Au PC, enregistrer 10 à 20 s : allumer le feu à la tombée de la nuit (halo qui apparaît). Outil simple :
Peek ou OBS puis conversion en GIF.

## Ensuite
Me donner les notes telles quelles : on trie ensemble ce qui se corrige tout de suite, et le reste va dans `plus-tard.md`.
