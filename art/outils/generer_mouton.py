"""Génère les moutons ensauvagés (brebis, bélier, agneau ; en laine ou tondus), le muret de l'ancien enclos
et l'icône de la laine. Même méthode que le loup : tête pixel par pixel, corps en formes simples ombrées,
contour encre ajouté autour.

Usage : python3 art/outils/generer_mouton.py            (écrit les planches)
        python3 art/outils/generer_mouton.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties :
  game/assets/sprites/faune/mouton/<modele>_<animation>.png   cases de 24 × 18, sol en y = 17
     modèles : brebis, brebis_tondue, belier, belier_tondu, agneau
     animations : repos (1), broute (2), marche (6, fiche cycle_marche.md), trotte (4), bele (2), couche (1)
  game/assets/sprites/decors/muret/muret_<piece>.png           18 × 37 (fiche muret.md), pierres_tombees.png
  game/assets/sprites/objets/icones/laine.png                 16 × 16
  (copies dans art/export/…) ; art/export/personnages/mouton/apercu_mouton.png pour valider.
Fiche : docs/fiches/mouton.md
"""
import os
import random
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, CREME, CLAIR, GRIS = H("2A2620"), H("F9F6EF"), H("DBC8B0"), H("B3AC9E"), H("8A8378")
TAUPE, SOMBRE, SABLE, BOIS, KRAFT = H("6A645A"), H("4A4640"), H("E3CD8B"), H("8F6243"), H("6E4A38")
MOUSSE, VERT = H("4A5E3C"), H("7E8F55")
L, HT = 24, 18

# Têtes de profil vers la droite. c : laine du front, t : face, d : oreille et ombre, k : œil, museau ;
# h / o : corne (bélier) ; r : bouche ouverte.
TETES = {
    "brebis": [
        ".cc.....",
        "cccttt..",
        "dttkttt.",
        "ddttttt.",
        "..ttttdk",
        "...ttt..",
    ],
    "brebis_bele": [
        ".cc.....",
        "cccttt..",
        "dttkttt.",
        "ddttttt.",
        "..tttrrk",
        "...ttr..",
    ],
    "belier": [
        "hhhh....",
        "hoooh...",
        "hohohtt.",
        "hoohktt.",
        ".hhtttt.",
        "..ttttdk",
        "...ttt..",
    ],
    "belier_bele": [
        "hhhh....",
        "hoooh...",
        "hohohtt.",
        "hoohktt.",
        ".hhtttt.",
        "..tttrrk",
        "...ttr..",
    ],
    "agneau": [
        "cc....",
        "cttt..",
        "dtktt.",
        ".ttttk",
        "..tt..",
    ],
    "agneau_bele": [
        "cc....",
        "cttt..",
        "dtktt.",
        ".ttrrk",
        "..tr..",
    ],
}
TEINTES = {   # couleurs par modèle : laine, laine claire, laine ombrée, mèches sales, face, ombre de face
    "brebis": (CREME, PAPIER, CLAIR, GRIS, TAUPE, SOMBRE),
    "belier": (CREME, PAPIER, CLAIR, GRIS, TAUPE, SOMBRE),
    "agneau": (PAPIER, PAPIER, CREME, CLAIR, CLAIR, GRIS),
}


def pattes(a=0.0, b=0.0, c=0.0, d=0.0, haut=12):
    return [((8, haut), (8 + a, 17), True), ((15, haut), (15 + c, 17), True),
            ((9.5, haut), (9.5 + b, 17), False), ((16.5, haut), (16.5 + d, 17), False)]


def pose(corps=(12, 9.5, 6, 3.6), tete=(15, 3), bele=False, jambes=None, couche=False, mort=False, ventre=0.0,
         saut=0):
    return dict(corps=corps, tete=tete, bele=bele, pattes=jambes if jambes is not None else pattes(), couche=couche,
                mort=mort, ventre=ventre, saut=saut)


