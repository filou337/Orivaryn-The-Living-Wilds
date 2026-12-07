"""Génère la frappe du héros : 3 images par direction (lever le bâton, frapper, revenir), jour et nuit, cases 16 × 18.

Usage : python3 art/outils/generer_frappe_heros.py            (écrit les planches)
        python3 art/outils/generer_frappe_heros.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : art/export/personnages/heros/<jour|nuit>/heros_frappe_<bas|haut|cote>.png (copiées dans le jeu),
          art/export/personnages/heros/apercu_frappe.png
Fiche : docs/fiches/frappe.md

On part de la pose de repos (heros_repos_<direction>.png) et on y dessine le bâton : un trait bois de la main
jusqu'au bout, avec un bout plus sombre et la main (abricot) qui le tient. Chaque image = (main, bout du bâton).
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(RACINE, "art", "export", "personnages", "heros")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "heros")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, BOIS, ECORCE, ABRICOT = H("2A2620"), H("8F6243"), H("3B2A22"), H("F0BE86")

# Pour chaque direction, 3 images : (main x, main y), (bout x, bout y). Le héros de profil regarde à droite.
POSES = {
    "cote": [((12, 11), (14, 3)),    # lève le bâton, devant l'épaule
             ((12, 11), (15, 8)),    # frappe : bâton tendu devant
             ((12, 12), (15, 15))],  # revient : bâton vers le bas, devant
    "bas":  [((13, 11), (14, 3)),    # lève le bâton au-dessus de l'épaule droite
             ((12, 12), (8, 16)),    # frappe : bâton qui descend devant lui, vers nous
             ((13, 12), (15, 16))],  # revient
    "haut": [((12, 11), (13, 3)),    # lève le bâton
             ((11, 9), (8, 1)),      # frappe : bâton qui part devant lui (vers le haut de l'écran)
             ((12, 11), (14, 6))],   # revient
}


def trait(image, a, b):
    """Le bâton : trait bois de a à b, le bout plus sombre, un contour encre là où il touche le vide
    (pour qu'on le voie bien), et la main abricot en a."""
    (x0, y0), (x1, y1) = a, b
    n = max(abs(x1 - x0), abs(y1 - y0))
    points = []
    for i in range(n + 1):
        points.append((round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)))
    for x, y in points:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if 0 <= q[0] < 16 and 0 <= q[1] < 18 and q not in points and image.getpixel(q)[3] == 0:
                image.putpixel(q, ENCRE)
    for i, (x, y) in enumerate(points):
        if 0 <= x < 16 and 0 <= y < 18:
            image.putpixel((x, y), ECORCE if i == n else BOIS)
    image.putpixel(a, ABRICOT)


def main():
    apercu_cases = {}
    for variante in ("jour", "nuit"):
        dossier = os.path.join(SOURCE, variante)
        for direction, poses in POSES.items():
            repos = Image.open(os.path.join(dossier, f"heros_repos_{direction}.png")).convert("RGBA")
            planche = Image.new("RGBA", (16 * len(poses), 18))
            for i, (main, bout) in enumerate(poses):
                case = repos.crop((0, 0, 16, 18))
                trait(case, main, bout)
                planche.alpha_composite(case, (i * 16, 0))
            if variante == "jour":
                apercu_cases[direction] = planche
            if "--apercu" not in sys.argv:
                chemin = os.path.join(dossier, f"heros_frappe_{direction}.png")
                planche.save(chemin)
                os.makedirs(os.path.join(JEU, variante), exist_ok=True)
                shutil.copy(chemin, os.path.join(JEU, variante, f"heros_frappe_{direction}.png"))
    apercu = Image.new("RGBA", (16 * 3 + 4, 20 * 3), H("5D7052"))
    for y, direction in enumerate(("bas", "cote", "haut")):
        apercu.alpha_composite(apercu_cases[direction], (2, y * 20 + 1))
    apercu.resize((apercu.width * 8, apercu.height * 8), Image.NEAREST).save(os.path.join(SOURCE, "apercu_frappe.png"))


if __name__ == "__main__":
    main()
