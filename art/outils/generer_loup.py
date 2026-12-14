"""Génère le loup, de profil tourné vers la droite (style du héros : aplats, contour encre).

Usage : python3 art/outils/generer_loup.py            (écrit les planches)
        python3 art/outils/generer_loup.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/personnages/loup/loup_<animation>.png   cases de 32 × 20, sol en y = 19
  art/export/personnages/loup/apercu_loup.png        aperçu agrandi (jour, et nuit avec les yeux qui brillent)
Animations : marche (6, fiche cycle_marche.md), course (4 : trot, charge, fuite), assis (1), hurle (2), gronde (2), dort (1), mort (1).
Fiche : docs/fiches/loup.md

La tête est dessinée pixel par pixel (TETES, une lettre = une couleur) ; le corps, les pattes et la queue sont
des formes simples ombrées (dos sombre, flancs gris, poitrail et ventre clairs, franges de poils).
Le contour encre est ajouté autour de tout. Les pattes du côté loin sont plus sombres.
"""
import os
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "loup")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "faune", "loup")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, SOMBRE, TAUPE, GRIS = H("2A2620"), H("4A4640"), H("6A645A"), H("8A8378")
CLAIR, CREME, ABRICOT, PAPIER, KRAFT = H("B3AC9E"), H("DBC8B0"), H("F0BE86"), H("F9F6EF"), H("6E4A38")
COULEURS = {"k": ENCRE, "d": SOMBRE, "t": TAUPE, "g": GRIS, "c": CLAIR, "f": CREME, "e": ABRICOT, "w": PAPIER,
            "r": KRAFT}
L, HT = 32, 20

# Les têtes, vues de profil vers la droite. « . » = vide ; « e » = l'œil (il brille la nuit).
TETES = {
    "normale": [
        ".d..d.......",
        ".dd.dt......",
        "dttttgt.....",
        "tdgegggtt...",
        "tggggggggggk",
        ".cggkfffff..",
        "..cfff......",
        "...cc.......",
    ],
    "course": [   # oreilles couchées vers l'arrière
        "dd..........",
        "tdd.........",
        "dttttgt.....",
        "tdgegggtt...",
        "tggggggggggk",
        ".cggkfffff..",
        "..cfff......",
        "...cc.......",
    ],
    "hurle": [    # museau levé vers le ciel, gueule ouverte
        "........k",
        ".......gk",
        "......ggr",
        "dd...ggff",
        "tdd.geg..",
        "tttgggg..",
        "tttggcf..",
        "ttdgccf..",
        ".tccff...",
    ],
    "gronde": [   # tête basse, oreilles plaquées, babines retroussées
        "dd..........",
        "tdd.........",
        "ttgggt......",
        "tdkekgggt...",
        "tgggggkggggk",
        ".cgrwwwwr...",
        "..cfwfwf....",
        "...ccc......",
    ],
    "dort": [     # posée au sol, œil fermé
        ".d.d.......",
        "dtdt.......",
        "tttttgt....",
        "tdgkkgggggk",
        "tcccffffff.",
        ".ccc.......",
    ],
}


def pattes_marche(a, b, c, d):
    """Pattes (hanche, genou ou jarret, pied, loin) ; a..d : décalage des pieds, pour la marche."""
    return [((9, 11), (7.5 + a * 0.5, 15.5), (8.5 + a, 19), True), ((17, 11), (17 + c * 0.5, 15.5), (17 + c, 19), True),
            ((10, 11), (8.5 + b * 0.5, 15.5), (9.5 + b, 19), False), ((18, 11), (18 + d * 0.5, 15.5), (18 + d, 19), False)]


def patte_au_pas(hanche, phase, avant, loin, pas=3.0, leve_max=3.0):
    """Une patte pendant la marche (fiche docs/fiches/cycle_marche.md). phase de 0 à 1 :
    de 0 à 0,5 le pied est posé et recule sous le corps (de +pas à −pas) ; de 0,5 à 1 il se lève, se replie
    et revient vers l'avant. avant : patte avant (le bas se replie vers l'arrière, comme un poignet) ou arrière
    (le jarret ressort vers l'arrière)."""
    import math
    hx, hy = hanche
    if phase < 0.5:
        decale, leve = pas - 4 * pas * phase, 0.0
    else:
        t = (phase - 0.5) / 0.5
        decale, leve = -pas + 2 * pas * t, leve_max * math.sin(math.pi * t)
    pied = (hx - 0.5 + decale - (0.6 * leve if avant else 0.0), 19 - leve)
    genou = ((hx + pied[0]) / 2 + (0.7 * leve if avant else -0.7 * leve), (hy + pied[1]) / 2 + 0.3)
    return (hanche, genou, pied, loin)


