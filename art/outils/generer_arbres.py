"""Génère les arbres d'une espèce (petit et grand) : un tronc + une bande de 4 images de feuillage (vent).

Usage : python3 art/outils/generer_arbres.py <espece>      (chene, bouleau, pin, saule)
Sorties : art/export/decors/arbres/<espece>_{petit,grand}_{tronc,feuillage}.png
          art/export/decors/arbres/apercu_<espece>.png (aperçu agrandi, avec le héros pour l'échelle)

Attention : relancer pour une espèce ÉCRASE ses PNG, y compris les retouches faites à la main.
Ce n'est qu'un premier jet : les PNG se retouchent ensuite dans LibreSprite.
"""
import math
import os
import random
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "decors", "arbres")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, SABLE = H("2A2620"), H("F9F6EF"), H("E3CD8B")
VERT_NUIT, VERT_PROFOND, VERT_MOUSSE = H("233026"), H("34472F"), H("4A5E3C")
SAUGE, VERT_TENDRE, VERT_LUMIERE = H("5D7052"), H("7E8F55"), H("A7B067")
ECORCE, KRAFT, BOIS = H("3B2A22"), H("6E4A38"), H("8F6243")
PIERRE_SOMBRE, GRIS, PIERRE_CLAIRE, TAUPE = H("4A4640"), H("8A8378"), H("B3AC9E"), H("6A645A")
LUMIERE = (-0.6, -0.8)  # la lumière vient d'en haut à gauche