def patte_au_pas(hanche, phase, avant, loin, pas=1.5, leve_max=1.0):
    """Une patte pendant la marche (fiche docs/fiches/cycle_marche.md) : (hanche, genou, sabot, loin). Petits pas :
    de 0 à 0,5 le sabot est posé et recule ; de 0,5 à 1 il se lève d'1 pixel, se replie et revient."""
    import math
    hx, hy = hanche
    if phase < 0.5:
        decale, leve = pas - 4 * pas * phase, 0.0
    else:
        t = (phase - 0.5) / 0.5
        decale, leve = -pas + 2 * pas * t, leve_max * math.sin(math.pi * t)
    pied = (hx + decale - (0.5 * leve if avant else 0.0), 17 - leve)
    genou = ((hx + pied[0]) / 2 + (0.7 * leve if avant else -0.7 * leve), (hy + pied[1]) / 2)
    return (hanche, genou, pied, loin)


def marche_6():
    """Les 6 images de la marche : pattes en diagonale, le corps en haut quand les pattes d'appui passent sous lui,
    la tête qui descend à chaque pose, la laine qui ballotte juste après (pas les tondus), l'agneau qui sautille."""
    images = []
    for i in range(6):
        ph = i / 6
        dy = -1 if i in (1, 4) else 0       # le corps monte d'1 pixel
        tete = 1 if i in (0, 3) else 0      # la tête descend d'1 pixel à chaque pose
        ventre = 0.5 if i in (2, 5) else 0.0   # le bas de la laine descend d'1 pixel après la pose
        jambes = [patte_au_pas((8, 12 + dy), ph, False, True),               # arrière, côté loin
                  patte_au_pas((15, 12 + dy), (ph + 0.5) % 1, True, True),   # avant, côté loin
                  patte_au_pas((9.5, 12 + dy), (ph + 0.5) % 1, False, False),  # arrière, côté proche
                  patte_au_pas((16.5, 12 + dy), ph, True, False)]            # avant, côté proche
        images.append(pose(corps=(12, 9.5 + dy, 6, 3.6), tete=(15, 3 + dy + tete), jambes=jambes, ventre=ventre,
                           saut=1 if i in (1, 4) else 0))
    return images


POSES = {
    "repos": [pose()],
    "broute": [pose(tete=(16, 9), jambes=pattes(0, 0, 0.5, 0.5)), pose(tete=(16, 10), jambes=pattes(0, 0, 0.5, 0.5))],
    "marche": None,   # (rempli juste après : marche_6())
    "trotte": [pose(corps=(12, 9, 6, 3.4), tete=(15, 3), jambes=pattes(-2, -1, 2, 2.5, 11.5)),
               pose(corps=(12, 8.4, 6, 3.4), tete=(15, 2.4), jambes=pattes(-2.5, -2, 3, 3, 11)),
               pose(corps=(12, 9, 6, 3.4), tete=(15, 3), jambes=pattes(1.5, 2, -1.5, -1, 11.5)),
               pose(corps=(12, 9.6, 6, 3.6), tete=(15, 3.6), jambes=pattes(0.5, 0.5, 0, 0))],
    "bele": [pose(tete=(15, 2), bele=True), pose(tete=(15, 2.5))],
    "couche": [pose(corps=(12, 13.4, 6.5, 3.4), tete=(15, 8.5), jambes=[], couche=True)],
    # Mort (fiche docs/fiches/chasse.md) : couché sur le flanc, tête au sol, œil fermé, pattes raides.
    "mort": [pose(corps=(11, 13, 6.5, 3.2), tete=(15.5, 11.5), mort=True,
                  jambes=[((6, 15), (1.5, 16), True), ((15, 15), (21, 16), True),
                          ((7, 15.5), (2.5, 17), False), ((14, 15.5), (20, 17), False)])],
}


POSES["marche"] = marche_6()


def ovale(cx, cy, rx, ry, l=L, ht=HT):
    return {(x, y) for x in range(l) for y in range(ht) if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1}


def trait(a, b, ep=1.0):
    pts = set()
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 3) + 1
    for i in range(n + 1):
        t = i / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                if (dx * dx + dy * dy) ** 0.5 <= ep / 2 + 0.01:
                    pts.add((round(x + dx), round(y + dy)))
    return pts


