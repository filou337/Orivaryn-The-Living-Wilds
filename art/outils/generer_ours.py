"""Génère l'ours brun, de profil tourné vers la droite (même méthode que le loup : tête pixel par pixel,
corps ombré en formes simples, contour encre ajouté autour).

Usage : python3 art/outils/generer_ours.py            (écrit les planches)
        python3 art/outils/generer_ours.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : art/export/personnages/ours/ours_<animation>.png (cases de 40 × 28, sol en y = 27), copiées dans
game/assets/sprites/faune/ours/ ; apercu_ours.png et gros_plan_ours.png pour valider.
Animations : marche (6, fiche cycle_marche.md), charge (4), dresse (2), grogne (2), patte (3), mange (2), peche (2), dort (1), mort (1).
Fiche : docs/fiches/ours.md
"""
import os
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "ours")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "faune", "ours")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, ECORCE, KRAFT, BOIS = H("2A2620"), H("3B2A22"), H("6E4A38"), H("8F6243")
CARAMEL, GRIFFE, PAPIER = H("C18845"), H("B3AC9E"), H("F9F6EF")
COULEURS = {"k": ENCRE, "s": ECORCE, "b": KRAFT, "l": BOIS, "c": CARAMEL, "w": PAPIER, "r": ECORCE}
L, HT = 40, 28

# Têtes de profil vers la droite. « . » = vide.
TETES = {
    "normale": [
        ".ss..........",
        "sbbs.........",
        "sblbbbll.....",
        "bbbbbblll....",
        "bbbbkbbllcc..",
        "bbbbbbbccccc.",
        "sbbbbbccccckk",
        "sbbbbbccccckk",
        ".sbbbbbcccc..",
        "..ssbbbb.....",
    ],
    "grogne": [   # gueule grande ouverte, crocs
        "ss...........",
        "sbs..........",
        "sbbbbbll.....",
        "bbbbbblll....",
        "bbbkkbbllcc..",
        "bbbbbbbcccckk",
        "sbbbbbrwwwwrk",
        "sbbbbbrr.....",
        ".sbbbbcwwcc..",
        "..ssbbbcc....",
    ],
    "haut": [     # dressé, le nez un peu levé (il renifle)
        ".ss..........",
        "sbbs.........",
        "sblbbbll..ckk",
        "bbbbbbllcccck",
        "bbbbkbbccccc.",
        "bbbbbbbcccc..",
        "sbbbbbbbb....",
        "sbbbbbbb.....",
        ".sbbbbbb.....",
        "..ssbbbb.....",
    ],
    "dort": [
        ".ss..........",
        "sbbs.........",
        "sblbbbll.....",
        "bbbkkbblllcc.",
        "bbbbbbbcccccc",
        "sbbbbbccccckk",
        ".ssbbbbccc...",
    ],
}


def patte(hanche, genou, pied, loin):
    return (hanche, genou, pied, loin)


def quatre(a=0.0, b=0.0, c=0.0, d=0.0, haut=19):
    """Les quatre pattes : arrière loin, avant loin, arrière proche, avant proche (décalage des pieds)."""
    return [patte((11, haut), (10 + a * 0.5, 23.5), (10.5 + a, 27), True),
            patte((25, haut), (25 + c * 0.5, 23.5), (25.5 + c, 27), True),
            patte((13, haut), (12.5 + b * 0.5, 23.5), (13 + b, 27), False),
            patte((27, haut), (27.5 + d * 0.5, 23.5), (28 + d, 27), False)]


def patte_au_pas(hanche, phase, avant, loin, pas=2.0, leve_max=1.5):
    """Une patte pendant la marche (fiche docs/fiches/cycle_marche.md, comme le loup). phase de 0 à 1 :
    de 0 à 0,5 le pied est posé et recule sous le corps ; de 0,5 à 1 il se lève un peu (l'ours est lourd),
    se replie et revient vers l'avant."""
    import math
    hx, hy = hanche
    if phase < 0.5:
        decale, leve = pas - 4 * pas * phase, 0.0
    else:
        t = (phase - 0.5) / 0.5
        decale, leve = -pas + 2 * pas * t, leve_max * math.sin(math.pi * t)
    pied = (hx - 0.5 + decale - (0.6 * leve if avant else 0.0), 27 - leve)
    genou = ((hx + pied[0]) / 2 + (0.7 * leve if avant else -0.7 * leve), (hy + pied[1]) / 2 + 0.3)
    return (hanche, genou, pied, loin)


