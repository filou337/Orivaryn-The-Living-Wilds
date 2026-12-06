"""Génère les planches du lapin (style du héros : aplats, contour encre), de profil, tourné vers la droite.

Usage : python3 art/outils/generer_lapin.py
Sorties : art/export/personnages/lapin/<pelage>/lapin_<animation>.png (cases de 16 × 16) et apercu_lapin.png

Chaque pose est construite avec des formes simples : un corps ovale, une tête ronde, deux oreilles (traits),
des pattes ; le contour encre est ajouté automatiquement tout autour. Puis : ventre sable, queue papier,
œil encre, nez et intérieur de l'oreille abricot.
Pour changer une pose, modifie ses chiffres dans POSES puis relance.
Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
"""
import math
import os

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "lapin")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, SABLE, PAPIER, ABRICOT = H("2A2620"), H("E3CD8B"), H("F9F6EF"), H("F0BE86")
PELAGES = {"taupe": H("6A645A"), "caramel": H("C18845")}

# Une pose :
#   corps : (centre x, centre y, rayon x, rayon y)      tete : (centre x, centre y, rayon)
#   oreilles : [(départ, bout)] — l'oreille de devant a l'intérieur abricot
#   pattes : [(x, y, largeur, hauteur)]                  queue : (x, y)
#   (l'œil et le nez sont placés automatiquement : l'œil dans la tête, le nez au bout du museau ;
#    "nez_haut": True remonte le nez d'un pixel)
# Le sol est en y = 15 (dernière ligne de la case).
POSES = {
    "repos": [
        {"corps": (6.5, 11.5, 4.6, 2.9), "tete": (11.0, 9.0, 2.5), "oreilles": [((10, 7), (9, 4)), ((11, 7), (11, 4))],
         "pattes": [(10, 12, 2, 2)], "queue": (2, 10)},
        {"corps": (6.5, 11.5, 4.6, 2.9), "tete": (11.0, 9.0, 2.5), "oreilles": [((10, 7), (9, 4)), ((11, 7), (11, 4))],
         "pattes": [(10, 12, 2, 2)], "queue": (2, 10), "nez_haut": True},
    ],
    "broute": [
        {"corps": (6.5, 11.5, 4.6, 2.9), "tete": (11.5, 11.5, 2.4), "oreilles": [((10, 10), (8, 6)), ((11, 10), (10, 5))],
         "pattes": [(10, 12, 2, 2)], "queue": (2, 10)},
        {"corps": (6.5, 11.5, 4.6, 2.9), "tete": (11.5, 11.8, 2.4), "oreilles": [((10, 10), (8, 6)), ((11, 10), (10, 5))],
         "pattes": [(10, 12, 2, 2)], "queue": (2, 10)},
    ],
    "alerte": [
        {"corps": (7.0, 11.0, 3.0, 3.6), "tete": (9.0, 6.5, 2.4), "oreilles": [((8, 5), (7, 2)), ((9, 5), (9, 1))],
         "pattes": [(8, 13, 3, 1)], "queue": (4, 12)},
    ],
    "bond": [
        {"corps": (6.5, 12.0, 4.4, 2.6), "tete": (10.8, 10.5, 2.4), "oreilles": [((10, 9), (7, 6)), ((11, 9), (8, 5))],
         "pattes": [(10, 13, 2, 1)], "queue": (2, 11)},
        {"corps": (7.3, 9.5, 5.2, 2.2), "tete": (12.2, 8.5, 2.3), "oreilles": [((11, 7), (8, 5)), ((12, 7), (9, 4))],
         "pattes": [(1, 11, 2, 1), (13, 10, 2, 1)], "queue": (2, 8)},
        {"corps": (6.5, 10.5, 4.8, 2.6), "tete": (11.5, 11.0, 2.4), "oreilles": [((11, 9), (8, 6)), ((12, 9), (9, 5))],
         "pattes": [(12, 13, 2, 1), (1, 9, 2, 1)], "queue": (2, 8)},
    ],
}