def marche_6():
    """Les 6 images de la marche : pattes en diagonale (avant gauche avec arrière droite, puis l'inverse),
    le corps en haut quand les pattes d'appui passent sous lui, la tête qui descend à chaque pose, la queue qui
    oscille."""
    import math
    images = []
    for i in range(6):
        ph = i / 6
        haut = -1 if i in (1, 4) else 0            # le corps monte d'1 pixel
        tete = 1 if i in (0, 3) else 0             # la tête descend d'1 pixel à chaque pose
        q = round(math.sin(2 * math.pi * ph))      # la queue oscille d'1 pixel
        dy = haut
        pattes = [
            patte_au_pas((9, 11 + dy), (ph + 0.5) % 1, False, True),    # arrière, côté loin
            patte_au_pas((17, 11 + dy), ph, True, True),                # avant, côté loin
            patte_au_pas((10, 11 + dy), ph, False, False),              # arrière, côté proche
            patte_au_pas((18, 11 + dy), (ph + 0.5) % 1, True, False),   # avant, côté proche
        ]
        images.append(pose(corps=(13.5, 9.5 + dy, 6.5, 3.0), tete=(19, 2 + dy + tete),
                           queue=((7, 8 + dy), (4.5, 11 + dy + q * 0.5), (4, 14 + dy + q)), pattes=pattes))
    return images


def pose(corps=(13.5, 9.5, 6.5, 3.0), tete=(19, 2), sorte="normale", queue=((7, 8), (4.5, 11), (4, 14)),
         pattes=None, herisse=0):
    return dict(corps=corps, tete=tete, sorte=sorte, queue=queue,
                pattes=pattes if pattes is not None else pattes_marche(0, 0, 0, 0), herisse=herisse)


ASSIS_PATTES = [((11, 15), (13, 17), (15, 19), True), ((17, 10), (17, 15), (17.5, 19), True),
                ((10, 15), (12, 17), (14, 19), False), ((18, 10), (18.5, 15), (19, 19), False)]