def marche_6():
    """Les 6 images de la marche lourde : pattes en diagonale, le corps en haut quand les pattes d'appui passent
    sous lui, la bosse qui roule au pas de la patte avant proche, la tête basse qui descend à chaque pose,
    le ventre qui ballotte juste après."""
    images = []
    for i in range(6):
        ph = i / 6
        dy = -1 if i in (1, 4) else 0              # le corps monte d'1 pixel
        bosse = -1 if i in (1, 2) else 0           # la bosse roule (patte avant proche levée)
        tete = 1 if i in (0, 3) else 0             # la tête descend d'1 pixel à chaque pose
        ventre = 0.5 if i in (2, 5) else 0.0       # le bas du ventre descend d'1 pixel après la pose
        pattes = [
            patte_au_pas((11, 19 + dy), (ph + 0.5) % 1, False, True),   # arrière, côté loin
            patte_au_pas((25, 19 + dy), ph, True, True),                # avant, côté loin
            patte_au_pas((13, 19 + dy), ph, False, False),              # arrière, côté proche
            patte_au_pas((27, 19 + dy), (ph + 0.5) % 1, True, False),   # avant, côté proche
        ]
        images.append(pose(corps=(18, 16.5 + dy + ventre, 10, 5.5 + ventre), bosse=(24, 12 + dy + bosse, 5, 3.5),
                           tete=(27, 10 + dy + tete), pattes=pattes))
    return images


def pose(corps=(18, 16.5, 10, 5.5), bosse=(24, 12, 5, 3.5), tete=(27, 10), sorte="normale", pattes=None,
         dresse=False):
    return dict(corps=corps, bosse=bosse, tete=tete, sorte=sorte, pattes=pattes if pattes is not None else quatre(),
                dresse=dresse)


DRESSE_PATTES = [patte((15, 22), (15, 25), (15.5, 27), True), patte((22, 13), (24, 16), (24.5, 18), True),
                 patte((18, 22), (18, 25), (19, 27), False), patte((23, 14), (25.5, 17), (26, 19), False)]

