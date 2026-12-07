# Fiche : l'ours

**Type** : animal dangereux · **Statut** : validée (2026-12-07) · **Étape** : D (2026-12-07)
Liée à : docs/fiches/loup.md (même famille), buisson_baies.md, mitis.md, torche.md, arbre_refuge.md, indices_mitis.md.

## En une phrase
Un ours brun, seul, qui vit au bord de l'eau près des baies ; il ne chasse pas le héros mais défend son coin :
il se dresse, grogne, fait une fausse charge, et ne charge vraiment que si on insiste. On le calme en reculant
en marchant ; le feu et la torche l'arrêtent ; les coups l'énervent.

## Apparence (aperçu : `art/export/personnages/ours/apercu_ours.png`, gros plan `gros_plan_ours.png`)
- ≈ 30 × 20 px de profil (case de 40 × 28), plus grand que le héros ; dressé ≈ 28 px. Massif, **bosse sur les
  épaules**, petites oreilles rondes, large museau **caramel** et grosse truffe, pelage **brun kraft** (dessus plus
  clair bois, ventre et pattes du côté loin écorce sombre), **griffes claires**.
- Animations : marche (4), charge (4), dressé (2 : il regarde, puis renifle le nez levé), grogne (2, gueule ouverte,
  crocs), coup de patte (3), mange (2), pêche (2), dort (1). Outil : `art/outils/generer_ours.py`.

## Où et quand
- Nouvelle lettre **« U »** = son coin, au bord de la rivière, près d'un buisson à baies. Un seul ours.
- **Jour** (aube, jour, crépuscule) : il va et vient sur un cercle de **5 cases** autour de son coin, lentement
  (18 px/s, plus lent que la marche du héros) : il **mange** à un buisson à baies (≈ 6 s ; le buisson est **vidé**
  et repousse comme après une cueillette, 1 jour), **pêche** au bord de l'eau (≈ 6 s), se repose.
- **Nuit** : il **dort** dans son coin. On peut passer à côté sans le réveiller ; il se réveille si on **court** à
  moins de 3 cases ou si on le frappe.
- Il **bloque le passage** (gros animal, collision).

## Face au héros
| Moment | Ce qui se passe |
|---|---|
| Héros à ≤ 6 cases | Il **se dresse** et le regarde (renifle) |
| ≤ 3 cases | Il **grogne** et fait une **fausse charge** (2 cases, s'arrête devant), puis le **fixe 3 s** |
| Pendant ces 3 s, le héros **s'éloigne en marchant** | Il ne charge pas ; au-delà de 6 cases, il se remet à quatre pattes et retourne à ses affaires |
| Le héros **court**, **reste**, **avance** ou le **frappe** | **Vraie charge** (130 px/s, 3 s au plus) |
- Il **prévient dans toutes les difficultés** (dressé, grognement, fausse charge).
- **Coup de patte** : **25 de vie** (facile 15, difficile 35), le héros est **projeté** de 2 cases, vibration.
  Puis il se retourne et **repart dans son coin** (il ignore le héros 20 s).
- **La roulade** esquive la charge.
- **Frapper** ne le fait pas fuir : il **s'énerve** et charge tout de suite (même endormi, il se réveille et charge).

## Se protéger
- **Reculer en marchant** (voir le tableau). Courir déclenche la charge.
- **Feu allumé ou torche** : il s'arrête à **3 cases** (hors du halo), grogne, puis repart dans son coin après
  **10 s**.
- **Arbre-refuge** : il ne grimpe pas ; il **secoue l'arbre** 3 s (l'arbre tremble), puis repart.

## Indice de Mitis
- Si Mitis est à moins de **10 cases** : il se **dresse tourné vers elle**, **grogne** 2 s dans sa direction (il
  montre où elle est), puis **s'en va** du côté opposé ; il revient à son coin 60 s plus tard. Il ne la combat pas.

## Traces
- **Grosses empreintes** (une large pelote et 5 orteils) sur les chemins, toutes les 2 cases ; elles s'effacent en
  1 jour.
- **Griffures** : 3 traits clairs sur le tronc de **2 ou 3 arbres** à moins de 5 cases de son coin (dès le début).
- **Buissons à baies vidés** là où il a mangé.

## Réglages
- `game/data/reglages.json`, section « ours » : dresse_cases 6, fausse_charge_cases 3, fixe_s 3, calme_cases 6,
  vitesse_marche 18, vitesse_charge 130, charge_max_s 3, projection_cases 2, ignore_apres_coup_s 20,
  distance_feu_cases 3, attente_feu_s 10, secoue_s 3, mitis_cases 10, retour_mitis_s 60, cercle_cases 5,
  reveil_cases 3, mange_s 6, peche_s 6, empreinte_tous_les_cases 2, arbres_griffes 3.
- `game/data/difficulte.json` : degats_ours (15 / 25 / 35).
- L'ours n'est pas sauvegardé (recréé à son coin) ; les buissons vidés, si (comme une cueillette).

## Dans le jeu (2026-12-07)
- `game/scripts/faune/ours.gd` (classe `Ours`) ; lettre « U » dans `zone.gd` et `zone_test.txt` (au sud, entre le
  chemin et la rivière, avec un buisson à baies ajouté à côté) ; empreintes : `traces.gd` (sorte « ours ») ;
  griffures : `Arbre.griffer()` (sur l'image du tronc : elles partent avec lui si on le coupe) ; buisson mangé :
  `Recoltable.vider()`.
- Pendant qu'il fixe le héros : s'éloigner d'au moins 1 case de plus en 3 s le laisse encore patienter ; avancer de
  plus de 6 px, courir ou rester déclenche la charge.
- Une charge manquée le fait aussi rentrer (il ignore le héros 20 s).

## Questions ouvertes
Aucune.
