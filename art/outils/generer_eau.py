"""Génère les éléments de la rivière : roseaux (4 images de vent), nénuphars, rocher dans l'eau (2 images de remous).

Usage : python3 art/outils/generer_eau.py
Sorties : art/export/decors/eau/*.png et apercu_eau.png

L'eau elle-même (profondeur, berges, courant) est calculée par le jeu (game/scripts/monde/sol.gd et riviere.gd).
Attention : relancer ÉCRASE les PNG, y compris les retouches à la main.
"""
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "eau")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, SABLE, CARAMEL, KRAFT = H("2A2620"), H("F9F6EF"), H("E3CD8B"), H("C18845"), H("6E4A38")
VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE, VERT_LUMIERE = H("34472F"), H("4A5E3C"), H("5D7052"), H("7E8F55"), H("A7B067")
PIERRE_SOMBRE, TAUPE, GRIS, PIERRE_CLAIRE = H("4A4640"), H("6A645A"), H("8A8378"), H("B3AC9E")
EAU_PROFONDE, EAU, EAU_CLAIRE, ECUME = H("1F3340"), H("2C4B52"), H("3F6663"), H("8FB0A4")
MAUVE = H("8E6F8C")


def roseaux():
    """Touffe de roseaux 16 × 24, 4 images : les tiges penchent de 0, 1, 0, -1 pixel en haut.
    Tiges fines et hautes, feuilles en lame, quelques massettes brunes."""
    hasard = random.Random(3)
    tiges = []   # (x, hauteur, couleur haute, massette ?)
    for x in (1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14):
        hauteur = hasard.randint(12, 22)
        tiges.append((x, hauteur, hasard.choice([VERT_TENDRE, SAUGE, VERT_LUMIERE]), hasard.random() < 0.4))
    bande = Image.new("RGBA", (16 * 4, 24))
    for n, penche in enumerate([0, 1, 0, -1]):
        image = Image.new("RGBA", (16, 24))
        for x, hauteur, haut_couleur, massette in tiges:
            for k in range(hauteur):
                y = 23 - k
                dx = penche if k > hauteur * 0.6 else 0
                couleur = VERT_PROFOND if k < hauteur * 0.3 else (VERT_MOUSSE if k < hauteur * 0.55 else haut_couleur)
                image.putpixel((x + dx, y), couleur)
            if massette:
                for k in range(3):
                    image.putpixel((x + penche, 23 - hauteur + 1 + k), KRAFT if k else CARAMEL)
        # Feuilles en lame, à la base, qui s'écartent.
        for x0, sens, longueur in ((6, -1, 11), (9, 1, 12), (4, -1, 8), (11, 1, 8), (7, 1, 6)):
            for k in range(longueur):
                x, y = x0 + sens * (k // 2), 23 - k
                if 0 <= x < 16:
                    image.putpixel((x, y), VERT_PROFOND if k < 3 else (SAUGE if k < longueur - 2 else VERT_TENDRE))
        bande.paste(image, (n * 16, 0))
    return bande


def nenuphar(fleur):
    """Feuille ronde flottante (8 × 8) avec son encoche ; parfois une fleur mauve et papier."""
    image = Image.new("RGBA", (8, 8))
    for y in range(8):
        for x in range(8):
            dx, dy = (x - 3.5) / 3.5, (y - 4.0) / 2.6
            if dx * dx + dy * dy <= 1.0 and not (x in (5, 6) and y in (3, 4)):  # encoche
                couleur = VERT_TENDRE if dy < -0.2 and dx < 0.2 else SAUGE
                if dy > 0.55:
                    couleur = VERT_MOUSSE                    # bord ombré
                image.putpixel((x, y), couleur)
    if fleur:
        for x, y, c in ((2, 2, PAPIER), (3, 1, MAUVE), (4, 2, MAUVE), (3, 2, SABLE), (2, 3, MAUVE)):
            image.putpixel((x, y), c)
    return image


def rocher_eau():
    """Pierre qui dépasse de l'eau (16 × 16) et anneau de remous, 2 images."""
    bande = Image.new("RGBA", (32, 16))
    forme = ["...aab....", "..abbbbc..", ".abbbbccd.", "abbbcccdde", "dccccddde."]
    couleurs = {"a": PIERRE_CLAIRE, "b": GRIS, "c": TAUPE, "d": PIERRE_SOMBRE, "e": ENCRE}
    for n in range(2):
        image = Image.new("RGBA", (16, 16))
        # Remous : un anneau d'écume, plus large sur la 2e image.
        rx, ry = (7, 2) if n == 0 else (7, 3)
        for x in range(16):
            for y in range(8, 16):
                dx, dy = (x - 7.5) / rx, (y - 12.5) / ry
                if 0.75 < dx * dx + dy * dy <= 1.1 and (x + y + n) % 3:
                    image.putpixel((x, y), ECUME)
        for y, ligne in enumerate(forme):
            for x, c in enumerate(ligne):
                if c != ".":
                    image.putpixel((3 + x, 8 + y), couleurs[c])
        # Ligne d'eau au pied de la pierre.
        for x in range(4, 13):
            image.putpixel((x, 13), EAU_CLAIRE if x % 2 else ECUME)
        bande.paste(image, (n * 16, 0))
    return bande


def main():
    os.makedirs(SORTIE, exist_ok=True)
    elements = {
        "roseaux": roseaux(),
        "nenuphar_1": nenuphar(False),
        "nenuphar_2": nenuphar(True),
        "rocher_eau": rocher_eau(),
    }
    for nom, image in elements.items():
        image.save(os.path.join(SORTIE, f"{nom}.png"))
    apercu = Image.new("RGBA", (96, 32), EAU)
    for x in range(0, 24):
        for y in range(32):
            apercu.putpixel((x, y), SAUGE)
    apercu.alpha_composite(elements["roseaux"].crop((0, 0, 16, 24)), (4, 6))
    apercu.alpha_composite(elements["nenuphar_1"], (34, 8))
    apercu.alpha_composite(elements["nenuphar_2"], (44, 18))
    apercu.alpha_composite(elements["rocher_eau"].crop((0, 0, 16, 16)), (60, 10))
    apercu.alpha_composite(elements["rocher_eau"].crop((16, 0, 32, 16)), (76, 10))
    apercu.resize((96 * 6, 32 * 6), Image.NEAREST).save(os.path.join(SORTIE, "apercu_eau.png"))


if __name__ == "__main__":
    main()
