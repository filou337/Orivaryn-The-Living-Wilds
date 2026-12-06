"""Génère les chênes (petit et grand) : un tronc + une bande de 4 images de feuillage (vent).

Usage : python3 art/outils/generer_chene.py
Sorties : art/export/decors/arbres/chene_{petit,grand}_{tronc,feuillage}.png
          art/export/decors/arbres/apercu_chene.png (aperçu agrandi, avec le héros pour l'échelle)

Ce n'est qu'un premier jet : les PNG se retouchent ensuite à la main dans LibreSprite.
"""
import math
import os
import random

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "arbres")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
VERT_NUIT, VERT_PROFOND, VERT_MOUSSE = H("233026"), H("34472F"), H("4A5E3C")
SAUGE, VERT_TENDRE, VERT_LUMIERE = H("5D7052"), H("7E8F55"), H("A7B067")
ECORCE, KRAFT, BOIS = H("3B2A22"), H("6E4A38"), H("8F6243")
RAMPE = [VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE, VERT_LUMIERE]
BAYER = [[0.0, 0.5], [0.75, 0.25]]  # tramage 2 × 2
LUMIERE = (-0.6, -0.8)              # la lumière vient d'en haut à gauche

# Chaque modèle : taille de l'image, touffes du feuillage (x, y, rayon), tronc.
MODELES = {
    "grand": {
        "taille": (48, 80),
        "touffes": [(24, 17, 10), (13, 24, 9), (35, 24, 9), (21, 30, 10), (31, 31, 9),
                    (9, 37, 7), (39, 37, 7), (24, 42, 11), (14, 48, 8), (34, 48, 8), (24, 52, 8)],
        "tronc": {"x": 19, "largeur": 10, "haut": 50, "evase": 3},
    },
    "petit": {
        "taille": (32, 48),
        "touffes": [(16, 12, 7), (9, 17, 6), (23, 17, 6), (12, 23, 6), (21, 23, 6), (16, 28, 7)],
        "tronc": {"x": 13, "largeur": 6, "haut": 30, "evase": 2},
    },
}


def feuillage(modele, graine):
    largeur, hauteur = modele["taille"]
    touffes = sorted(modele["touffes"], key=lambda t: t[1])  # les touffes du bas passent devant
    proprio = {}
    for y in range(hauteur):
        for x in range(largeur):
            for i, (cx, cy, r) in enumerate(touffes):
                # bord légèrement irrégulier pour un aspect « feuillu »
                bosse = math.sin(math.atan2(y - cy, x - cx) * 8 + i * 1.7) * 0.7
                if (x - cx) ** 2 + (y - cy) ** 2 <= (r + bosse) ** 2:
                    proprio[(x, y)] = i
    hasard = random.Random(graine)
    haut_feuillage = min(y for _, y in proprio)
    bas_feuillage = max(y for _, y in proprio)
    image = Image.new("RGBA", (largeur, hauteur))
    for (x, y), i in proprio.items():
        cx, cy, r = touffes[i]
        # Ton de base de la touffe : plus clair en haut de l'arbre, plus sombre en bas.
        hauteur_rel = 1 - (cy - haut_feuillage) / max(1, bas_feuillage - haut_feuillage)
        ton = 1 + round(hauteur_rel * 1.6)               # 1 (mousse) à 3 (vert tendre)
        # Tache de lumière en haut à gauche de chaque touffe, ombre en bas à droite.
        lx, ly = cx + LUMIERE[0] * r * 0.45, cy + LUMIERE[1] * r * 0.45
        d_lumiere = math.hypot(x - lx, y - ly) / r
        d_ombre = math.hypot(x - (cx + r * 0.35), y - (cy + r * 0.55)) / r
        niveau = ton
        if d_lumiere < 0.42:
            niveau = ton + 1
        elif d_ombre < 0.55:
            niveau = ton - 1
        dessous = proprio.get((x, y + 1))
        dessous2 = proprio.get((x, y + 2))
        if (dessous is not None and dessous != i) or (dessous2 is not None and dessous2 > i):
            niveau = min(niveau, ton) - 1                 # bord bas : la touffe de devant fait de l'ombre
        couleur = RAMPE[max(0, min(len(RAMPE) - 1, niveau))]
        # Petites feuilles : quelques paires de pixels plus claires ou plus sombres.
        tirage = hasard.random()
        if tirage < 0.04 and niveau >= ton:
            couleur = RAMPE[min(len(RAMPE) - 1, niveau + 1)]
        elif tirage > 0.96 and niveau <= ton:
            couleur = VERT_NUIT if niveau <= 0 else RAMPE[niveau - 1]
        voisins = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        if any(p not in proprio for p in voisins):
            couleur = VERT_NUIT                                    # contour doux
        image.putpixel((x, y), couleur)
    return image, haut_feuillage, bas_feuillage


