"""Génère le cerf (avec bois) et la biche, de profil tourné vers la droite (style du héros : aplats, contour encre).

Usage : python3 art/outils/generer_cerf.py            (écrit les planches)
        python3 art/outils/generer_cerf.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/personnages/cerf/<cerf|biche>/<modele>_<animation>.png    cases de 32 × 26, sol en y = 25
  art/export/personnages/cerf/apercu_cerf.png                          aperçu agrandi
Animations : repos (2), marche (6, fiche cycle_marche.md), broute (2), alerte (1), pied (2), course (4), couche (1), mort (1).
Fiche : docs/fiches/cerf.md

Chaque pose est faite de formes simples (corps ovale, cou, tête, pattes, queue, bois) ; le contour encre est
ajouté tout autour. Pour changer une pose, modifie ses chiffres dans POSES puis relance.
"""
import math
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "cerf")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "faune", "cerf")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, SABLE, PAPIER, CARAMEL, KRAFT, BOIS = H("2A2620"), H("E3CD8B"), H("F9F6EF"), H("C18845"), H("8F6243"), H("E3CD8B")
L, HT = 32, 26

# Une pose (cerf tourné vers la droite ; la biche est la même pose, plus petite et sans bois) :
#   corps (cx, cy, rx, ry) ; cou (de, vers) ; tete (cx, cy) ; pattes : [(haut, bas)] ; queue (x, y) ; oreille (x, y)
def pose(corps=(14, 15, 7.5, 3.6), cou=((20, 13), (23, 8)), tete=(24.5, 7.5), pattes=None, queue=(6, 13),
         oreille=(23, 5), museau=1.0, couche=False, mort=False):
    if pattes is None:
        pattes = [((9, 17), (9, 25)), ((11, 17), (11, 25)), ((18, 17), (18, 25)), ((20, 17), (20, 25))]
    return {"corps": corps, "cou": cou, "tete": tete, "pattes": pattes, "queue": queue, "oreille": oreille,
            "museau": museau, "couche": couche, "mort": mort}


def patte_au_pas(hanche, phase, avant, pas=2.5, leve_max=3.0):
    """Une patte pendant la marche (fiche docs/fiches/cycle_marche.md) : (hanche, genou, sabot). phase de 0 à 1 :
    de 0 à 0,5 le sabot est posé et recule sous le corps ; de 0,5 à 1 il se lève haut (pas fins du cerf), se replie et
    revient vers l'avant."""
    hx, hy = hanche
    if phase < 0.5:
        decale, leve = pas - 4 * pas * phase, 0.0
    else:
        t = (phase - 0.5) / 0.5
        decale, leve = -pas + 2 * pas * t, leve_max * math.sin(math.pi * t)
    pied = (hx + decale - (0.6 * leve if avant else 0.0), 25 - leve)
    genou = ((hx + pied[0]) / 2 + (0.7 * leve if avant else -0.7 * leve), (hy + pied[1]) / 2 + 0.3)
    return (hanche, genou, pied)


def marche_6():
    """Les 6 images de la marche : pattes en diagonale (avant proche avec arrière loin, puis l'inverse), le corps en
    haut quand les pattes d'appui passent sous lui, la tête (et les bois) qui descend à chaque pose, la queue qui bat."""
    images = []
    for i in range(6):
        ph = i / 6
        dy = -1 if i in (1, 4) else 0      # le corps monte d'1 pixel
        tete = 1 if i in (0, 3) else 0     # la tête descend d'1 pixel à chaque pose
        q = -1 if i % 3 == 1 else 0        # la queue bat d'1 pixel
        pattes = [patte_au_pas((9, 17 + dy), ph, False),               # arrière, côté loin
                  patte_au_pas((11, 17 + dy), (ph + 0.5) % 1, False),  # arrière, côté proche
                  patte_au_pas((18, 17 + dy), (ph + 0.5) % 1, True),   # avant, côté loin
                  patte_au_pas((20, 17 + dy), ph, True)]               # avant, côté proche
        images.append(pose(corps=(14, 15 + dy, 7.5, 3.6), cou=((20, 13 + dy), (23, 8 + dy + tete)),
                           tete=(24.5, 7.5 + dy + tete), oreille=(23, 5 + dy + tete), queue=(6, 13 + dy + q),
                           pattes=pattes))
    return images