def petit(p):
    """L'agneau : la même pose, rapetissée vers le sol (le dos plus bas, le corps plus court)."""
    k = 0.72
    cx, cy, rx, ry = p["corps"]
    q = dict(p)
    q["corps"] = (12 + (cx - 12) * k, 17 - (17 - cy) * k, rx * k, ry * k)
    q["tete"] = (12 + (p["tete"][0] - 12) * k + 0.5, 17 - (17 - p["tete"][1]) * k - 0.5)
    e = lambda pt: (12 + (pt[0] - 12) * k, 17 - (17 - pt[1]) * k)
    # Patte droite (hanche, sabot) : le sabot reste au sol (comme avant) ; patte qui plie (marche) : tout se réduit.
    q["pattes"] = [(e(patte[0]), (e(patte[1])[0], 17), patte[2]) if len(patte) == 3
                   else tuple(e(pt) for pt in patte[:-1]) + (patte[-1],) for patte in p["pattes"]]
    # L'agneau sautille (cycle_marche.md) : tout le corps monte d'1 pixel de plus au milieu du pas.
    s = p.get("saut", 0)
    if s:
        cx2, cy2, rx2, ry2 = q["corps"]
        q["corps"] = (cx2, cy2 - s, rx2, ry2)
        q["tete"] = (q["tete"][0], q["tete"][1] - s)
        q["pattes"] = [((patte[0][0], patte[0][1] - s),) + patte[1:] for patte in q["pattes"]]
    return q


def dessiner(p, modele, tondu):
    laine, laine_claire, laine_ombre, meche, face, face_ombre = TEINTES[modele]
    couleurs = {"c": laine, "t": face, "d": face_ombre, "k": ENCRE, "h": SABLE, "o": BOIS, "r": KRAFT}
    if modele == "agneau":
        p = petit(p)
    c = {}
    def peindre(pts, col):
        for pt in pts:
            if 0 <= pt[0] < L and 0 <= pt[1] < HT:
                c[pt] = col

    def patte(pts, col):   # (hanche, sabot) ou (hanche, genou, sabot) : la marche plie
        for a, b in zip(pts[:-1], pts[1:]):
            peindre(trait(a, b, 1.0), col)

    for jambe in p["pattes"]:
        if jambe[-1]:
            patte(jambe[:-1], face_ombre)
    cx, cy, rx, ry = p["corps"]
    if not tondu and p.get("ventre", 0.0):   # la laine qui ballotte : le bas descend, le dos reste
        cy, ry = cy + p["ventre"], ry + p["ventre"]
    if tondu:
        corps = ovale(cx, cy + 0.3, rx * 0.86, ry * 0.75)
        peindre(corps, CLAIR)
        peindre({(x, y) for (x, y) in corps if y >= cy + ry * 0.25}, GRIS)
        peindre({(x, y) for (x, y) in corps if y <= min(yy for (_, yy) in corps)}, CREME)
    else:
        # La toison : des boucles (petits cercles) tout autour d'un ovale, pour un contour bosselé.
        corps = ovale(cx, cy, rx, ry)
        import math
        for i in range(12):
            a = i / 12 * 2 * math.pi
            corps |= ovale(cx + math.cos(a) * rx * 0.85, cy + math.sin(a) * ry * 0.8, 1.9, 1.7)
        peindre(corps, laine)
        bas = cy + ry * 0.3
        peindre({(x, y) for (x, y) in corps if y >= bas}, laine_ombre)
        haut = min(y for (_, y) in corps)
        peindre({(x, y) for (x, y) in corps if y <= haut + 1 and abs(x - cx) < rx * 0.7}, laine_claire)
        alea = random.Random(int(cx * 10 + cy * 100))
        for (x, y) in sorted(corps):   # les boucles et quelques mèches sales
            if (x + 2 * y) % 4 == 0 and y > haut + 1 and y < bas:
                peindre({(x, y)}, laine_ombre)
            elif alea.random() < 0.05 and y >= bas - 1:
                peindre({(x, y)}, meche)
        peindre(ovale(cx - rx - 0.3, cy - 0.5, 1.4, 1.4), laine)   # la queue, courte
    for jambe in p["pattes"]:
        if not jambe[-1]:
            patte(jambe[:-1], face)
            b = jambe[-2]
            peindre({(round(b[0]), round(b[1]))}, face_ombre)   # le sabot
    tete_nom = modele + ("_bele" if p["bele"] else "")
    tete = TETES[tete_nom]
    tx, ty = round(p["tete"][0]), round(p["tete"][1]) - (1 if modele == "belier" else 0)
    peindre(trait((cx + rx * 0.6, cy - 0.5), (tx + 2, ty + len(tete) - 2.5), 2.6), laine if not tondu else CLAIR)
    for y, ligne in enumerate(tete):
        for x, lettre in enumerate(ligne):
            if lettre != ".":
                col = couleurs[lettre]
                if lettre == "c" and tondu:
                    col = CLAIR
                peindre({(tx + x, ty + y)}, col)
                if p.get("mort") and lettre == "k" and x < len(ligne.rstrip(".")) - 1:
                    peindre({(tx + x + 1, ty + y)}, ENCRE)   # l'œil fermé : un petit trait
    return avec_contour(c, L, HT)