def tronc(modele, bas_feuillage, graine):
    largeur, hauteur = modele["taille"]
    t = modele["tronc"]
    hasard = random.Random(graine)
    image = Image.new("RGBA", (largeur, hauteur))
    for y in range(t["haut"], hauteur):
        evase = t["evase"] if y >= hauteur - 3 else (1 if y >= hauteur - 5 else 0)
        gauche, droite = t["x"] - evase, t["x"] + t["largeur"] - 1 + evase
        for x in range(gauche, droite + 1):
            rel = (x - gauche) / max(1, droite - gauche)
            couleur = BOIS if rel < 0.3 else (KRAFT if rel < 0.7 else ECORCE)
            if x in (gauche, droite) or y == hauteur - 1:
                couleur = ECORCE
            elif hasard.random() < 0.12:
                couleur = ECORCE                                   # stries de l'écorce
            if y <= bas_feuillage + 2:
                couleur = ECORCE if couleur != BOIS else KRAFT     # ombre du feuillage
            image.putpixel((x, y), couleur)
    return image


def vent(image, haut, bas):
    """4 images : la partie haute du feuillage se décale de 0, 1, 0, -1 pixel."""
    largeur, hauteur = image.size
    bande = Image.new("RGBA", (largeur * 4, hauteur))
    for n, decalage in enumerate([0, 1, 0, -1]):
        cadre = Image.new("RGBA", (largeur, hauteur))
        limite = haut + (bas - haut) * 0.55
        for y in range(hauteur):
            d = decalage if y < limite else 0
            for x in range(largeur):
                p = image.getpixel((x, y))
                if p[3] and 0 <= x + d < largeur:
                    cadre.putpixel((x + d, y), p)
        bande.paste(cadre, (n * largeur, 0))
    return bande


def main():
    os.makedirs(SORTIE, exist_ok=True)
    apercu = Image.new("RGBA", (130, 96), H("5D7052"))
    x_apercu = 6
    for nom, modele in MODELES.items():
        image_feuillage, haut, bas = feuillage(modele, graine=len(nom))
        image_tronc = tronc(modele, bas, graine=len(nom) + 1)
        vent(image_feuillage, haut, bas).save(os.path.join(SORTIE, f"chene_{nom}_feuillage.png"))
        image_tronc.save(os.path.join(SORTIE, f"chene_{nom}_tronc.png"))
        largeur, hauteur = modele["taille"]
        y = 90 - hauteur
        apercu.alpha_composite(image_tronc, (x_apercu, y))
        apercu.alpha_composite(image_feuillage, (x_apercu, y))
        x_apercu += largeur + 8
    heros = Image.open(os.path.join(RACINE, "art/export/personnages/heros/jour/heros_repos_bas.png")).convert("RGBA")
    apercu.alpha_composite(heros, (x_apercu + 4, 74))
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(SORTIE, "apercu_chene.png"))


if __name__ == "__main__":
    main()