POSES = {
    "marche": None,   # (rempli juste après : marche_6())
    "charge": [
        pose(corps=(18, 16.5, 11, 5), bosse=(25, 12, 5, 3.5), tete=(27, 11),
             pattes=[patte((11, 19), (7, 22), (4, 24), True), patte((25, 19), (29, 22), (32, 24), True),
                     patte((13, 19), (9, 22), (6, 25), False), patte((27, 19), (31, 22), (34, 23), False)]),
        pose(corps=(18, 15.5, 11.5, 4.8), bosse=(25, 11, 5, 3.5), tete=(27, 10),
             pattes=[patte((11, 18), (6, 20), (3, 21), True), patte((25, 18), (30, 20), (34, 20), True),
                     patte((13, 18), (8, 20), (5, 22), False), patte((27, 18), (32, 20), (36, 19), False)]),
        pose(corps=(18, 16.5, 11, 5), bosse=(25, 12, 5, 3.5), tete=(27, 11),
             pattes=[patte((11, 19), (14, 23), (16, 26), True), patte((25, 19), (22, 23), (20, 26), True),
                     patte((13, 19), (16, 23), (18, 27), False), patte((27, 19), (24, 23), (22, 27), False)]),
        pose(corps=(18, 17.5, 10, 5.5), bosse=(24, 13, 5, 3.5), tete=(27, 12),
             pattes=quatre(-1, 1, 1, -1, haut=20)),
    ],
    "dresse": [pose(corps=(18, 15, 6, 9), bosse=(19, 8, 4.5, 3.5), tete=(16, 0), sorte="normale", pattes=DRESSE_PATTES,
                    dresse=True),
               pose(corps=(18, 15, 6, 9), bosse=(19, 8, 4.5, 3.5), tete=(16, 1), sorte="haut", pattes=DRESSE_PATTES,
                    dresse=True)],
    "grogne": [pose(corps=(18, 17, 10, 5.5), bosse=(24, 12.5, 5, 3.5), tete=(27, 13), sorte="grogne",
                    pattes=quatre(-1, 0, 2, 3)),
               pose(corps=(18, 17.3, 10, 5.5), bosse=(24, 12.8, 5, 3.5), tete=(27, 14), sorte="grogne",
                    pattes=quatre(-1, 0, 2, 3))],
    "patte": [
        pose(corps=(17, 15, 9, 6), bosse=(22, 10, 5, 3.5), tete=(25, 6),
             pattes=[patte((11, 19), (10, 23.5), (10.5, 27), True), patte((23, 16), (25, 20), (26, 23), True),
                     patte((13, 19), (13, 23.5), (13.5, 27), False), patte((25, 14), (27, 10), (29, 8), False)]),
        pose(corps=(18, 16, 10, 5.5), bosse=(24, 11, 5, 3.5), tete=(27, 9),
             pattes=[patte((11, 19), (10, 23.5), (10.5, 27), True), patte((25, 18), (27, 22), (28, 26), True),
                     patte((13, 19), (13, 23.5), (13.5, 27), False), patte((27, 16), (32, 17), (37, 18), False)]),
        pose(corps=(18, 16.5, 10, 5.5), bosse=(24, 12, 5, 3.5), tete=(27, 10), pattes=quatre(0, 0, 0, 3)),
    ],
    "mange": [pose(corps=(17, 16.5, 10, 5.5), bosse=(22, 12, 5, 3.5), tete=(25, 16), pattes=quatre(0, 0, -1, -1)),
              pose(corps=(17, 16.5, 10, 5.5), bosse=(22, 12, 5, 3.5), tete=(25, 17), pattes=quatre(0, 0, -1, -1))],
    "peche": [
        pose(corps=(17, 15.5, 9, 6), bosse=(22, 11, 5, 3.5), tete=(25, 10),
             pattes=[patte((11, 19), (10, 23.5), (10.5, 27), True), patte((23, 17), (25, 21), (26, 24), True),
                     patte((13, 19), (13, 23.5), (13.5, 27), False), patte((25, 15), (28, 12), (31, 12), False)]),
        pose(corps=(17, 16.5, 10, 5.5), bosse=(22, 12, 5, 3.5), tete=(25, 13),
             pattes=[patte((11, 19), (10, 23.5), (10.5, 27), True), patte((23, 18), (25, 22), (26, 26), True),
                     patte((13, 19), (13, 23.5), (13.5, 27), False), patte((25, 18), (29, 23), (32, 27), False)]),
    ],
    "dort": [pose(corps=(17, 22, 11, 4.5), bosse=(22, 19, 5, 3), tete=(25, 20), sorte="dort",
                  pattes=[patte((24, 25), (28, 26), (32, 26.5), False)])],
    # Mort (fiche docs/fiches/chasse.md) : couché sur le flanc, œil fermé, pattes raides tendues.
    "mort": [pose(corps=(16, 23, 11, 4.2), bosse=(21, 20.5, 5, 2.8), tete=(25, 20.5), sorte="dort",
                  pattes=[patte((8, 25), (5, 26), (2, 26.5), True), patte((22, 25), (28, 25.5), (33, 25.5), True),
                          patte((10, 26), (6, 27), (3, 27), False), patte((23, 26), (29, 27), (35, 27), False)])],
}


POSES["marche"] = marche_6()


def trait(a, b, ep=1.0):
    pts = set()
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 3) + 1
    for i in range(n + 1):
        t = i / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        r = ep / 2
        for dx in range(-3, 4):
            for dy in range(-3, 4):
                if (dx * dx + dy * dy) ** 0.5 <= r + 0.01:
                    pts.add((round(x + dx), round(y + dy)))
    return pts


def ovale(cx, cy, rx, ry):
    return {(x, y) for x in range(L) for y in range(HT) if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1}


