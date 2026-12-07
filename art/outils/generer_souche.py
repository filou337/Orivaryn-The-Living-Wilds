"""Génère les souches (une par espèce et taille, tirées du bas des troncs) et la jeune pousse.

Usage : python3 art/outils/generer_souche.py            (écrit les images)
        python3 art/outils/generer_souche.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/decors/arbres/<espece>_<taille>_souche.png   le bas du tronc, coupé net (dessus clair, cernes)
  art/export/decors/arbres/pousse.png                     la jeune pousse sur la souche, 9 × 10
  art/export/decors/apercu_souche.png                     aperçu agrandi
Fiche : docs/fiches/hache.md
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export", "decors")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "decors", "arbres")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
C = {"e": H("2A2620"), "s": H("E3CD8B"), "c": H("C18845"), "k": H("6E4A38"), "m": H("7E8F55"),
     "v": H("A7B067"), "f": H("5D7052")}
ESPECES = ("chene", "bouleau", "pin", "saule")
HAUTEUR = {"grand": 7, "petit": 5}   # lignes du bas du tronc gardées

POUSSE = [
    "...v.....",
    "..vmv.v..",
    "...m.vmv.",
    ".v.m..m..",
    "vmvm.m...",
    ".m.mm....",
    "....m....",
    "....k....",
]


def souche(tronc, hauteur):
    """Le bas du tronc (ses colonnes pleines), et dessus la coupe : un ovale sable cerné de caramel."""
    bas = tronc.crop((0, tronc.height - hauteur, tronc.width, tronc.height))
    colonnes = [x for x in range(bas.width) if bas.getpixel((x, 0))[3] > 128]
    g, d = min(colonnes), max(colonnes)
    image = Image.new("RGBA", (tronc.width, hauteur + 2))
    image.alpha_composite(bas, (0, 2))
    # La coupe : 3 lignes (contour encre, intérieur sable avec un cerne caramel au milieu).
    for x in range(g, d + 1):
        image.putpixel((x, 0), C["e"] if x in (g, d) else (0, 0, 0, 0))
        image.putpixel((x, 1), C["e"] if x in (g, d) else C["s"])
        image.putpixel((x, 2), C["e"] if x in (g, d) else C["c"])
    for x in range(g + 1, d):
        image.putpixel((x, 0), C["e"])
    milieu = (g + d) // 2
    image.putpixel((milieu, 1), C["c"])
    return image


def main():
    ecrire = "--apercu" not in sys.argv
    images = {}
    for espece in ESPECES:
        for taille in HAUTEUR:
            tronc = Image.open(os.path.join(JEU, f"{espece}_{taille}_tronc.png")).convert("RGBA")
            images[f"{espece}_{taille}_souche"] = souche(tronc, HAUTEUR[taille])
    pousse = Image.new("RGBA", (9, 8))
    for y, ligne in enumerate(POUSSE):
        for x, c in enumerate(ligne):
            if c != ".":
                pousse.putpixel((x, y), C[c])
    images["pousse"] = pousse
    if ecrire:
        os.makedirs(os.path.join(EXPORT, "arbres"), exist_ok=True)
        for nom, image in images.items():
            chemin = os.path.join(EXPORT, "arbres", nom + ".png")
            image.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, nom + ".png"))
    apercu(images)


def apercu(images):
    planche = Image.new("RGBA", (8 * 52 + 4, 60), H("5D7052"))
    for i, espece in enumerate(ESPECES):
        for j, taille in enumerate(HAUTEUR):
            im = images[f"{espece}_{taille}_souche"]
            x = 4 + (i * 2 + j) * 52
            tronc = Image.open(os.path.join(JEU, f"{espece}_{taille}_tronc.png")).convert("RGBA")
            planche.alpha_composite(im, (x, 22 - im.height))
            # La souche avec la pousse (plus bas), comme dans le jeu.
            planche.alpha_composite(im, (x, 52 - im.height))
            planche.alpha_composite(images["pousse"], (x + im.width // 2 - 4, 52 - im.height - 6))
    planche.resize((planche.width * 4, planche.height * 4), Image.NEAREST).save(os.path.join(EXPORT, "apercu_souche.png"))


if __name__ == "__main__":
    main()