def bas(cou, tete, dy):
    return ((cou[0][0], cou[0][1]), (cou[1][0] + 1, cou[1][1] + dy)), (tete[0] + 1, tete[1] + dy)


C1, T1 = bas(((20, 13), (23, 8)), (24.5, 7.5), 9)
POSES = {
    "repos": [pose(), pose(oreille=(22, 5))],
    "marche": None,   # (rempli juste après : marche_6())
    "broute": [pose(cou=C1, tete=T1, oreille=(23, 14)), pose(cou=C1, tete=(T1[0], T1[1] + 0.6), oreille=(23, 14))],
    "alerte": [pose(cou=((20, 12), (22, 6)), tete=(23, 5), oreille=(22, 2), queue=(6, 12))],
    "pied": [pose(pattes=[((9, 17), (9, 25)), ((11, 17), (11, 25)), ((18, 17), (18, 23)), ((20, 17), (20, 25))]),
             pose(pattes=[((9, 17), (9, 25)), ((11, 17), (11, 25)), ((18, 17), (18, 25)), ((20, 17), (20, 25))])],
    "course": [
        pose(corps=(14, 14, 7.5, 3.3), pattes=[((9, 16), (5, 22)), ((11, 16), (7, 23)), ((18, 16), (23, 20)), ((20, 16), (25, 19))]),
        pose(corps=(14, 12, 8, 3.0), cou=((20, 11), (24, 7)), tete=(25.5, 6.5), oreille=(24, 4),
             pattes=[((9, 14), (3, 17)), ((11, 14), (5, 18)), ((18, 14), (25, 17)), ((20, 14), (27, 16))]),
        pose(corps=(14, 14, 7.5, 3.3), pattes=[((9, 16), (11, 23)), ((11, 16), (13, 24)), ((18, 16), (16, 23)), ((20, 16), (18, 24))]),
        pose(corps=(14, 16, 7, 3.6), cou=((20, 14), (23, 9)), tete=(24.5, 8.5), oreille=(23, 6),
             pattes=[((9, 18), (8, 25)), ((11, 18), (12, 25)), ((18, 18), (17, 25)), ((20, 18), (21, 25))]),
    ],
    "couche": [pose(corps=(14, 21, 8, 3.2), cou=((20, 20), (22, 15)), tete=(23.5, 14.5), oreille=(22, 12),
                    pattes=[((7, 23), (4, 24)), ((19, 23), (23, 24))], queue=(6, 20), couche=True)],
    # Mort (fiche docs/fiches/chasse.md) : couché sur le flanc, la tête posée au sol, œil fermé, pattes raides.
    "mort": [pose(corps=(13, 21, 8, 3.0), cou=((19, 21), (23, 22.5)), tete=(25, 23), oreille=(23, 20.5),
                  pattes=[((7, 22.5), (1, 23.5)), ((18, 22.5), (27, 23.5)), ((8, 23.5), (2, 25)), ((17, 23.5), (26, 25))],
                  queue=(5, 20), mort=True)],
}
# Les bois du cerf : des traits partant du haut de la tête (relatifs à la tête).
BOIS_TRAITS = [((0, -2), (-2, -6)), ((-2, -6), (-4, -8)), ((-2, -6), (-1, -9)), ((-1, -4), (-4, -5)),
               ((1, -2), (2, -6)), ((2, -6), (1, -9)), ((2, -6), (4, -8))]


POSES["marche"] = marche_6()


def trait(a, b, epaisseur=1.0):
    points = set()
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 2) + 1
    for i in range(n + 1):
        t = i / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        r = epaisseur / 2
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                if abs(dx) <= r and abs(dy) <= r:
                    points.add((round(x + dx), round(y + dy)))
    return points


def ovale(cx, cy, rx, ry):
    return {(x, y) for x in range(L) for y in range(HT) if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1}