ESPECES = {
    "chene": {
        "rampe": [VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE, VERT_LUMIERE],
        "contour": VERT_NUIT,
        "trou": VERT_NUIT,
        "bosse": 0.7,
        # écorce : lumière, milieu, ombre, contour, stries
        "ecorce": {"couleurs": (BOIS, KRAFT, ECORCE, ECORCE), "strie": ECORCE, "stries": "verticales"},
        "modeles": {
            "grand": {
                "taille": (48, 80),
                "touffes": [(24, 17, 10), (13, 24, 9), (35, 24, 9), (21, 30, 10), (31, 31, 9),
                            (9, 37, 7), (39, 37, 7), (24, 42, 11), (14, 48, 8), (34, 48, 8), (24, 52, 8)],
                "tronc": {"x": 19, "largeur": 10, "haut": 50, "evase": 3},
                "branches": [],
            },
            "petit": {
                "taille": (32, 48),
                "touffes": [(16, 12, 7), (9, 17, 6), (23, 17, 6), (12, 23, 6), (21, 23, 6), (16, 28, 7)],
                "tronc": {"x": 13, "largeur": 6, "haut": 30, "evase": 2},
                "branches": [],
            },
        },
    },
    "bouleau": {
        "rampe": [VERT_MOUSSE, SAUGE, VERT_TENDRE, VERT_LUMIERE, SABLE],
        "contour": VERT_PROFOND,
        "trou": VERT_PROFOND,
        "bosse": 0.9,
        "ecorce": {"couleurs": (PAPIER, PAPIER, PIERRE_CLAIRE, PIERRE_SOMBRE), "strie": ENCRE, "stries": "horizontales"},
        "modeles": {
            "grand": {
                "taille": (48, 80),
                "touffes": [(24, 11, 5), (17, 17, 5), (31, 17, 4), (23, 23, 4), (32, 27, 5), (15, 29, 5),
                            (35, 36, 4), (22, 35, 5), (29, 42, 5), (14, 42, 4), (20, 47, 4), (33, 48, 4), (26, 52, 4)],
                "tronc": {"x": 22, "largeur": 5, "haut": 34, "evase": 1},
                "branches": [(24, 50, 24, 14), (24, 38, 17, 30), (24, 30, 31, 22), (24, 45, 19, 41), (25, 44, 31, 39)],
            },
            "petit": {
                "taille": (32, 48),
                "touffes": [(16, 8, 4), (11, 13, 4), (21, 14, 4), (15, 19, 4), (22, 23, 3), (10, 24, 3), (17, 28, 4)],
                "tronc": {"x": 15, "largeur": 3, "haut": 22, "evase": 1},
                "branches": [(16, 30, 16, 10), (16, 24, 11, 19), (16, 19, 21, 15)],
            },
        },
    },
    "pin": {
        "forme": "sapin",
        "rampe": [VERT_NUIT, VERT_PROFOND, VERT_MOUSSE, SAUGE],
        "contour": VERT_NUIT,
        "vent": 0.3,   # seule la pointe bouge
        "ecorce": {"couleurs": (BOIS, KRAFT, ECORCE, ECORCE), "strie": ECORCE, "stries": "verticales"},
        "modeles": {
            "grand": {
                "taille": (48, 80),
                # étages : (haut, bas, demi-largeur en bas), de la pointe vers le sol
                "etages": [(2, 16, 7), (10, 28, 11), (20, 40, 15), (32, 53, 19), (45, 66, 22)],
                "tronc": {"x": 21, "largeur": 6, "haut": 58, "evase": 2},
            },
            "petit": {
                "taille": (32, 48),
                "etages": [(3, 13, 5), (9, 22, 8), (17, 31, 11), (25, 39, 14)],
                "tronc": {"x": 14, "largeur": 4, "haut": 34, "evase": 1},
            },
        },
    },
    "saule": {
        "forme": "pleureur",
        "rampe": [VERT_PROFOND, VERT_MOUSSE, SAUGE, VERT_TENDRE, PIERRE_CLAIRE],
        "contour": VERT_PROFOND,
        "trou": VERT_PROFOND,
        "bosse": 0.6,
        "vent_mode": "rideaux",   # ce sont les rideaux (le bas) qui ondulent
        "ecorce": {"couleurs": (GRIS, TAUPE, PIERRE_SOMBRE, ECORCE), "strie": ECORCE, "stries": "verticales"},
        "modeles": {
            "grand": {
                "taille": (48, 80),
                "touffes": [(24, 12, 10), (14, 17, 9), (34, 17, 9), (8, 24, 7), (40, 24, 7), (24, 21, 10), (17, 26, 7), (31, 26, 7)],
                "rideaux": {"de": 3, "a": 45, "fin": (60, 76), "ouverture": 5},
                "tronc": {"x": 20, "largeur": 8, "haut": 30, "evase": 2},
            },
            "petit": {
                "taille": (32, 48),
                "touffes": [(16, 8, 7), (9, 12, 6), (23, 12, 6), (16, 14, 7)],
                "rideaux": {"de": 3, "a": 29, "fin": (36, 45), "ouverture": 3},
                "tronc": {"x": 13, "largeur": 6, "haut": 18, "evase": 1},
            },
        },
    },
}


def ligne(image, x0, y0, x1, y1, couleur):
    """Trace une ligne d'un pixel (branches)."""
    pas = max(abs(x1 - x0), abs(y1 - y0), 1)
    for k in range(pas + 1):
        x = round(x0 + (x1 - x0) * k / pas)
        y = round(y0 + (y1 - y0) * k / pas)
        image.putpixel((x, y), couleur)


