"""Génère le sol de la Lisière : textures de cases (herbe, sous-bois, terre) et petits éléments
(touffes, fleurs, feuilles mortes, brindilles, herbes hautes, bûches).

Usage : python3 art/outils/generer_sol.py
Sorties : art/export/decors/sol/*.png et apercu_sol.png

Les textures de cases (16 × 16) se raccordent sur leurs bords : on peut les poser côte à côte
sans voir de couture. Attention : relancer ÉCRASE les PNG, y compris les retouches à la main.
"""
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "sol")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, ABRICOT, SABLE, CARAMEL = H("2A2620"), H("F9F6EF"), H("F0BE86"), H("E3CD8B"), H("C18845")
VERT_NUIT, VERT_PROFOND, VERT_MOUSSE = H("233026"), H("34472F"), H("4A5E3C")
SAUGE, VERT_TENDRE, VERT_LUMIERE = H("5D7052"), H("7E8F55"), H("A7B067")
ECORCE, KRAFT, BOIS = H("3B2A22"), H("6E4A38"), H("8F6243")
GRIS, PIERRE_CLAIRE, MAUVE = H("8A8378"), H("B3AC9E"), H("8E6F8C")
C = 16


def texture(graine, fond, taches, brins=0, brin_haut=None, brin_bas=None):
    """Case 16 × 16 qui se raccorde sur ses bords (tout est calculé « modulo 16 »).
    taches : [(couleur, nombre de petites taches de 1 à 3 pixels)].
    brins : nombre de petits brins verticaux de 2 pixels (haut clair, bas sombre)."""
    hasard = random.Random(graine)
    image = Image.new("RGBA", (C, C), fond)
    for couleur, nombre in taches:
        for _ in range(nombre):
            x, y = hasard.randrange(C), hasard.randrange(C)
            forme = hasard.choice([[(0, 0)], [(0, 0), (1, 0)], [(0, 0), (0, 1)], [(0, 0), (1, 0), (0, 1)]])
            for dx, dy in forme:
                image.putpixel(((x + dx) % C, (y + dy) % C), couleur)
    for _ in range(brins):
        x, y = hasard.randrange(C), hasard.randrange(C)
        image.putpixel((x, y), brin_haut)
        image.putpixel((x, (y + 1) % C), brin_bas)
    return image


def textures():
    cases = {}
    for i in range(4):
        cases[f"herbe_{i + 1}"] = texture(
            10 + i, SAUGE, [(VERT_MOUSSE, 7 + i), (VERT_TENDRE, 2)],
            brins=4, brin_haut=VERT_TENDRE, brin_bas=VERT_MOUSSE)
    for i in range(3):
        cases[f"sous_bois_{i + 1}"] = texture(
            20 + i, VERT_MOUSSE, [(VERT_PROFOND, 9), (KRAFT, 3), (SAUGE, 2)],
            brins=2, brin_haut=KRAFT, brin_bas=ECORCE)
    for i in range(3):
        cases[f"terre_{i + 1}"] = texture(
            30 + i, BOIS, [(KRAFT, 12), (CARAMEL, 3), (GRIS, 1), (PIERRE_CLAIRE, 1)])
    return cases


def motif(lignes, couleurs, taille=(8, 8)):
    """Petit élément dessiné « à la main » : une lettre = une couleur, '.' = transparent.
    Le motif est posé en bas au centre de l'image."""
    image = Image.new("RGBA", taille)
    x0 = (taille[0] - len(lignes[0])) // 2
    y0 = taille[1] - len(lignes)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), couleurs[c])
    return image


def details():
    v = {"t": VERT_TENDRE, "l": VERT_LUMIERE, "m": VERT_MOUSSE, "p": VERT_PROFOND, "s": SAUGE}
    elements = {
        "touffe_1": motif([".t.l.", "tm.mt", ".mpm."], v),
        "touffe_2": motif(["l..t", ".tmt", "tmpm"], v),
        "fleur_mauve": motif([".a.", "aca", ".p."], {"a": MAUVE, "c": SABLE, "p": VERT_PROFOND}),
        "fleur_sable": motif([".a.", "aca", ".p."], {"a": SABLE, "c": CARAMEL, "p": VERT_PROFOND}),
        "fleur_papier": motif(["a.a", ".c.", "ap."], {"a": PAPIER, "c": SABLE, "p": VERT_PROFOND}),
        "fleur_abricot": motif([".a.", "aca", ".p."], {"a": ABRICOT, "c": CARAMEL, "p": VERT_PROFOND}),
        "feuilles_1": motif(["c.", ".kb"], {"c": CARAMEL, "k": KRAFT, "b": BOIS}),
        "feuilles_2": motif([".s.", "kc.", "..k"], {"s": SABLE, "c": CARAMEL, "k": KRAFT}),
        "feuilles_3": motif(["b.k", ".c."], {"c": CARAMEL, "k": KRAFT, "b": BOIS}),
        "brindille": motif(["...e", "..k.", "bk..", "e..."], {"e": ECORCE, "k": KRAFT, "b": BOIS}),
    }
    return elements