def dessiner(pose, pelage):
    fourrure = set()
    cx, cy, rx, ry = pose["corps"]
    tx, ty, tr = pose["tete"]
    for y in range(16):
        for x in range(16):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                fourrure.add((x, y))
            if (x - tx) ** 2 + (y - ty) ** 2 <= tr * tr:
                fourrure.add((x, y))
    oreilles = []
    for (x0, y0), (x1, y1) in pose["oreilles"]:
        pixels = []
        pas = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(pas + 1):
            p = (round(x0 + (x1 - x0) * i / pas), round(y0 + (y1 - y0) * i / pas))
            pixels.append(p)
            fourrure.add(p)
        oreilles.append(pixels)
    for x, y, l, h in pose["pattes"]:
        for dx in range(l):
            for dy in range(h):
                fourrure.add((x + dx, y + dy))
    fourrure = {(x, y) for x, y in fourrure if 0 <= x < 16 and 0 <= y < 15}

    image = Image.new("RGBA", (16, 16))
    # Contour : tout pixel vide qui touche la fourrure (y compris en diagonale pour un trait plein).
    for y in range(16):
        for x in range(16):
            if (x, y) in fourrure:
                continue
            if any((x + dx, y + dy) in fourrure for dx in (-1, 0, 1) for dy in (-1, 0, 1) if abs(dx) + abs(dy) == 1):
                image.putpixel((x, y), ENCRE)
    for x, y in fourrure:
        couleur = PELAGES[pelage]
        if y > cy + ry * 0.35 and ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0 and x > cx - rx * 0.6:
            couleur = SABLE                              # ventre
        image.putpixel((x, y), couleur)
    for p in oreilles[-1][1:-1]:
        image.putpixel(p, ABRICOT)                       # intérieur de l'oreille de devant
    qx, qy = pose["queue"]
    for p in ((qx, qy), (qx, qy + 1), (qx + 1, qy)):
        if p in fourrure:
            image.putpixel(p, PAPIER)
    oeil = (round(tx + tr * 0.4), math.floor(ty))
    image.putpixel(oeil, ENCRE)
    ligne_nez = math.floor(ty) + (0 if pose.get("nez_haut") else 1)   # nez_haut : le nez frémit
    bout = max(x for x, y in fourrure if y == ligne_nez and (x - tx) ** 2 + (y - ty) ** 2 <= tr * tr)
    image.putpixel((bout, ligne_nez), ABRICOT)
    return image


def main():
    nombre = sum(len(p) for p in POSES.values())
    apercu = Image.new("RGBA", (16 * nombre, 16 * 2), H("5D7052"))
    for rang, pelage in enumerate(PELAGES):
        dossier = os.path.join(SORTIE, pelage)
        os.makedirs(dossier, exist_ok=True)
        colonne = 0
        for nom, images in POSES.items():
            planche = Image.new("RGBA", (16 * len(images), 16))
            for i, pose in enumerate(images):
                image = dessiner(pose, pelage)
                planche.paste(image, (16 * i, 0))
                apercu.alpha_composite(image, (16 * colonne, 16 * rang))
                colonne += 1
            planche.save(os.path.join(dossier, f"lapin_{nom}.png"))
    heros = Image.open(os.path.join(RACINE, "art/export/personnages/heros/jour/heros_repos_cote.png")).convert("RGBA").crop((0, 0, 16, 16))
    apercu = apercu.crop((0, 0, apercu.width, apercu.height))
    grand = Image.new("RGBA", (apercu.width + 20, apercu.height), H("5D7052"))
    grand.paste(apercu, (0, 0))
    grand.alpha_composite(heros, (apercu.width + 2, 16))
    grand.resize((grand.width * 7, grand.height * 7), Image.NEAREST).save(os.path.join(SORTIE, "apercu_lapin.png"))


if __name__ == "__main__":
    main()
