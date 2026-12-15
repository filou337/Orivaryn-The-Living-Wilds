# Fiche : l'ours

> 2026-12-14 : Mitis a été retirée du jeu ; tout ce qui la concerne dans cette fiche ne s'applique plus.

**Type** : animal dangereux · **Statut** : validée (2026-12-07), révision « plus agressif » validée le même jour · **Étape** : D (2026-12-07)
Liée à : docs/fiches/loup.md (même famille), buisson_baies.md, mitis.md, torche.md, arbre_refuge.md, indices_mitis.md.

## En une phrase
Un ours brun, seul, qui vit au bord de l'eau près des baies ; il ne chasse pas le héros mais défend son coin :
il se dresse, grogne, fait une fausse charge, et ne charge vraiment que si on insiste. On le calme en reculant
en marchant ; le feu et la torche l'arrêtent ; les coups l'énervent.

## Apparence (aperçu : `art/export/personnages/ours/apercu_ours.png`, gros plan `gros_plan_ours.png`)
- ≈ 30 × 20 px de profil (case de 40 × 28), plus grand que le héros ; dressé ≈ 28 px. Massif, **bosse sur les
  épaules**, petites oreilles rondes, large museau **caramel** et grosse truffe, pelage **brun kraft** (dessus plus
  clair bois, ventre et pattes du côté loin écorce sombre), **griffes claires**.
- Animations : marche (6, fiche cycle_marche.md), charge (4), dressé (2 : il regarde, puis renifle le nez levé), grogne (2, gueule ouverte,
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

## Plus agressif (révision du 2026-12-07)
Demandée par le porteur : « pas assez agressif quand je viens dans sa zone ». Son **coin** = le cercle de 5 cases.
| | Facile | Moyen | Difficile |
|---|---|---|---|
| Se dresse à | 6 cases | 8 cases | 8 cases |
| Grogne et fausse charge à | 3 cases | 5 cases | 5 cases |
| Il te fixe | 3 s | 1,5 s | 1 s |
| **Tu entres dans son coin** (il te voit, à 8 cases ou moins) | il grogne 1 s puis charge | il grogne 0,5 s puis charge | il charge sans grogner |
| Après un coup de patte, si tu es encore dans son coin | il rentre | il **recharge** 2 s plus tard (2 coups au plus) | il recharge (3 coups au plus) |
- Dans son coin, reculer en marchant ne suffit plus : il faut **sortir** du coin, ou la **torche / le feu**, ou
  l'**arbre-refuge**, ou la **roulade** pour esquiver.
- Hors de son coin, la séquence d'avant (dressé, grognement, fausse charge, fixe) reste la même, avec les
  distances du tableau.
- Son coup de patte fait **tomber** le héros (voir la fiche impact.md).
- Plus tard (fiche armes) : on pourra le tuer à l'arme pour sa peau et sa viande.
- Dans le jeu : états COIN et REPRISE de `ours.gd` ; valeurs `ours_*` de `difficulte.json`, `recharge_s` et
  `voit_cases` (8) dans reglages.json. Le nombre maximum compte les **charges** (touchées ou manquées), sinon un
  héros qui roule pourrait le faire charger sans fin. Pendant sa charge, l'ours **ne bloque pas** le passage
  (sinon son corps pousserait le héros hors du coin avant le coup).
- Le coin couvre le grand chemin vers le gué : en moyen et difficile, passer par là près de lui le fait charger.
  **Voulu** (décision du 2026-12-07) : un passage dangereux, qu'on contourne par l'herbe au nord ou qu'on passe avec une torche.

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