def feuillage(espece, modele, graine):
    rampe = espece["rampe"]
    largeur, hauteur = modele["taille"]
    touffes = sorted(modele["touffes"], key=lambda t: t[1])  # les touffes du bas passent devant
    proprio = {}
    for y in range(hauteur):
        for x in range(largeur):
            for i, (cx, cy, r) in enumerate(touffes):
                # bord légèrement irrégulier pour un aspect « feuillu »
                bosse = math.sin(math.atan2(y - cy, x - cx) * 8 + i * 1.7) * espece["bosse"]
                if (x - cx) ** 2 + (y - cy) ** 2 <= (r + bosse) ** 2:
                    proprio[(x, y)] = i
    hasard = random.Random(graine)
    haut_feuillage = min(y for _, y in proprio)
    bas_feuillage = max(y for _, y in proprio)
    image = Image.new("RGBA", (largeur, hauteur))
    # Branches (visibles dans les trous du feuillage), dessinées avant les feuilles.
    for x0, y0, x1, y1 in modele["branches"]:
        ligne(image, x0, y0, x1, y1, espece["ecorce"]["couleurs"][0])
    for (x, y), i in proprio.items():
        cx, cy, r = touffes[i]
        # Ton de base de la touffe : plus clair en haut de l'arbre, plus sombre en bas.
        hauteur_rel = 1 - (cy - haut_feuillage) / max(1, bas_feuillage - haut_feuillage)
        ton = 1 + round(hauteur_rel * 1.6)               # 1 à 3 dans la rampe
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
        couleur = rampe[max(0, min(len(rampe) - 1, niveau))]
        # Petites feuilles : quelques pixels plus clairs ou plus sombres.
        tirage = hasard.random()
        if tirage < 0.04 and niveau >= ton:
            couleur = rampe[min(len(rampe) - 1, niveau + 1)]
        elif tirage > 0.96 and niveau <= ton:
            couleur = espece["trou"] if niveau <= 0 else rampe[niveau - 1]
        voisins = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        if any(p not in proprio for p in voisins):
            couleur = espece["contour"]                     # contour doux
        image.putpixel((x, y), couleur)
    return image, haut_feuillage, bas_feuillage


