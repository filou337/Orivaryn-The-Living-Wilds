"""Génère les rochers de la Lisière : cailloux, rochers moyens, gros rocher, affleurement de silex.

Usage : python3 art/outils/generer_rochers.py
Sorties : art/export/decors/rochers/*.png et apercu_rochers.png (agrandi, avec le héros pour l'échelle)

Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
Principe : une forme irrégulière découpée en facettes ; chaque facette a un ton selon son orientation
par rapport à la lumière (en haut à gauche). Puis mousse, lichens et fissures.
"""
import math
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "rochers")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, SABLE, BLEU_NUIT = H("2A2620"), H("F9F6EF"), H("E3CD8B"), H("2E3A55")
PIERRE_SOMBRE, TAUPE, GRIS, PIERRE_CLAIRE = H("4A4640"), H("6A645A"), H("8A8378"), H("B3AC9E")
VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE = H("34472F"), H("4A5E3C"), H("5D7052"), H("7E8F55")
PIERRE = [PIERRE_SOMBRE, TAUPE, GRIS, PIERRE_CLAIRE]
MOUSSE = [VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE]
LUMIERE = (-0.6, -0.8)

# nom : (taille de l'image, demi-largeur, demi-hauteur, facettes, mousse, silex, graine)
ROCHERS = {
    "rocher_moyen_1": ((16, 16), 7.0, 5.5, 6, 2, False, 3),
    "rocher_moyen_2": ((16, 16), 6.5, 6.0, 5, 1, False, 11),
    "gros_rocher": ((32, 32), 14.5, 12.0, 8, 4, False, 5),
    "silex": ((16, 16), 6.5, 5.0, 6, 0, True, 8),
}


def forme(largeur, hauteur, rx, ry, graine):
    """Pixels du rocher : ellipse irrégulière posée au sol (bas aplati), centrée en bas de l'image."""
    hasard = random.Random(graine)
    p1, p2 = hasard.random() * 6, hasard.random() * 6
    cx, cy = largeur / 2 - 0.5, hauteur - 1 - ry * 0.85
    pixels = {}
    for y in range(hauteur):
        for x in range(largeur):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            angle = math.atan2(dy, dx)
            rayon = 1 + 0.10 * math.sin(3 * angle + p1) + 0.07 * math.sin(5 * angle + p2)
            if dy > 0.75:
                continue                                    # base aplatie
            if math.hypot(dx, dy) <= rayon:
                pixels[(x, y)] = (dx, dy, angle)
    return pixels, (cx, cy)


def dessiner(nom, taille, rx, ry, facettes, nb_mousse, silex, graine):
    largeur, hauteur = taille
    hasard = random.Random(graine)
    pixels, (cx, cy) = forme(largeur, hauteur, rx, ry, graine)
    decalage = hasard.random() * math.tau
    image = Image.new("RGBA", taille)
    # Taches de mousse : sur le dessus, côté lumière.
    mousses = [(cx + hasard.uniform(-0.6, 0.3) * rx, cy + hasard.uniform(-1.0, -0.55) * ry, hasard.uniform(2.2, 3.8) * rx / 7)
               for _ in range(nb_mousse)]
    # Éclats de silex : sur la face avant.
    eclats = [(cx + hasard.uniform(-0.5, 0.5) * rx, cy + hasard.uniform(-0.2, 0.4) * ry) for _ in range(3)] if silex else []
    for (x, y), (dx, dy, angle) in pixels.items():
        distance = math.hypot(dx, dy)
        if distance < 0.42 and dy < 0.1:
            # Plateau du dessus : il reçoit la lumière.
            niveau = 3 if dx < 0.15 else 2
        else:
            # Facette : son orientation décide de son ton.
            numero = math.floor((angle + decalage) / math.tau * facettes)
            milieu = (numero + 0.5) / facettes * math.tau - decalage
            eclairage = math.cos(milieu) * LUMIERE[0] + math.sin(milieu) * LUMIERE[1]
            niveau = 1 + round(eclairage * 1.2)
            if dy > 0.35:
                niveau -= 1                                 # le bas est dans l'ombre
        couleur = PIERRE[max(0, min(3, niveau))]
        for mx, my, mr in mousses:
            if math.hypot(x - mx, (y - my) * 1.4) < mr + hasard.uniform(-0.6, 0.6):
                m = 2 + (1 if x < mx and y < my else 0) - (1 if y > my + 1 else 0)
                couleur = MOUSSE[max(0, min(3, m))]
        for ex, ey in eclats:
            if abs(x - ex) + abs(y - ey) * 1.5 < 2.2:
                couleur = BLEU_NUIT if (x + y) % 3 else ENCRE      # éclat de silex
                if x < ex and y < ey:
                    couleur = PAPIER                                # reflet brillant
        if couleur in (GRIS, TAUPE) and hasard.random() < 0.015:
            couleur = SABLE if dy < 0 else PIERRE_SOMBRE           # lichen / petit creux
        voisins = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        if any(p not in pixels for p in voisins):
            couleur = ENCRE if dy > 0.2 else PIERRE_SOMBRE         # contour (plus sombre au contact du sol)
        image.putpixel((x, y), couleur)
    # Fissure : une petite ligne sombre sur la face avant des gros rochers.
    if largeur >= 32:
        x, y = int(cx + rx * 0.2), int(cy - ry * 0.1)
        for _ in range(7):
            if (x, y) in pixels:
                image.putpixel((x, y), PIERRE_SOMBRE)
            x += hasard.choice([0, 1])
            y += 1
    return image


def cailloux():
    """Trois petits cailloux dessinés à la main (motifs de quelques pixels)."""
    motifs = [
        ["..ab.", ".abbc", "dccce"],
        [".ab.", "abbc", "dcce"],
        [".a.", "abc", "dce"],
    ]
    couleurs = {"a": PIERRE_CLAIRE, "b": GRIS, "c": TAUPE, "d": PIERRE_SOMBRE, "e": ENCRE}
    images = []
    for motif in motifs:
        image = Image.new("RGBA", (8, 8))
        largeur = len(motif[0])
        x0, y0 = (8 - largeur) // 2, 8 - len(motif)
        for y, ligne in enumerate(motif):
            for x, c in enumerate(ligne):
                if c != ".":
                    image.putpixel((x0 + x, y0 + y), couleurs[c])
        images.append(image)
    return images


def main():
    os.makedirs(SORTIE, exist_ok=True)
    apercu = Image.new("RGBA", (120, 44), H("5D7052"))
    x = 4
    for nom, (taille, rx, ry, facettes, mousse, silex, graine) in ROCHERS.items():
        image = dessiner(nom, taille, rx, ry, facettes, mousse, silex, graine)
        image.save(os.path.join(SORTIE, f"{nom}.png"))
        apercu.alpha_composite(image, (x, 38 - taille[1]))
        x += taille[0] + 4
    for i, image in enumerate(cailloux(), start=1):
        image.save(os.path.join(SORTIE, f"caillou_{i}.png"))
        apercu.alpha_composite(image, (x, 30))
        x += 8
    heros = Image.open(os.path.join(RACINE, "art/export/personnages/heros/jour/heros_repos_bas.png")).convert("RGBA")
    apercu.alpha_composite(heros, (x + 2, 22))
    apercu.resize((apercu.width * 6, apercu.height * 6), Image.NEAREST).save(os.path.join(SORTIE, "apercu_rochers.png"))


if __name__ == "__main__":
    main()