def dessiner(p, biche):
    k = 0.82 if biche else 1.0
    def e(pt):   # la biche : plus petite, posée au même sol
        return (14 + (pt[0] - 14) * k, 25 - (25 - pt[1]) * k)
    couleurs = {}
    def peindre(points, c):
        for pt in points:
            if 0 <= pt[0] < L and 0 <= pt[1] < HT:
                couleurs[pt] = c
    cx, cy = e(p["corps"][:2])
    for i, patte in enumerate(p["pattes"]):
        # Les pattes du côté loin (2e et 4e) en kraft, plus sombres : on distingue les quatre.
        # Une patte : (haut, bas), ou (haut, genou, bas) pour la marche, qui plie.
        loin = i % 2 == 0 and len(p["pattes"]) == 4
        for a, b in zip(patte[:-1], patte[1:]):
            peindre(trait(e(a), e(b), 1.6 if not biche else 1.2), KRAFT if loin else CARAMEL)
        b = e(patte[-1])
        if not p["couche"]:
            peindre({(round(b[0]), round(b[1]))}, ENCRE)   # le sabot
    peindre(ovale(cx, cy, p["corps"][2] * k, p["corps"][3] * k), CARAMEL)
    peindre({(x, y) for (x, y) in ovale(cx, cy + 1.2 * k, p["corps"][2] * k * 0.8, p["corps"][3] * k * 0.5) if y >= cy + 1}, SABLE)  # ventre
    peindre(trait(e(p["cou"][0]), e(p["cou"][1]), 3.0 * k), CARAMEL)
    tx, ty = e(p["tete"])
    peindre(ovale(tx, ty, 2.3 * k, 1.8 * k), CARAMEL)
    museau = (tx + 2.2 * k, ty + 0.8 * k)
    peindre(trait((tx, ty + 0.5), museau, 1.6 * k), CARAMEL)
    ox, oy = e(p["oreille"])
    peindre(trait((tx - 0.5, ty - 1), (ox - 1, oy), 1.2), CARAMEL)
    q = e(p["queue"])
    peindre({(round(q[0]), round(q[1])), (round(q[0]), round(q[1]) + 1)}, PAPIER)   # la queue claire (miroir)
    peindre({(round(q[0]) + 1, round(q[1]) + 1)}, SABLE)
    if not biche:
        for a, b in BOIS_TRAITS:
            peindre(trait((tx + a[0], ty + a[1]), (tx + b[0], ty + b[1]), 1.0), BOIS)
    image = Image.new("RGBA", (L, HT))
    for (x, y), c in couleurs.items():
        image.putpixel((x, y), c)
    # Contour encre tout autour.
    contour = Image.new("RGBA", (L, HT))
    for (x, y) in couleurs:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            v = (x + dx, y + dy)
            if v not in couleurs and 0 <= v[0] < L and 0 <= v[1] < HT:
                contour.putpixel(v, ENCRE)
    contour.alpha_composite(image)
    image = contour
    # L'œil (fermé : un petit trait), le nez.
    image.putpixel((round(tx + 0.5), round(ty - 0.5)), ENCRE)
    if p["mort"]:
        image.putpixel((round(tx - 0.5), round(ty - 0.5)), ENCRE)
    image.putpixel((min(L - 1, round(museau[0] + 0.5)), round(museau[1])), ENCRE)
    return image


def main():
    ecrire = "--apercu" not in sys.argv
    planches = {}
    for modele in ("cerf", "biche"):
        for nom, poses in POSES.items():
            planche = Image.new("RGBA", (L * len(poses), HT))
            for i, p in enumerate(poses):
                planche.alpha_composite(dessiner(p, modele == "biche"), (i * L, 0))
            planches[(modele, nom)] = planche
    if ecrire:
        for (modele, nom), planche in planches.items():
            for dossier in (os.path.join(SORTIE, modele), os.path.join(JEU, modele)):
                os.makedirs(dossier, exist_ok=True)
                planche.save(os.path.join(dossier, f"{modele}_{nom}.png"))
    os.makedirs(SORTIE, exist_ok=True)
    apercu = Image.new("RGBA", (L * 19 + 32, HT * 2 + 12), H("5D7052"))
    for r, modele in enumerate(("cerf", "biche")):
        x = 2
        for nom in POSES:
            apercu.alpha_composite(planches[(modele, nom)], (x, 4 + r * (HT + 4)))
            x += planches[(modele, nom)].width + 2
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(SORTIE, "apercu_cerf.png"))


if __name__ == "__main__":
    main()