def herbes_hautes():
    """Touffe d'herbes hautes (16 × 16), 4 images : les pointes penchent de 0, 1, 0, -1 pixel.
    Brins de hauteurs variées, plus hauts au centre, légèrement inclinés vers l'extérieur."""
    hasard = random.Random(5)
    brins = []   # (x de départ, hauteur, inclinaison, rangée : 0 derrière / 1 devant)
    for rangee, nombre in ((0, 16), (1, 18)):
        for _ in range(nombre):
            x = hasard.randint(1, 14)
            centre = 1 - abs(x - 7.5) / 7.5                      # 1 au centre, 0 sur les bords
            hauteur = round(4 + 5 * centre + hasard.uniform(-1.0, 1.0))  # jusqu'à la taille du héros
            inclinaison = (x - 7.5) / 7.5 * hasard.uniform(0.15, 0.35)
            brins.append((x, max(4, hauteur), inclinaison, rangee))
    bande = Image.new("RGBA", (C * 4, C))
    for n, penche in enumerate([0, 1, 0, -1]):
        image = Image.new("RGBA", (C, C))
        for rangee in (0, 1):
            for x0, hauteur, inclinaison, r in brins:
                if r != rangee:
                    continue
                for k in range(hauteur):
                    y = C - 1 - k
                    x = round(x0 + inclinaison * k + (penche if k > hauteur * 0.55 else 0))
                    if rangee == 0:
                        couleur = VERT_PROFOND if k < hauteur * 0.5 else VERT_MOUSSE
                    else:
                        couleur = SAUGE if k < hauteur * 0.3 else (VERT_TENDRE if k < hauteur * 0.8 else VERT_LUMIERE)
                        if hasard.random() < 0.15:
                            couleur = VERT_MOUSSE
                        if k == hauteur - 1:
                            couleur = VERT_LUMIERE
                    if 0 <= x < C:
                        image.putpixel((x, y), couleur)
        for x in range(1, 15):                                   # base touffue
            for y in (C - 1, C - 2):
                if not image.getpixel((x, y))[3]:
                    image.putpixel((x, y), VERT_MOUSSE)
        bande.paste(image, (n * C, 0))
    return bande


def buche(champignons):
    """Tronc couché de 2 cases (32 × 16) : écorce en long, bout coupé visible à gauche, mousse dessus."""
    hasard = random.Random(9 if champignons else 4)
    image = Image.new("RGBA", (32, 16))
    haut, bas = 6, 15
    for x in range(3, 31):
        for y in range(haut, bas + 1):
            rel = (y - haut) / (bas - haut)
            couleur = BOIS if rel < 0.25 else (KRAFT if rel < 0.7 else ECORCE)
            if hasard.random() < 0.10 and 0.1 < rel < 0.85:
                couleur = ECORCE                                  # stries de l'écorce
            if y in (haut, bas) or x == 30:
                couleur = ECORCE if y != bas else ENCRE
            image.putpixel((x, y), couleur)
    # Bout coupé (à gauche) : cernes du bois.
    for y in range(haut, bas + 1):
        for x in range(0, 6):
            dy = (y - (haut + bas) / 2) / ((bas - haut) / 2 + 0.5)
            dx = (x - 3) / 3.0
            d = dx * dx + dy * dy
            if d <= 1.0:
                couleur = ECORCE if d > 0.75 else (CARAMEL if d > 0.4 else (SABLE if d > 0.12 else KRAFT))
                image.putpixel((x, y), couleur)
    # Mousse sur le dessus.
    for x in range(8, 28):
        if hasard.random() < 0.45:
            image.putpixel((x, haut), VERT_MOUSSE if hasard.random() < 0.6 else SAUGE)
            if hasard.random() < 0.4:
                image.putpixel((x, haut - 1), VERT_MOUSSE)
    if champignons:
        for cx in (11, 18, 24):
            hauteur = hasard.randint(1, 2)
            for k in range(hauteur):
                image.putpixel((cx, haut - 1 - k), PAPIER)       # pied
            y = haut - 1 - hauteur                               # chapeau : 3 × 2 pixels
            for dx in (-1, 0, 1):
                image.putpixel((cx + dx, y), CARAMEL)
            for dx in (-1, 0, 1):
                image.putpixel((cx + dx, y - 1), ABRICOT)
            image.putpixel((cx - 1, y - 1), PAPIER)               # reflet
    return image


def main():
    os.makedirs(SORTIE, exist_ok=True)
    cases = textures()
    elements = details()
    for nom, image in {**cases, **elements}.items():
        image.save(os.path.join(SORTIE, f"{nom}.png"))
    herbes_hautes().save(os.path.join(SORTIE, "herbes_hautes.png"))
    buche(False).save(os.path.join(SORTIE, "buche.png"))
    buche(True).save(os.path.join(SORTIE, "buche_champignons.png"))

    # Aperçu : une bande herbe → sous-bois, un chemin, des détails, herbes hautes, bûches, le héros.
    apercu = Image.new("RGBA", (C * 12, C * 5))
    for ty in range(5):
        for tx in range(12):
            if ty == 2:
                nom = f"terre_{(tx % 3) + 1}"
            elif tx < 6:
                nom = f"herbe_{(tx * 3 + ty) % 4 + 1}"
            else:
                nom = f"sous_bois_{(tx + ty) % 3 + 1}"
            apercu.paste(cases[nom], (tx * C, ty * C))
    hasard = random.Random(1)
    for nom, image in elements.items():
        for _ in range(2):
            x = hasard.randrange(0, C * 11)
            y = hasard.choice([hasard.randrange(0, C * 2 - 8), hasard.randrange(C * 3, C * 5 - 8)])
            apercu.alpha_composite(image, (x, y))
    apercu.alpha_composite(herbes_hautes().crop((0, 0, C, C)), (C * 2, C * 3))
    apercu.alpha_composite(herbes_hautes().crop((0, 0, C, C)), (C * 3, C * 3))
    apercu.alpha_composite(buche(False), (C * 7, C * 0))
    apercu.alpha_composite(buche(True), (C * 9, C * 3))
    heros = Image.open(os.path.join(RACINE, "art/export/personnages/heros/jour/heros_repos_bas.png")).convert("RGBA")
    apercu.alpha_composite(heros, (C * 4, C * 1))
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(SORTIE, "apercu_sol.png"))


if __name__ == "__main__":
    main()
