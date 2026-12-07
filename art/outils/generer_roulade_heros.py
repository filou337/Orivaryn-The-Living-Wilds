"""Génère la roulade du héros : 6 images par direction (bas, haut, cote), jour et nuit, cases de 16 × 18.

Usage : python3 art/outils/generer_roulade_heros.py            (écrit les planches)
        python3 art/outils/generer_roulade_heros.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties :
  art/export/personnages/heros/<jour|nuit>/heros_roulade_<bas|haut|cote>.png   (copiées dans game/assets/sprites/heros/)
  art/export/personnages/heros/apercu_roulade.png
Fiche : docs/fiches/roulade.md

Images 1 et 6 : la pose « ramasser » (il se baisse / se relève), lue dans les planches heros_ramasse_*.png.
Images 2 à 5 : le héros roulé en boule. La boule est un disque coupé en parts de couleur (cheveux, dos de la veste,
chemise, pantalon, chaussures) qui tourne d'un quart de tour à chaque image. Contour encre, lumière en haut à gauche.
"""
import math
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(RACINE, "art", "export", "personnages", "heros")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "heros")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, KRAFT, GRIS, PAPIER, ABRICOT = H("2A2620"), H("6E4A38"), H("8A8378"), H("F9F6EF"), H("F0BE86")
CHEVEUX = {"jour": ENCRE, "nuit": KRAFT}
LARGEUR, HAUTEUR = 16, 18
RAYON = 5.2
CENTRE = (7.5, 11.5)   # la boule pose sur le sol (bas de la case)


def parts(variante):
    """Les parts de la boule, en degrés (0 = en haut, sens des aiguilles d'une montre) : (début, fin, couleur)."""
    return [
        (0, 100, CHEVEUX[variante]),   # le dessus de la tête
        (100, 125, ABRICOT),           # la nuque
        (125, 215, GRIS),              # le dos de la veste
        (215, 300, KRAFT),             # le pantalon
        (300, 360, ENCRE),             # les chaussures
    ]


def couleur_part(angle, variante):
    angle %= 360
    for debut, fin, couleur in parts(variante):
        if debut <= angle < fin:
            return couleur
    return ENCRE


def boule(rotation, variante, profil):
    """La boule tournée de `rotation` degrés. De profil : on voit le disque de côté (il tourne comme une roue).
    De face / dos : on voit la boule de face ; les parts défilent de haut en bas."""
    image = Image.new("RGBA", (LARGEUR, HAUTEUR))
    plein = {}
    for y in range(HAUTEUR):
        for x in range(LARGEUR):
            dx, dy = x - CENTRE[0], y - CENTRE[1]
            if math.hypot(dx, dy) > RAYON:
                continue
            if profil:
                angle = math.degrees(math.atan2(dx, -dy)) - rotation
            else:
                # Vue de face : la hauteur du point sur la boule donne l'angle autour de l'axe horizontal
                # (le haut de la boule = 0°, le bas = 180° : on voit toujours deux ou trois parts à la fois).
                angle = (dy / RAYON) * 90 + 90 - rotation
            couleur = couleur_part(angle, variante)
            # Lumière en haut à gauche : un pixel plus clair sur les parts claires, plus sombre en bas à droite.
            if dx + dy < -4.5 and couleur in (GRIS, ABRICOT):
                couleur = PAPIER
            plein[(x, y)] = couleur
    for (x, y), couleur in plein.items():
        bord = any(p not in plein for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
        image.putpixel((x, y), ENCRE if bord else couleur)
    return image


def planche(images):
    resultat = Image.new("RGBA", (LARGEUR * len(images), HAUTEUR))
    for i, image in enumerate(images):
        resultat.alpha_composite(image, (i * LARGEUR, 0))
    return resultat


def main():
    seulement_apercu = "--apercu" in sys.argv
    toutes = {}
    for variante in ("jour", "nuit"):
        dossier = os.path.join(SOURCE, variante)
        for direction in ("bas", "haut", "cote"):
            accroupi = Image.open(os.path.join(dossier, f"heros_ramasse_{direction}.png")).convert("RGBA")
            profil = direction == "cote"
            # De dos (haut), il roule en s'éloignant : la boule tourne dans l'autre sens.
            sens = -1 if direction == "haut" else 1
            images = [accroupi] + [boule(sens * 90 * i, variante, profil) for i in range(4)] + [accroupi]
            resultat = planche(images)
            toutes[(variante, direction)] = resultat
            if not seulement_apercu:
                chemin = os.path.join(dossier, f"heros_roulade_{direction}.png")
                resultat.save(chemin)
                os.makedirs(os.path.join(JEU, variante), exist_ok=True)
                shutil.copy(chemin, os.path.join(JEU, variante, f"heros_roulade_{direction}.png"))
    apercu = Image.new("RGBA", (16 * 6, 20 * 6), H("5D7052"))
    for i, cle in enumerate(sorted(toutes, key=lambda c: (c[0] != "jour", c[1]))):
        apercu.alpha_composite(toutes[cle], (0, i * 20 + 1))
    apercu.resize((apercu.width * 6, apercu.height * 6), Image.NEAREST).save(os.path.join(SOURCE, "apercu_roulade.png"))


if __name__ == "__main__":
    main()