def feuillage_sapin(espece, modele, graine):
    """Conifère : des étages en triangle, aux bords bas dentelés ; chaque étage fait de l'ombre à celui du dessous."""
    rampe = espece["rampe"]
    largeur, hauteur = modele["taille"]
    centre = largeur // 2
    hasard = random.Random(graine)
    etages = modele["etages"]
    proprio = {}
    # Du bas vers le haut : les étages du haut recouvrent le sommet des étages du dessous.
    for i in reversed(range(len(etages))):
        haut, bas, demi_bas = etages[i]
        demi_haut = 0 if i == 0 else max(1, demi_bas * 0.3)
        for x in range(centre - demi_bas - 1, centre + demi_bas + 2):
            rel_bas = abs(x - centre) / demi_bas
            if rel_bas > 1.05:
                continue
            fond = bas + round(2.5 * rel_bas)            # les branches retombent vers l'extérieur
            for y in range(haut, fond + 1):
                t = min(1.0, (y - haut) / max(1, bas - haut))
                demi = demi_haut + (demi_bas - demi_haut) * t
                if abs(x - centre) > demi + 0.5:
                    continue
                if y == fond and (x // 2 + i) % 2 == 0:
                    continue                             # pointes des branches
                proprio[(x, y)] = i
    # Aiguilles : petits traits en diagonale, clairs à gauche, sombres à droite.
    traits = {}
    cases = list(proprio)
    for _ in range(len(cases) // 9):
        x, y = hasard.choice(cases)
        sens = -1 if x < centre else 1
        teinte = 1 if (x < centre) == (hasard.random() < 0.8) else -1
        for k in range(hasard.randint(2, 3)):
            traits[(x + sens * k, y + k)] = teinte
    haut_feuillage = min(y for _, y in proprio)
    bas_feuillage = max(y for _, y in proprio)
    image = Image.new("RGBA", (largeur, hauteur))
    for (x, y), i in proprio.items():
        haut, bas, demi_bas = etages[i]
        demi = max(1.0, demi_bas * min(1.0, (y - haut) / max(1, bas - haut)))
        rel = (x - centre) / demi                        # -1 à gauche, +1 à droite
        ton = 2 if i < len(etages) / 2 else 1           # les étages du haut, plus éclairés
        niveau = ton
        if rel < -0.3:
            niveau = ton + 1                             # côté lumière (gauche)
        elif rel > 0.55:
            niveau = ton - 1                             # côté ombre (droite)
        niveau += traits.get((x, y), 0)
        # Ombre portée par l'étage du dessus.
        au_dessus = proprio.get((x, y - 1))
        au_dessus2 = proprio.get((x, y - 2))
        if (au_dessus is not None and au_dessus < i) or (au_dessus2 is not None and au_dessus2 < i and (x + y) % 2):
            niveau = 0
        couleur = rampe[max(0, min(len(rampe) - 1, niveau))]
        voisins = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        if any(p not in proprio for p in voisins):
            couleur = espece["contour"]
        image.putpixel((x, y), couleur)
    return image, haut_feuillage, bas_feuillage


def feuillage_pleureur(espece, modele, graine):
    """Saule pleureur : un dôme de touffes, puis une « jupe » dense de rideaux qui pendent.
    Un rideau par colonne de pixels ; bord bas effiloché ; ouverture au milieu sur le pied du tronc."""
    modele_dome = dict(modele, branches=[])
    image, haut, bas_dome = feuillage(espece, modele_dome, graine)
    largeur, hauteur = modele["taille"]
    centre = largeur // 2
    rampe = espece["rampe"]
    contour = espece["contour"]
    hasard = random.Random(graine + 7)
    rideaux = modele["rideaux"]
    rideau = Image.new("RGBA", (largeur, hauteur))
    bas = bas_dome
    for x0 in range(rideaux["de"], rideaux["a"] + 1):
        colonne = [y for y in range(hauteur) if image.getpixel((x0, y))[3]]
        if not colonne:
            continue
        depart = max(colonne) - 3
        au_centre = abs(x0 - centre) < rideaux["ouverture"]
        if au_centre:
            fin = rideaux["fin"][0] - hasard.randint(0, 4)    # ouverture : on voit le pied du tronc
        else:
            fin = hasard.randint(*rideaux["fin"])
        cote = -1 if x0 < centre else 1
        courbure = 0 if au_centre else 3                      # les rideaux du centre tombent droit
        for y in range(depart, fin + 1):
            t = (y - depart) / max(1, fin - depart)
            x = x0 + round(cote * courbure * t * t)           # les rideaux s'arrondissent vers l'extérieur
            if not 0 <= x < largeur:
                continue
            niveau = 2 if cote < 0 else 1                     # côté lumière à gauche
            if x0 % 2:
                niveau -= 1                                   # un rideau sur deux, plus sombre : on voit les brins
            if hasard.random() < 0.22:
                niveau += 1                                   # petites feuilles plus claires
            if y >= fin - 1:
                niveau -= 1                                   # bout des branches
            if hasard.random() < 0.03:
                niveau = len(rampe) - 1                       # reflet argenté
            rideau.putpixel((x, y), rampe[max(0, min(len(rampe) - 1, niveau))])
            bas = max(bas, y)
    # Contour doux autour de la jupe (seulement sur les côtés et en bas).
    for (x, y) in [(x, y) for x in range(largeur) for y in range(hauteur) if rideau.getpixel((x, y))[3]]:
        bords = [(x - 1, y), (x + 1, y), (x, y + 1)]
        if any(not (0 <= bx < largeur and 0 <= by < hauteur) or not rideau.getpixel((bx, by))[3] and not image.getpixel((bx, by))[3]
               for bx, by in bords):
            if y > bas_dome:
                rideau.putpixel((x, y), contour)
    # Le dôme passe devant le haut des rideaux.
    rideau.alpha_composite(image)
    return rideau, haut, bas


def tronc(espece, modele, bas_feuillage, graine):
    largeur, hauteur = modele["taille"]
    t = modele["tronc"]
    lumiere, milieu, ombre, contour = espece["ecorce"]["couleurs"]
    strie = espece["ecorce"]["strie"]
    horizontales = espece["ecorce"]["stries"] == "horizontales"
    hasard = random.Random(graine)
    image = Image.new("RGBA", (largeur, hauteur))
    for y in range(t["haut"], hauteur):
        evase = t["evase"] if y >= hauteur - 3 else (1 if y >= hauteur - 5 else 0)
        gauche, droite = t["x"] - evase, t["x"] + t["largeur"] - 1 + evase
        # Écorce de bouleau : quelques stries horizontales sombres de 1 à 3 pixels.
        strie_debut, strie_long = -1, 0
        if horizontales and hasard.random() < (0.45 if y >= hauteur - 4 else 0.22):
            strie_long = hasard.randint(1, 3)
            strie_debut = hasard.randint(gauche + 1, max(gauche + 1, droite - strie_long))
        for x in range(gauche, droite + 1):
            rel = (x - gauche) / max(1, droite - gauche)
            couleur = lumiere if rel < 0.3 else (milieu if rel < 0.7 else ombre)
            if x in (gauche, droite) or y == hauteur - 1:
                couleur = contour
            elif horizontales:
                if strie_debut <= x < strie_debut + strie_long:
                    couleur = strie
            elif hasard.random() < 0.12:
                couleur = strie                                    # stries verticales (chêne)
            if y <= bas_feuillage + 2 and couleur not in (contour, strie):
                couleur = ombre if couleur != lumiere else milieu  # ombre du feuillage
            image.putpixel((x, y), couleur)
    return image


def vent(image, haut, bas, part=0.55, mode="haut"):
    """4 images : la partie haute du feuillage (part = fraction de la hauteur) se décale de 0, 1, 0, -1 pixel.
    En mode « rideaux », c'est au contraire le bas qui bouge, de plus en plus vers le sol (jusqu'à 2 pixels)."""
    largeur, hauteur = image.size
    bande = Image.new("RGBA", (largeur * 4, hauteur))
    for n, decalage in enumerate([0, 1, 0, -1]):
        cadre = Image.new("RGBA", (largeur, hauteur))
        limite = haut + (bas - haut) * part
        for y in range(hauteur):
            if mode == "rideaux":
                d = round(decalage * 2 * max(0.0, (y - limite) / max(1, bas - limite)))
            else:
                d = decalage if y < limite else 0
            for x in range(largeur):
                p = image.getpixel((x, y))
                if p[3] and 0 <= x + d < largeur:
                    cadre.putpixel((x + d, y), p)
        bande.paste(cadre, (n * largeur, 0))
    return bande


def generer(nom_espece):
    espece = ESPECES[nom_espece]
    os.makedirs(SORTIE, exist_ok=True)
    apercu = Image.new("RGBA", (130, 96), H("5D7052"))
    x_apercu = 6
    for nom, modele in espece["modeles"].items():
        forme = espece.get("forme")
        creer_feuillage = {"sapin": feuillage_sapin, "pleureur": feuillage_pleureur}.get(forme, feuillage)
        image_feuillage, haut, bas = creer_feuillage(espece, modele, graine=len(nom))
        bas_ombre = modele["tronc"]["haut"] if forme == "pleureur" else bas   # ombre du dôme sur le tronc
        image_tronc = tronc(espece, modele, bas_ombre, graine=len(nom) + 1)
        part = 0.45 if forme == "pleureur" else espece.get("vent", 0.55)
        vent(image_feuillage, haut, bas, part, espece.get("vent_mode", "haut")).save(os.path.join(SORTIE, f"{nom_espece}_{nom}_feuillage.png"))
        image_tronc.save(os.path.join(SORTIE, f"{nom_espece}_{nom}_tronc.png"))
        largeur, hauteur = modele["taille"]
        y = 90 - hauteur
        apercu.alpha_composite(image_tronc, (x_apercu, y))
        apercu.alpha_composite(image_feuillage, (x_apercu, y))
        x_apercu += largeur + 8
    heros = Image.open(os.path.join(RACINE, "art/export/personnages/heros/jour/heros_repos_bas.png")).convert("RGBA")
    apercu.alpha_composite(heros, (x_apercu + 4, 74))
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(
        os.path.join(SORTIE, f"apercu_{nom_espece}.png"))


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in ESPECES:
        sys.exit("Usage : python3 art/outils/generer_arbres.py <%s>" % "|".join(ESPECES))
    generer(sys.argv[1])
