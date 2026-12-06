"""Génère les images des jauges de survie et du buisson à baies.

Usage : python3 art/outils/generer_survie.py
Sorties :
  art/export/decors/buisson/buisson_plein.png, buisson_vide.png   (20 × 18, style décor riche)
  art/export/objets/icones/baie.png                               (icône d'inventaire 16 × 16)
  art/export/interface/jauge_vie.png, jauge_faim.png, jauge_soif.png, malade.png   (7 × 7)
  art/export/objets/apercu_survie.png                             (aperçu agrandi)

Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
"""
import math
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
COULEURS = {
    "e": H("2A2620"), "p": H("F9F6EF"), "a": H("F0BE86"), "s": H("E3CD8B"), "c": H("C18845"),
    "k": H("6E4A38"), "b": H("8F6243"), "u": H("3F6663"), "w": H("8FB0A4"), "o": H("2C4B52"),
    "v": H("7E8F55"), "m": H("A7B067"), "f": H("4A5E3C"), "n": H("233026"),
}
VERT_NUIT, VERT_PROFOND, VERT_MOUSSE = H("233026"), H("34472F"), H("4A5E3C")
SAUGE, VERT_TENDRE = H("5D7052"), H("7E8F55")
ABRICOT, CARAMEL, PAPIER, ECORCE = H("F0BE86"), H("C18845"), H("F9F6EF"), H("3B2A22")


def motif(lignes, taille):
    image = Image.new("RGBA", taille)
    largeur = max(len(l) for l in lignes)
    x0, y0 = (taille[0] - largeur) // 2, taille[1] - len(lignes)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def buisson(avec_baies):
    """Buisson rond fait de touffes ; chaque touffe est éclairée en haut à gauche. Puis les grappes de baies."""
    hasard = random.Random(7)
    largeur, hauteur = 20, 18
    touffes = [(10, 7, 5.5), (5, 10, 4.5), (15, 10, 4.5), (10, 12, 5.0), (7, 6, 3.5), (13, 6, 3.5)]
    image = Image.new("RGBA", (largeur, hauteur))
    pixels = {}
    for cx, cy, r in touffes:                       # du fond vers l'avant : chaque touffe recouvre les précédentes
        for y in range(hauteur):
            for x in range(largeur):
                d = math.hypot(x - cx, (y - cy) * 1.15)
                if d <= r + hasard.uniform(-0.4, 0.3):
                    lumiere = ((cx - x) * 0.6 + (cy - y) * 0.8) / r   # > 0 : côté éclairé
                    if lumiere > 0.45:
                        couleur = VERT_TENDRE
                    elif lumiere > -0.05:
                        couleur = SAUGE
                    elif lumiere > -0.55:
                        couleur = VERT_MOUSSE
                    else:
                        couleur = VERT_PROFOND
                    pixels[(x, y)] = couleur
    for (x, y), couleur in pixels.items():
        bord = any(p not in pixels for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
        image.putpixel((x, y), VERT_NUIT if bord else couleur)
    for x in (9, 10):                               # pied du buisson
        image.putpixel((x, hauteur - 1), ECORCE)
    if avec_baies:
        for bx, by in [(6, 9), (12, 7), (15, 11), (8, 13), (11, 11), (4, 12)]:
            for dx, dy, couleur in ((0, 0, ABRICOT), (1, 0, CARAMEL), (0, 1, CARAMEL), (1, 1, CARAMEL)):
                if (bx + dx, by + dy) in pixels:
                    image.putpixel((bx + dx, by + dy), couleur)
            image.putpixel((bx, by), PAPIER if (bx + by) % 3 == 0 else ABRICOT)   # point de lumière
    return image


ICONE_BAIE = [
    ".....ff.....",
    "....fvvf....",
    "..eeefmfee..",
    ".eaapeecapee",
    ".eapaaecaace",
    ".eaaaceaaace",
    "..ecceeacce.",
    "...eeaapee..",
    "....eapaae..",
    "....eaaace..",
    ".....ecce...",
    "......ee....",
]
VIE = [
    ".ee.ee.",
    "eapeace",
    "eaaaace",
    "eaaacce",
    ".eacce.",
    "..ece..",
    "...e...",
]
FAIM = [   # une miche de pain
    "..eee..",
    ".essse.",
    "esspsse",
    "escssce",
    "eccccce",
    ".eeeee.",
    ".......",
]
SOIF = [   # une goutte
    "...e...",
    "..ewe..",
    ".ewuue.",
    "ewuuuoe",
    "euuuuoe",
    ".euooe.",
    "..eee..",
]
MALADE = [   # une petite tête verte qui a la nausée
    ".eeeee.",
    "emmmmme",
    "emememe",
    "emmmmme",
    "eemeeme",
    "emmemme",
    ".eeeee.",
]


def main():
    dossier_buisson = os.path.join(EXPORT, "decors", "buisson")
    os.makedirs(dossier_buisson, exist_ok=True)
    plein, vide = buisson(True), buisson(False)
    plein.save(os.path.join(dossier_buisson, "buisson_plein.png"))
    vide.save(os.path.join(dossier_buisson, "buisson_vide.png"))
    baie = motif(ICONE_BAIE, (16, 16))
    baie.save(os.path.join(EXPORT, "objets", "icones", "baie.png"))
    icones = {"jauge_vie": VIE, "jauge_faim": FAIM, "jauge_soif": SOIF, "malade": MALADE}
    apercu = Image.new("RGBA", (80, 20), H("5D7052"))
    apercu.alpha_composite(plein, (0, 1))
    apercu.alpha_composite(vide, (21, 1))
    apercu.alpha_composite(baie, (42, 2))
    for i, (nom, lignes) in enumerate(icones.items()):
        image = motif(lignes, (7, 7))
        image.save(os.path.join(EXPORT, "interface", f"{nom}.png"))
        apercu.alpha_composite(image, (60 + (i % 2) * 9, 2 + (i // 2) * 9))
    apercu.resize((apercu.width * 8, apercu.height * 8), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_survie.png"))


if __name__ == "__main__":
    main()