def avec_contour(c, l, ht):
    image = Image.new("RGBA", (l, ht))
    contour = Image.new("RGBA", (l, ht))
    for (x, y), col in c.items():
        image.putpixel((x, y), col)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            v = (x + dx, y + dy)
            if v not in c and 0 <= v[0] < l and 0 <= v[1] < ht:
                contour.putpixel(v, ENCRE)
    contour.alpha_composite(image)
    return contour


# Le muret (fiche docs/fiches/muret.md) : chaque morceau selon ses voisins. Toutes les images font 18 × 37 ;
# le bas de la case est la ligne 34 (le pied du morceau à la ligne 32) ; les 16 lignes du haut servent à la bande
# d'un côté qui monte rejoindre le dessus du morceau du dessus, les 3 du bas à rejoindre celui du dessous.
ML, MH = 18, 37
BAS = 34                    # sous la dernière ligne de la face (la case se termine ici)
BANDE = range(4, 14)        # les colonnes de la bande d'un côté (10 pixels, au milieu)
PLEIN = 13                  # hauteur d'un muret (dessus + face)
# Hauteur par colonne : bout de brèche en escalier (la brèche à droite), haut irrégulier (sans creux).
ESCALIER = [13] * 8 + [10] * 4 + [7] * 3 + [4] * 2 + [0]
IRREGULIER = [13, 13, 13, 12, 12, 11, 11, 11, 10, 10, 11, 11, 12, 13, 13, 13, 13, 13]


def _face(c, alea, colonnes, hauteurs):
    """Le dessus clair et moussu (3 lignes) et la face en rangs de pierres, sur ces colonnes, avec une hauteur
    par colonne ; des touffes d'herbe au pied."""
    grille = {}   # les pierres de la face, posées une fois pour toute la largeur (rangs décalés)
    for rang, y in enumerate(range(BAS - PLEIN + 3, BAS, 3)):
        x = -(rang % 2) * 2
        while x < ML:
            largeur = alea.randint(3, 6)
            teinte = alea.choice([GRIS, GRIS, CLAIR, TAUPE])
            for xx in range(x, x + largeur):
                for yy in range(y, y + 3):
                    joint = xx == x + largeur - 1 or yy == y + 2
                    grille[(xx, yy)] = SOMBRE if joint else teinte
            grille[(x, y)] = CLAIR if teinte != CLAIR else PAPIER   # le coin éclairé de la pierre
            x += largeur
    for x in colonnes:
        h = hauteurs[x]
        if h <= 0:
            continue
        haut = BAS - h
        bosse = 1 if alea.random() < 0.25 else 0
        for y in range(haut + bosse, haut + 3):
            c[(x, y)] = CLAIR if alea.random() < 0.7 else PAPIER
        if alea.random() < 0.6:   # la mousse, un peu plus qu'avant
            c[(x, haut + bosse)] = MOUSSE if alea.random() < 0.6 else VERT
            if alea.random() < 0.4:
                c[(x, haut + bosse + 1)] = MOUSSE
        for y in range(haut + 3, BAS):
            c[(x, y)] = grille.get((x, y), GRIS)
        c[(x, BAS - 1)] = SOMBRE   # le pied, dans l'ombre
        if alea.random() < 0.22:   # une touffe d'herbe au pied
            c[(x, BAS - 1)] = VERT
            c[(x, BAS - 2)] = MOUSSE if alea.random() < 0.5 else VERT


