"""Génère les stalagmites de la Gueule (fiche docs/fiches/gueule.md) : une petite (1 case) et une grande (1 case au
sol, 2 de haut).

Usage : python3 art/outils/generer_grotte.py
Sorties : art/export/decors/grotte/stalagmite_petite.png, stalagmite_grande.png
          et apercu_stalagmites.png (agrandi ×6, sur le sol de la grotte, avec le héros pour l'échelle)

Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
Principe : un cône de pierre un peu tordu, posé au sol. Chaque colonne a un ton selon son côté par rapport à la
lumière (en haut à gauche) : pierre claire, gris, taupe, pierre sombre ; des bourrelets horizontaux (le calcaire qui
coule) ; contour encre.
"""
import math
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "grotte")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PIERRE_SOMBRE, TAUPE, GRIS, PIERRE_CLAIRE = H("2A2620"), H("4A4640"), H("6A645A"), H("8A8378"), H("B3AC9E")
TONS = [PIERRE_CLAIRE, GRIS, TAUPE, PIERRE_SOMBRE]

# nom : (largeur, hauteur de l'image, demi-largeur à la base, hauteur du cône, graine)
STALAGMITES = {
    "stalagmite_petite": (16, 20, 5.0, 17, 4),
    "stalagmite_grande": (16, 34, 6.5, 31, 9),
}


def dessiner(largeur, hauteur, demi_base, haut, graine):
    hasard = random.Random(graine)
    image = Image.new("RGBA", (largeur, hauteur), (0, 0, 0, 0))
    cx = largeur / 2 - 0.5
    penche = hasard.uniform(-1.2, 1.2)   # la pointe n'est pas tout à fait au-dessus du centre
    bourrelets = [hasard.randint(3, haut - 4) for _ in range(haut // 6)]
    for y in range(hauteur):
        t = (hauteur - 1 - y) / haut          # 0 au sol, 1 à la pointe
        if t > 1.0:
            continue
        demi = demi_base * (1.0 - t) ** 0.8 + 0.6
        if (hauteur - 1 - y) in bourrelets:
            demi += 0.7                       # un bourrelet : un peu plus large
        centre = cx + penche * t
        for x in range(largeur):
            d = (x - centre) / demi
            if abs(d) > 1.0:
                continue
            # côté gauche éclairé, côté droit dans l'ombre ; le bas plus sombre (près du sol)
            ton = (d + 1.0) / 2.0 * 3.0 + (0.6 if t < 0.12 else 0.0)
            if (hauteur - 1 - y) in bourrelets and d < 0.3:
                ton -= 0.8                    # le dessus du bourrelet attrape la lumière
            image.putpixel((x, y), TONS[max(0, min(3, int(ton)))])
    # contour encre autour de la forme
    pixels = image.load()
    bord = []
    for y in range(hauteur):
        for x in range(largeur):
            if pixels[x, y][3] == 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < largeur and 0 <= ny < hauteur) or pixels[nx, ny][3] == 0:
                    bord.append((x, y))
                    break
    for x, y in bord:
        if y < hauteur - 1:                   # pas sur la ligne du sol : la base reste posée
            pixels[x, y] = ENCRE
    return image


def main():
    os.makedirs(SORTIE, exist_ok=True)
    images = {}
    for nom, (l, h, demi, haut, graine) in STALAGMITES.items():
        images[nom] = dessiner(l, h, demi, haut, graine)
        images[nom].save(os.path.join(SORTIE, nom + ".png"))
    # Aperçu : sur un sol taupe, à côté du héros (s'il est là), agrandi ×6.
    apercu = Image.new("RGBA", (64, 40), H("6A645A"))
    heros = os.path.join(RACINE, "game", "assets", "sprites", "heros", "jour", "heros_repos_bas.png")
    if os.path.exists(heros):
        h = Image.open(heros).convert("RGBA")
        apercu.alpha_composite(h.crop((0, 0, 16, h.height)), (4, 40 - h.height - 2))
    apercu.alpha_composite(images["stalagmite_petite"], (24, 40 - 20 - 2))
    apercu.alpha_composite(images["stalagmite_grande"], (42, 40 - 34 - 2))
    apercu.resize((64 * 6, 40 * 6), Image.NEAREST).save(os.path.join(SORTIE, "apercu_stalagmites.png"))


if __name__ == "__main__":
    main()