POSES = {
    "marche": None,   # (rempli juste après : marche_6())
    "course": [
        pose(corps=(13.5, 10.5, 7, 2.8), tete=(20, 4), sorte="course", queue=((7, 9), (3.5, 10), (1, 11)),
             pattes=[((9, 12), (6, 15), (3, 17), True), ((17, 12), (20, 15), (23, 16), True),
                     ((10, 12), (7, 15), (4.5, 18), False), ((18, 12), (21, 14), (24.5, 15), False)]),
        pose(corps=(13.5, 9.5, 7.5, 2.6), tete=(20.5, 3), sorte="course", queue=((7, 8), (3.5, 8), (1, 8)),
             pattes=[((9, 11), (5, 13), (2, 14), True), ((17, 11), (21, 13), (25, 13), True),
                     ((10, 11), (6, 13), (3, 15), False), ((18, 11), (22, 12), (26, 12), False)]),
        pose(corps=(13.5, 10.5, 7, 2.8), tete=(20, 4), sorte="course", queue=((7, 9), (3.5, 10), (1, 11)),
             pattes=[((9, 12), (11, 15), (12, 18), True), ((17, 12), (16, 15), (14.5, 18), True),
                     ((10, 12), (12, 15), (13.5, 19), False), ((18, 12), (17, 16), (16, 19), False)]),
        pose(corps=(13.5, 11.5, 6.5, 3.0), tete=(19.5, 5), sorte="course", queue=((7, 10), (4, 12), (2, 13)),
             pattes=[((9, 13), (7.5, 16), (7, 19), True), ((17, 13), (18, 16), (19, 19), True),
                     ((10, 13), (10, 16), (11, 19), False), ((18, 13), (17, 16), (16.5, 19), False)]),
    ],
    "assis": [pose(corps=(14, 13, 4.5, 4.0), tete=(15, 1), queue=((10, 17), (6, 18.5), (3, 18.5)), pattes=ASSIS_PATTES)],
    "hurle": [pose(corps=(14, 13, 4.5, 4.0), tete=(15, 0), sorte="hurle", queue=((10, 17), (6, 18.5), (3, 18.5)),
                   pattes=ASSIS_PATTES),
              pose(corps=(14, 13, 4.5, 4.0), tete=(15, 0.5), sorte="hurle", queue=((10, 17), (6, 18.5), (3, 18.5)),
                   pattes=ASSIS_PATTES)],
    "gronde": [pose(corps=(13.5, 12, 6.5, 2.8), tete=(19, 8), sorte="gronde", queue=((7, 10.5), (4, 11), (2, 11.5)),
                    pattes=[((9, 13.5), (7, 16.5), (7, 19), True), ((17, 13.5), (18.5, 16.5), (19, 19), True),
                            ((10, 13.5), (8.5, 16.5), (8.5, 19), False), ((18, 13.5), (19.5, 16.5), (20.5, 19), False)],
                    herisse=1),
               pose(corps=(13.5, 12.3, 6.5, 2.8), tete=(19, 8.5), sorte="gronde", queue=((7, 10.5), (4, 11), (2, 11)),
                    pattes=[((9, 13.5), (7, 16.5), (7, 19), True), ((17, 13.5), (18.5, 16.5), (19, 19), True),
                            ((10, 13.5), (8.5, 16.5), (8.5, 19), False), ((18, 13.5), (19.5, 16.5), (20.5, 19), False)],
                    herisse=2)],
    "dort": [pose(corps=(14, 16, 7.5, 2.8), tete=(19, 13), sorte="dort", queue=((7, 17), (10, 19), (16, 19)),
                  pattes=[((19, 17.5), (22, 18.5), (25, 18.5), False)])],
    # Mort (fiche docs/fiches/chasse.md) : couché sur le flanc, œil fermé, pattes raides tendues, queue à plat.
    "mort": [pose(corps=(13, 15, 7.5, 2.6), tete=(19, 12.5), sorte="dort", queue=((6, 15.5), (3, 16.5), (0.5, 17)),
                  pattes=[((8, 16.5), (5, 17.5), (2, 18), True), ((18, 16.5), (22, 17), (26, 17), True),
                          ((9, 17), (6, 18.5), (3, 19), False), ((17, 17.5), (21, 18.5), (25, 19), False)])],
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

    def patte(hanche, genou, pied, loin):
        fonce = SOMBRE if loin else TAUPE
        peindre(trait(hanche, genou, 2.2), fonce if loin else GRIS)   # la cuisse, épaisse
        peindre(trait(genou, pied, 1.0), fonce)                       # le bas de la patte, fin
        peindre({(round(pied[0]), round(pied[1]))}, TAUPE if loin else CLAIR)   # le pied
        peindre({(round(pied[0]) + 1, round(pied[1]))}, TAUPE if loin else CLAIR)

    # 1. Les pattes du côté loin, la queue (derrière le corps).
    for (hanche, genou, pied, loin) in p["pattes"]:
        if loin:
            patte(hanche, genou, pied, loin)
    q0, q1, q2 = p["queue"]
    peindre(trait(q0, q1, 3.0), TAUPE)
    peindre(trait(q1, q2, 2.4), TAUPE)
    peindre({pt for pt in trait(q0, q1, 3.0) if pt[1] <= min(q0[1], q1[1]) + 0.5}, SOMBRE)   # le dessus, sombre
    peindre(trait(q2, q2, 2.0), SOMBRE)   # le bout de la queue, foncé
    # 2. Le corps : flancs gris, dos sombre (la « selle »), ventre clair frangé.
    cx, cy, rx, ry = p["corps"]
    corps = ovale(cx, cy, rx, ry)
    peindre(corps, GRIS)
    peindre({(x, y) for (x, y) in corps if y < cy - ry * 0.25}, TAUPE)
    peindre({(x, y) for (x, y) in corps if y < cy - ry * 0.6 and x < cx + rx * 0.5}, SOMBRE)
    ventre = {(x, y) for (x, y) in corps if y >= cy + ry * 0.45}
    peindre(ventre, CLAIR)
    for x in range(int(cx - rx * 0.4), int(cx + rx * 0.5)):   # la frange de poils sous le ventre
        if x % 2 == 0:
            bas = max((y for (xx, y) in corps if xx == x), default=None)
            if bas is not None:
                peindre({(x, bas + 1)}, CLAIR)
    peindre(ovale(cx - rx * 0.6, cy + 0.3, 2.8, 2.6), GRIS)   # la cuisse arrière (croupe)
    peindre({(x, y) for (x, y) in ovale(cx - rx * 0.6, cy + 0.3, 2.8, 2.6) if y < cy - 1}, TAUPE)
    if p["herisse"]:   # les poils dressés sur le dos (grognement)
        haut = min(y for (_, y) in corps)
        for x in range(int(cx - rx * 0.5), int(cx + rx * 0.7)):
            if (x + p["herisse"]) % 2 == 0:
                peindre({(x, haut - 1)}, SOMBRE)
    # 3. Le cou et la collerette claire (du poitrail au menton).
    tete = TETES[p["sorte"]]
    tx, ty = p["tete"]
    cou_haut = (tx + 2.5, ty + len(tete) - 3)
    epaule = (cx + rx * 0.55, cy - 0.5)
    peindre(trait(epaule, cou_haut, 4.2), GRIS)
    peindre({pt for pt in trait(epaule, cou_haut, 4.2) if pt[1] <= min(epaule[1], cou_haut[1]) + 1}, TAUPE)
    poitrail = (cx + rx * 0.85, cy + 1)
    peindre(trait(poitrail, (tx + 3, ty + len(tete) - 1.5), 2.0), CLAIR)
    peindre({(round(poitrail[0]) + 1, round(poitrail[1]) + 1), (round(poitrail[0]), round(poitrail[1]) + 2)}, CLAIR)
    # 4. Les pattes du côté proche (devant le corps).
    for (hanche, genou, pied, loin) in p["pattes"]:
        if not loin:
            patte(hanche, genou, pied, loin)
    # 5. La tête, pixel par pixel.
    for y, ligne in enumerate(tete):
        for x, lettre in enumerate(ligne):
            if lettre != ".":
                peindre({(round(tx) + x, round(ty) + y)}, COULEURS[lettre])
    # 6. Le contour encre (seulement à l'extérieur).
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


def oeil(p):
    """Où est l'œil (pour les yeux qui brillent la nuit, dessinés par le jeu) : (x, y) dans la case."""
    for y, ligne in enumerate(TETES[p["sorte"]]):
        if "e" in ligne:
            return (round(p["tete"][0]) + ligne.index("e"), round(p["tete"][1]) + y)
    return None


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
                planche.save(os.path.join(dossier, f"loup_{nom}.png"))
    print({nom: [oeil(p) for p in poses] for nom, poses in POSES.items()})
    os.makedirs(SORTIE, exist_ok=True)
    apercu = Image.new("RGBA", (L * 15 + 32, HT * 2 + 12), H("5D7052"))
    x = 2
    for nom in POSES:
        apercu.alpha_composite(planches[nom], (x, 4))
        nuit = Image.new("RGBA", planches[nom].size, H("1E2620"))
        sombre = planches[nom].copy()
        for yy in range(sombre.height):
            for xx in range(sombre.width):
                r, g, b, a = sombre.getpixel((xx, yy))
                if a:
                    sombre.putpixel((xx, yy), (r // 4, g // 4, b // 4, a))
        nuit.alpha_composite(sombre)
        for i, p in enumerate(POSES[nom]):
            o = oeil(p)
            if o:
                nuit.putpixel((i * L + o[0], o[1]), ABRICOT)
                nuit.putpixel((i * L + o[0] - 1, o[1]), (240, 190, 134, 150))
        apercu.alpha_composite(nuit, (x, HT + 8))
        x += planches[nom].width + 2
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(SORTIE, "apercu_loup.png"))
    # Un gros plan de la marche et du grognement, pour juger le détail.
    gros = Image.new("RGBA", (L * 3, HT), H("5D7052"))
    gros.alpha_composite(dessiner(POSES["marche"][0]), (0, 0))
    gros.alpha_composite(dessiner(POSES["gronde"][0]), (L, 0))
    gros.alpha_composite(dessiner(POSES["hurle"][0]), (2 * L, 0))
    gros.resize((gros.width * 10, gros.height * 10), Image.NEAREST).save(os.path.join(SORTIE, "gros_plan_loup.png"))


if __name__ == "__main__":
    main()
