"""Génère les planches du moineau (style du héros : aplats, contour encre), de profil, tourné vers la droite.

Usage : python3 art/outils/generer_oiseau.py
Sorties : art/export/personnages/oiseau/<male|femelle>/oiseau_<animation>.png (cases de 10 × 10) et apercu_oiseau.png

Chaque image est dessinée « à la main » : une lettre = une couleur, '.' = transparent.
  e encre (contour, œil)   c dos (caramel)   k raies des ailes (kraft)   s ventre (sable)   n bec (taupe)
  g calotte    j joue    b bavette   — ces trois-là changent entre le mâle et la femelle (voir PLUMAGES)
Pour retoucher une image, modifie ses lignes puis relance.
Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
"""
import os

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "oiseau")
CASE = 10

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, CARAMEL, KRAFT, SABLE, TAUPE, PAPIER = H("2A2620"), H("C18845"), H("6E4A38"), H("E3CD8B"), H("6A645A"), H("F9F6EF")
COMMUNES = {"e": ENCRE, "c": CARAMEL, "k": KRAFT, "s": SABLE, "n": TAUPE}
PLUMAGES = {
    "male": {"g": TAUPE, "j": PAPIER, "b": ENCRE},
    "femelle": {"g": KRAFT, "j": SABLE, "b": SABLE},
}

IMAGES = {
    "repos": [
        [
            "....eee.",
            "...eggge",
            "e..ejegn",
            "ee.ecbbe",
            "ecckkcse",
            ".eccccse",
            "..eeeee.",
            "...e.e..",
        ],
        [   # la tête se lève : le bec monte d'un pixel
            "....eee.",
            "...egggn",
            "e..ejege",
            "ee.ecbbe",
            "ecckkcse",
            ".eccccse",
            "..eeeee.",
            "...e.e..",
        ],
    ],
    "picore": [
        [
            "....eee.",
            "...eggge",
            "e..ejegn",
            "ee.ecbbe",
            "ecckkcse",
            ".eccccse",
            "..eeeee.",
            "...e.e..",
        ],
        [   # la tête plonge, le bec touche le sol
            "........",
            "........",
            "e.......",
            "ee.eeee.",
            "ecckkcge",
            ".ecccege",
            "..eesjbe",
            "...e.een",
        ],
    ],
    "sautille": [
        [   # pattes repliées (le jeu soulève l'oiseau de 2 ou 3 pixels)
            "....eee.",
            "...eggge",
            "e..ejegn",
            "ee.ecbbe",
            "ecckkcse",
            ".eccccse",
            "..eeeee.",
            "........",
        ],
    ],
    "vol": [
        [   # ailes hautes
            "..ee.....",
            "..ekce...",
            "...ekce..",
            "eeeccceee",
            "ecccccjen",
            ".essssbe.",
            "..eeeee..",
        ],
        [   # ailes basses
            ".........",
            ".........",
            "......ee.",
            "eeeeeegge",
            "ecccccjen",
            ".ecskksbe",
            "..ekke...",
            "...ee....",
        ],
    ],
}


def dessiner(lignes, plumage):
    couleurs = dict(COMMUNES, **PLUMAGES[plumage])
    image = Image.new("RGBA", (CASE, CASE))
    largeur = max(len(l) for l in lignes)
    x0, y0 = (CASE - largeur) // 2, CASE - len(lignes)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), couleurs[c])
    return image


def main():
    nombre = sum(len(i) for i in IMAGES.values())
    apercu = Image.new("RGBA", (CASE * nombre, CASE * 2), H("5D7052"))
    for rang, plumage in enumerate(PLUMAGES):
        dossier = os.path.join(SORTIE, plumage)
        os.makedirs(dossier, exist_ok=True)
        colonne = 0
        for nom, images in IMAGES.items():
            planche = Image.new("RGBA", (CASE * len(images), CASE))
            for i, lignes in enumerate(images):
                image = dessiner(lignes, plumage)
                planche.paste(image, (CASE * i, 0))
                apercu.alpha_composite(image, (CASE * colonne, CASE * rang))
                colonne += 1
            planche.save(os.path.join(dossier, f"oiseau_{nom}.png"))
    apercu.resize((apercu.width * 10, apercu.height * 10), Image.NEAREST).save(os.path.join(SORTIE, "apercu_oiseau.png"))


if __name__ == "__main__":
    main()
