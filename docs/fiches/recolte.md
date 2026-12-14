# Fiche : récolte à la main et inventaire

**Type** : système · **Statut** : validée (2026-12-06) · **Étape** : P (ramasser, inventaire minimal)

## En une phrase
Près d'un objet récoltable, une icône apparaît ; un appui sur « Action » le ramasse et le range dans un petit sac
de 8 places, qu'on consulte dans une fenêtre d'inventaire pendant que le jeu continue.

## Ce qu'on récolte (à la main, sans outil)
| Dans le monde | Donne | Quantité | Après la récolte | Repousse |
|---|---|---|---|---|
| Petits cailloux (`c`) | pierre | 1 | disparaissent | oui |
| Brindilles (nouveau, voir plus bas) | bois | 1 | disparaissent | oui |
| Roseaux (`r`) | fibres | 2 | la touffe disparaît | oui |
| Herbes hautes (`h`) | fibres | 1 | la touffe disparaît (et la cachette avec) | oui |
| Bûche à champignons (`&`) | champignon | 2 | la bûche devient une bûche simple | oui |

- **Champignon** : une seule sorte pour l'instant, sans effet. Comestible / toxique sera décidé dans une fiche
  « champignons », avec les jauges.
- **Brindilles** : nouvel élément au sol, petit tas de branches mortes (≈ 10 × 6 px, bois / kraft / écorce).
  Proposition : placées **automatiquement** au pied de certains arbres (1 arbre sur 3 environ), plus une lettre `,`
  pour en placer à la main. Les brindilles dessinées dans le sol (simple décor) restent, mais ne se ramassent pas.
- **Repousse** : délai réglable par objet (`game/data/objets.json`), en jours de jeu ; l'objet ne réapparaît que si le
  héros n'est pas à côté. Proposition de départ : cailloux 2 jours, brindilles 1 jour, fibres 1 jour, champignons 2 jours
  (1 jour de jeu ≈ 20 min réelles).

## Le geste
- **Icône « interagir »** (petite main, papier et encre) au-dessus de l'objet récoltable **le plus proche**, à moins
  d'1 case du héros, devant lui de préférence.
- **Appui court** sur « Action » : **E** au clavier (et **Espace**), **bouton « main »** à droite de l'écran tactile.
- Le héros **se baisse** une fraction de seconde (une image « accroupi », à dessiner), l'objet disparaît,
  un message **« +1 pierre »** flotte au-dessus du héros puis s'efface.
- Si le sac est plein : message **« Sac plein »**, rien n'est ramassé.

## L'inventaire
- **8 places** (2 rangées de 4), **20 objets** au plus par place ; les objets identiques s'empilent.
- Ouvrir / fermer : **I** ou **Tab** au clavier, **bouton « sac »** en haut à droite en tactile.
- **Le jeu continue** pendant que la fenêtre est ouverte (on se déplace encore).
- Chaque case : icône 16 × 16 + quantité. Toucher ou cliquer une case la choisit et affiche son nom ; la survoler à
  la souris l'entoure seulement (contour papier).
- Pour l'instant on ne peut **rien faire** des objets (ni jeter, ni utiliser) : ça viendra avec les jauges et la fabrication.
- Le contenu vit dans `EtatJoueur` (indépendant des scènes), comme prévu.

## Données (hors du code)
`game/data/objets.json` : pour chaque objet, son nom affiché, son icône, sa pile maximale ;
pour chaque source (caillou, brindilles…), ce qu'elle donne, combien, et son délai de repousse.
`reglages.json` : nombre de places du sac.

## Images à faire
Icônes 16 × 16 (pierre, bois, fibres, champignon), brindilles au sol, icône « main », bouton « sac »,
fenêtre d'inventaire (style papier, contour encre), image « accroupi » du héros (jour et nuit, 3 directions).

## Questions ouvertes
Aucune : propositions validées le 2026-12-06.

> Mise à jour 2026-12-07 : la récolte est désormais progressive (tenir Action) : voir docs/fiches/recolte_progressive.md.
