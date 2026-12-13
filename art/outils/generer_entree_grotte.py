"""Génère l'entrée de la Gueule, côté surface : un amas rocheux de 3 × 2 cases, moussu, avec une ouverture sombre
en bas au milieu (fiche docs/fiches/passage_grotte.md).

Usage : python3 art/outils/generer_entree_grotte.py
Sorties : art/export/decors/grotte/entree_grotte.png (48 × 40) et apercu_entree_grotte.png (agrandi, avec le héros),
          copiée dans game/assets/sprites/decors/grotte/.

Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
Principe : le rocher est dessiné comme les gros rochers (generer_rochers.py : facettes éclairées d'en haut à gauche,
mousse sur le dessus), en plus grand ; puis on creuse l'ouverture : une arche d'encre, bleu nuit sur les bords,
avec quelques pierres claires sur le seuil.
"""
import math
import os
import shutil

from PIL import Image

import generer_rochers as R

SORTIE = os.path.join(R.RACINE, "art", "export", "decors", "grotte")
JEU = os.path.join(R.RACINE, "game", "assets", "sprites", "decors", "grotte")
LARGEUR, HAUTEUR = 48, 40
# L'ouverture : centrée en bas (la case du milieu, x 16 à 31) ; 12 px de large, 14 de haut.
OUVERTURE_CX, OUVERTURE_L, OUVERTURE_H = 23.5, 12, 14


def dans_ouverture(x, y):
    """Une arche : un rectangle surmonté d'un demi-cercle, posée sur le sol (dernière ligne)."""
    demi = OUVERTURE_L / 2
    bas = HAUTEUR - 1
    haut_droit = bas - (OUVERTURE_H - demi)
    if abs(x - OUVERTURE_CX) > demi:
        return False
    if y >= haut_droit:
        return y <= bas
    return math.hypot(x - OUVERTURE_CX, (y - haut_droit) * 1.1) <= demi


def dessiner():
    image = R.dessiner("entree", (LARGEUR, HAUTEUR), 22.5, 17.5, 9, 5, False, 21)
    # Pas de lichen sable : deux points clairs près de l'ouverture ressembleraient aux yeux de Mitis.
    for x in range(LARGEUR):
        for y in range(HAUTEUR):
            if image.getpixel((x, y)) == R.SABLE:
                image.putpixel((x, y), R.GRIS)
    # Le bas du rocher doit toucher le sol sur toute la largeur de l'ouverture : on comble sous l'arche.
    for x in range(LARGEUR):
        for y in range(HAUTEUR):
            if dans_ouverture(x, y):
                demi = OUVERTURE_L / 2
                bord = abs(x - OUVERTURE_CX) > demi - 1.5
                profond = y > HAUTEUR - OUVERTURE_H + 4 and not bord
                couleur = R.ENCRE if profond else R.BLEU_NUIT
                if y == HAUTEUR - 1 and (x * 7) % 5 == 0:
                    couleur = R.PIERRE_SOMBRE                  # petites pierres sur le seuil
                image.putpixel((x, y), couleur)
    # Contour de l'arche : pierre sombre à gauche (dans l'ombre), pierre claire à droite (la lumière vient d'en
    # haut à gauche : elle éclaire le bord droit de l'ouverture, tourné vers elle).
    for x in range(LARGEUR):
        for y in range(HAUTEUR - 1):
            if dans_ouverture(x, y):
                continue
            voisins = [(x + 1, y), (x - 1, y), (x, y + 1)]
            if any(0 <= a < LARGEUR and 0 <= b < HAUTEUR and dans_ouverture(a, b) for a, b in voisins):
                if image.getpixel((x, y))[3] > 0:
                    image.putpixel((x, y), R.PIERRE_CLAIRE if x > OUVERTURE_CX else R.PIERRE_SOMBRE)
    return image


def main():
    os.makedirs(SORTIE, exist_ok=True)
    os.makedirs(JEU, exist_ok=True)
    image = dessiner()
    chemin = os.path.join(SORTIE, "entree_grotte.png")
    image.save(chemin)
    shutil.copy(chemin, os.path.join(JEU, "entree_grotte.png"))
    apercu = Image.new("RGBA", (76, 48), R.H("7E8F55"))
    apercu.alpha_composite(image, (4, 4))
    heros = Image.open(os.path.join(R.RACINE, "art/export/personnages/heros/jour/heros_repos_haut.png")).convert("RGBA")
    apercu.alpha_composite(heros, (56, 28))
    apercu.resize((apercu.width * 6, apercu.height * 6), Image.NEAREST).save(os.path.join(SORTIE, "apercu_entree_grotte.png"))


if __name__ == "__main__":
    main()