def _bande(c, alea, y0, y1):
    """Le dessus d'un côté qui descend, vu d'en haut : des pierres plates claires, joints gris, mousse."""
    y = y0
    while y < y1:
        hauteur = alea.randint(3, 4)
        x = BANDE.start
        while x < BANDE.stop:
            largeur = min(alea.randint(3, 5), BANDE.stop - x)
            teinte = alea.choice([CLAIR, CLAIR, PAPIER, GRIS])
            for xx in range(x, x + largeur):
                for yy in range(y, min(y + hauteur, y1)):
                    joint = xx == x + largeur - 1 and xx != BANDE.stop - 1 or yy == y + hauteur - 1
                    c[(xx, yy)] = GRIS if joint else teinte
            if alea.random() < 0.35 and y + 1 < y1:
                c[(x + largeur // 2, y + 1)] = MOUSSE if alea.random() < 0.6 else VERT
            x += largeur
        y += hauteur
    for yy in range(y0, y1):   # le bord droit, à l'ombre
        if (BANDE.stop - 1, yy) in c and alea.random() < 0.7:
            c[(BANDE.stop - 1, yy)] = TAUPE


def muret(piece, numero=1):
    """Un morceau de muret. piece : « droit » (numero 1 ou 2), « irregulier », « bout_d » / « bout_g » (la brèche
    à droite / à gauche : il descend en escalier), « cote » (un côté qui descend), « coin_g » / « coin_d » (en haut
    d'un côté, le mur part à droite / à gauche), « coin_bas_g » / « coin_bas_d » (en bas d'un côté), « fin » (le bas
    d'un côté seul)."""
    alea = random.Random(sum(map(ord, piece)) * 13 + numero * 7)
    c = {}
    tout = range(ML)
    if piece in ("droit", "irregulier"):
        _face(c, alea, tout, IRREGULIER if piece == "irregulier" else [PLEIN] * ML)
    elif piece == "bout_d":
        _face(c, alea, tout, ESCALIER)
    elif piece == "bout_g":
        _face(c, alea, tout, ESCALIER[::-1])
    elif piece == "cote":
        _bande(c, alea, BAS - PLEIN - 16, MH)
    elif piece in ("coin_g", "coin_d"):
        _face(c, alea, range(BANDE.start, ML) if piece == "coin_g" else range(BANDE.stop), [PLEIN] * ML)
        _bande(c, alea, BAS - PLEIN, MH)
    elif piece in ("coin_bas_g", "coin_bas_d", "fin"):
        colonnes = {"coin_bas_g": range(BANDE.start, ML), "coin_bas_d": range(BANDE.stop), "fin": BANDE}[piece]
        _face(c, alea, colonnes, [PLEIN] * ML)
        _bande(c, alea, BAS - PLEIN - 3, BAS - PLEIN)   # un bout de bande : rejoint le côté du dessus sans trait
    image = avec_contour(c, ML, MH)
    if piece == "cote":
        # Le haut de la bande est toujours recouvert par le morceau du dessus : pas de trait d'encre en travers.
        for x in BANDE:
            image.putpixel((x, BAS - PLEIN - 17), (0, 0, 0, 0))
    return image


PIECES_MURET = [("droit", 1), ("droit", 2), ("irregulier", 1), ("bout_d", 1), ("bout_g", 1), ("cote", 1),
                ("coin_g", 1), ("coin_d", 1), ("coin_bas_g", 1), ("coin_bas_d", 1), ("fin", 1)]


def pierres_tombees():
    """Quelques pierres tombées au sol, au bord de la brèche (12 × 7, ne bloquent rien)."""
    c = {}
    for (x, y, l, h, teinte) in ((1, 3, 3, 2, GRIS), (5, 1, 2, 2, CLAIR), (6, 4, 4, 2, TAUPE), (10, 2, 1, 1, GRIS)):
        for xx in range(x, x + l):
            for yy in range(y, y + h):
                c[(xx, yy)] = teinte
        c[(x, y)] = PAPIER if teinte != CLAIR else PAPIER
    c[(3, 2)] = MOUSSE
    return avec_contour(c, 12, 7)

def icone_laine():
    c = {}
    import math
    pelote = ovale(8, 9, 5.2, 4.6, 16, 16)
    for (x, y) in pelote:
        c[(x, y)] = CREME
    for (x, y) in pelote:
        if (x + y) % 3 == 0:
            c[(x, y)] = CLAIR
        if y <= 6:
            c[(x, y)] = PAPIER if (x + y) % 3 else CREME
    for x in range(3, 7):   # une mèche qui dépasse
        c[(x, 13 + (x % 2))] = CREME
    return avec_contour(c, 16, 16)


def main():
    ecrire = "--apercu" not in sys.argv
    modeles = [("brebis", "brebis", False), ("brebis_tondue", "brebis", True), ("belier", "belier", False),
               ("belier_tondu", "belier", True), ("agneau", "agneau", False)]
    planches = {}
    for nom, modele, tondu in modeles:
        for anim, poses in POSES.items():
            planche = Image.new("RGBA", (L * len(poses), HT))
            for i, p in enumerate(poses):
                planche.alpha_composite(dessiner(p, modele, tondu), (i * L, 0))
            planches[(nom, anim)] = planche
    murets = {(f"{p}_{n}" if p == "droit" else p): muret(p, n) for p, n in PIECES_MURET}
    murets["pierres_tombees"] = pierres_tombees()
    laine = icone_laine()
    if ecrire:
        for dossier in (os.path.join(EXPORT, "personnages", "mouton"), os.path.join(JEU, "faune", "mouton")):
            os.makedirs(dossier, exist_ok=True)
            for (nom, anim), planche in planches.items():
                planche.save(os.path.join(dossier, f"{nom}_{anim}.png"))
        for dossier in (os.path.join(EXPORT, "decors", "muret"), os.path.join(JEU, "decors", "muret")):
            os.makedirs(dossier, exist_ok=True)
            for v, im in murets.items():
                im.save(os.path.join(dossier, v + ".png" if v == "pierres_tombees" else f"muret_{v}.png"))
        for dossier in (os.path.join(EXPORT, "objets", "icones"), os.path.join(JEU, "objets", "icones")):
            os.makedirs(dossier, exist_ok=True)
            laine.save(os.path.join(dossier, "laine.png"))
    # Aperçu : une ligne par modèle (toutes les animations), puis l'enclos et la laine.
    os.makedirs(os.path.join(EXPORT, "personnages", "mouton"), exist_ok=True)
    apercu = Image.new("RGBA", (L * 14 + 20, HT * 5 + 56), H("5D7052"))
    for r, (nom, _, _) in enumerate(modeles):
        x = 2
        for anim in POSES:
            apercu.alpha_composite(planches[(nom, anim)], (x, 2 + r * (HT + 1)))
            x += planches[(nom, anim)].width + 1
    y = HT * 5 + 10
    for i, im in enumerate(murets.values()):   # chaque morceau du muret, côte à côte
        apercu.alpha_composite(im, (4 + i * 20, y + 4))
    apercu.alpha_composite(laine, (4 + len(murets) * 20, y + 4))
    apercu.resize((apercu.width * 3, apercu.height * 3), Image.NEAREST).save(
        os.path.join(EXPORT, "personnages", "mouton", "apercu_mouton.png"))
    gros = Image.new("RGBA", (L * 4, HT), H("5D7052"))
    for i, (nom, anim, k) in enumerate((("brebis", "repos", 0), ("belier", "repos", 0), ("agneau", "repos", 0),
                                        ("brebis_tondue", "repos", 0))):
        gros.alpha_composite(planches[(nom, anim)].crop((k * L, 0, k * L + L, HT)), (i * L, 0))
    gros.resize((gros.width * 8, gros.height * 8), Image.NEAREST).save(
        os.path.join(EXPORT, "personnages", "mouton", "gros_plan_mouton.png"))


if __name__ == "__main__":
    main()