def dessiner(p):
    c = {}
    def peindre(pts, col):
        for pt in pts:
            if 0 <= pt[0] < L and 0 <= pt[1] < HT:
                c[pt] = col

    def une_patte(hanche, genou, pied, loin):
        peindre(trait(hanche, genou, 5.2), ECORCE if loin else KRAFT)
        peindre(trait(genou, pied, 4.2), ECORCE if loin else KRAFT)
        if not loin:
            peindre({pt for pt in trait(hanche, genou, 5.2) if pt[0] <= round(hanche[0]) - 2}, ECORCE)   # l'ombre
        px, py = round(pied[0]), round(pied[1])
        if loin:
            return
        peindre({(px + 2, py), (px + 3, py)}, GRIFFE)   # les griffes

    for pa in p["pattes"]:
        if pa[3]:
            une_patte(*pa)
    cx, cy, rx, ry = p["corps"]
    corps = ovale(cx, cy, rx, ry)
    peindre(corps, KRAFT)
    bx, by, brx, bry = p["bosse"]
    bosse = ovale(bx, by, brx, bry)
    peindre(bosse, KRAFT)
    tout = corps | bosse
    # Ombres et lumières : le dessus plus clair (le soleil), le ventre et l'arrière sombres.
    if p["dresse"]:
        peindre({(x, y) for (x, y) in tout if x <= cx - rx * 0.4}, ECORCE)
        peindre({(x, y) for (x, y) in tout if x >= cx + rx * 0.3 and y < cy}, BOIS)
    else:
        haut = {}
        for (x, y) in tout:
            haut[x] = min(haut.get(x, 99), y)
        peindre({(x, y) for (x, y) in tout if y <= haut[x] + 1 and x > cx - rx * 0.7}, BOIS)
        peindre({(x, y) for (x, y) in corps if y >= cy + ry * 0.45}, ECORCE)
        peindre({(x, y) for (x, y) in corps if x <= cx - rx * 0.8}, ECORCE)
    # Le poil : quelques mèches plus claires, et une frange sous le ventre.
    for (x, y) in sorted(tout):
        if (x * 7 + y * 3) % 11 == 0 and c.get((x, y)) == KRAFT:
            peindre({(x, y)}, BOIS)
    if not p["dresse"]:
        for x in range(int(cx - rx * 0.5), int(cx + rx * 0.5)):
            if x % 2 == 1:
                bas = max((y for (xx, y) in corps if xx == x), default=None)
                if bas is not None:
                    peindre({(x, bas + 1)}, ECORCE)
    for pa in p["pattes"]:
        if not pa[3]:
            une_patte(*pa)
    tete = TETES[p["sorte"]]
    tx, ty = p["tete"]
    # Le cou épais qui relie la bosse à la tête.
    peindre(trait((bx + brx * 0.3, by + 1), (tx + 2.5, ty + len(tete) - 3), 5.5), KRAFT)
    for y, ligne in enumerate(tete):
        for x, lettre in enumerate(ligne):
            if lettre != ".":
                peindre({(round(tx) + x, round(ty) + y)}, COULEURS[lettre])
    image = Image.new("RGBA", (L, HT))
    contour = Image.new("RGBA", (L, HT))
    for (x, y), col in c.items():
        image.putpixel((x, y), col)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            v = (x + dx, y + dy)
            if v not in c and 0 <= v[0] < L and 0 <= v[1] < HT:
                contour.putpixel(v, ENCRE)
    contour.alpha_composite(image)
    return contour


def main():
    ecrire = "--apercu" not in sys.argv
    planches = {}
    for nom, poses in POSES.items():
        planche = Image.new("RGBA", (L * len(poses), HT))
        for i, p in enumerate(poses):
            planche.alpha_composite(dessiner(p), (i * L, 0))
        planches[nom] = planche
    if ecrire:
        for dossier in (SORTIE, JEU):
            os.makedirs(dossier, exist_ok=True)
            for nom, planche in planches.items():
                planche.save(os.path.join(dossier, f"ours_{nom}.png"))
    os.makedirs(SORTIE, exist_ok=True)
    noms = list(POSES)
    lignes = [noms[:4], noms[4:]]
    apercu = Image.new("RGBA", (L * 12 + 24, HT * 2 + 12), H("5D7052"))
    for r, groupe in enumerate(lignes):
        x = 2
        for nom in groupe:
            apercu.alpha_composite(planches[nom], (x, 4 + r * (HT + 4)))
            x += planches[nom].width + 2
    apercu.resize((apercu.width * 3, apercu.height * 3), Image.NEAREST).save(os.path.join(SORTIE, "apercu_ours.png"))
    gros = Image.new("RGBA", (L * 3, HT), H("5D7052"))
    for i, (nom, k) in enumerate((("marche", 0), ("dresse", 0), ("grogne", 0))):
        gros.alpha_composite(dessiner(POSES[nom][k]), (i * L, 0))
    gros.resize((gros.width * 8, gros.height * 8), Image.NEAREST).save(os.path.join(SORTIE, "gros_plan_ours.png"))


if __name__ == "__main__":
    main()
