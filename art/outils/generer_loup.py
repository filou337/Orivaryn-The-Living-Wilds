"""Génère le loup, de profil tourné vers la droite (style du héros : aplats, contour encre).

Usage : python3 art/outils/generer_loup.py            (écrit les planches)
        python3 art/outils/generer_loup.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/personnages/loup/loup_<animation>.png   cases de 32 × 20, sol en y = 19
  art/export/personnages/loup/apercu_loup.png        aperçu agrandi (jour, et nuit avec les yeux qui brillent)
Animations : marche (4), course (4 : trot, charge, fuite), assis (1), hurle (2), gronde (2), dort (1).
Fiche : docs/fiches/loup.md

Formes simples (corps, cou, tête, museau, oreilles, pattes, queue touffue) ; le contour encre est ajouté autour.
Pelage taupe, dos et queue gris foncé, ventre et museau sable, œil abricot (il brille la nuit : dessiné par le jeu).
"""
import os
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "personnages", "loup")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "faune", "loup")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, SABLE, TAUPE, FONCE, ABRICOT = H("2A2620"), H("E3CD8B"), H("6A645A"), H("4A4640"), H("F0BE86")
L, HT = 32, 20


def pose(corps=(13, 11, 7, 2.8), tete=(22, 8), museau=(25.5, 9.5), oreille=(21, 5), queue=((6, 10), (2, 13)),
         pattes=None, herisse=0, pattes_couchees=False):
    if pattes is None:
        pattes = [((8, 13), (8, 19)), ((10, 13), (10, 19)), ((17, 13), (17, 19)), ((19, 13), (19, 19))]
    return dict(corps=corps, tete=tete, museau=museau, oreille=oreille, queue=queue, pattes=pattes,
                herisse=herisse, pattes_couchees=pattes_couchees)


def pattes_pas(a, b, c, d):
    """Quatre pattes : décalage du pied (x) de chacune, pour la marche."""
    return [((8, 13), (8 + a, 19)), ((10, 13), (10 + b, 19)), ((17, 13), (17 + c, 19)), ((19, 13), (19 + d, 19))]


POSES = {
    "marche": [pose(pattes=pattes_pas(-1, 1, 1, -1)), pose(pattes=pattes_pas(0, 0, 0, 0)),
               pose(pattes=pattes_pas(1, -1, -1, 1)), pose(pattes=pattes_pas(0, 0, 0, 0))],
    "course": [
        pose(corps=(13, 11, 7.5, 2.6), tete=(22.5, 9), museau=(26.5, 10), oreille=(21.5, 6), queue=((6, 10), (1, 10)),
             pattes=[((8, 12), (4, 17)), ((10, 12), (6, 18)), ((17, 12), (22, 16)), ((19, 12), (24, 15))]),
        pose(corps=(13, 10, 8, 2.4), tete=(23, 8), museau=(27, 9), oreille=(22, 5), queue=((6, 9), (1, 8)),
             pattes=[((8, 11), (3, 14)), ((10, 11), (5, 15)), ((17, 11), (24, 13)), ((19, 11), (26, 12))]),
        pose(corps=(13, 11, 7.5, 2.6), tete=(22.5, 9), museau=(26.5, 10), oreille=(21.5, 6), queue=((6, 10), (1, 10)),
             pattes=[((8, 12), (10, 18)), ((10, 12), (12, 19)), ((17, 12), (15, 18)), ((19, 12), (17, 19))]),
        pose(corps=(13, 12, 7, 2.8), tete=(22, 9.5), museau=(25.5, 11), oreille=(21, 6.5), queue=((6, 11), (2, 12)),
             pattes=[((8, 14), (7, 19)), ((10, 14), (11, 19)), ((17, 14), (16, 19)), ((19, 14), (20, 19))]),
    ],
    "assis": [pose(corps=(12, 13, 5, 3.5), tete=(18, 5), museau=(21.5, 6.5), oreille=(17, 2), queue=((8, 17), (3, 18)),
                   pattes=[((9, 15), (8, 19)), ((11, 15), (12, 19)), ((16, 9), (16, 19)), ((17, 9), (18, 19))])],
    "hurle": [pose(corps=(12, 13, 5, 3.5), tete=(17, 4), museau=(19, 1), oreille=(15.5, 2), queue=((8, 17), (3, 18)),
                   pattes=[((9, 15), (8, 19)), ((11, 15), (12, 19)), ((16, 9), (16, 19)), ((17, 9), (18, 19))]),
              pose(corps=(12, 13, 5, 3.5), tete=(17, 4.5), museau=(19.5, 1.5), oreille=(15.5, 2.5), queue=((8, 17), (3, 18)),
                   pattes=[((9, 15), (8, 19)), ((11, 15), (12, 19)), ((16, 9), (16, 19)), ((17, 9), (18, 19))])],
    "gronde": [pose(corps=(13, 12.5, 7, 2.6), tete=(22, 12), museau=(25.5, 13), oreille=(20.5, 9), queue=((6, 11), (2, 11)),
                    pattes=[((8, 14), (7, 19)), ((10, 14), (9, 19)), ((17, 14), (18, 19)), ((19, 14), (20, 19))], herisse=1),
               pose(corps=(13, 12.5, 7, 2.6), tete=(22, 12.5), museau=(25.5, 13.5), oreille=(20.5, 9.5), queue=((6, 11), (2, 11)),
                    pattes=[((8, 14), (7, 19)), ((10, 14), (9, 19)), ((17, 14), (18, 19)), ((19, 14), (20, 19))], herisse=2)],
    "dort": [pose(corps=(15, 16.5, 8, 2.5), tete=(22, 16.5), museau=(25.5, 17.5), oreille=(21, 14.5), queue=((8, 17), (13, 19)),
                  pattes=[((12, 18), (17, 19))], pattes_couchees=True)],
}


def trait(a, b, ep=1.0):
    pts = set()
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 2) + 1
    for i in range(n + 1):
        t = i / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        r = ep / 2
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                if abs(dx) <= r and abs(dy) <= r:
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
    for i, (haut, bas) in enumerate(p["pattes"]):
        peindre(trait(haut, bas, 1.4), FONCE if i % 2 == 0 and len(p["pattes"]) == 4 else TAUPE)
    cx, cy, rx, ry = p["corps"]
    peindre(ovale(cx, cy, rx, ry), TAUPE)
    peindre({(x, y) for (x, y) in ovale(cx, cy, rx, ry) if y < cy - ry * 0.65}, FONCE)       # le dos
    peindre({(x, y) for (x, y) in ovale(cx, cy + 1, rx * 0.75, ry * 0.5) if y >= cy + 1}, SABLE)  # le ventre
    tx, ty = p["tete"]
    peindre(trait((cx + rx * 0.6, cy - 0.5), (tx, ty), 3.0), TAUPE)   # le cou
    peindre(ovale(tx, ty, 2.4, 2.0), TAUPE)
    museau = trait((tx + 0.5, ty + 0.5), p["museau"], 1.6)
    peindre(museau, TAUPE)
    bas_museau = max(y for (_, y) in museau)
    peindre({(x, y) for (x, y) in museau if y == bas_museau and x > tx}, SABLE)   # le dessous du museau, clair
    peindre({(round(tx + dx), round(ty + 1.5)) for dx in (-1, 0)}, SABLE)          # la joue
    ox, oy = p["oreille"]
    peindre(trait((tx - 0.5, ty - 1.2), (ox, oy), 1.4), FONCE)
    peindre(trait(p["queue"][0], p["queue"][1], 2.2), FONCE)
    if p["herisse"]:   # les poils dressés sur le dos (grognement)
        for x in range(int(cx - rx * 0.6), int(cx + rx * 0.6), 2):
            peindre({(x + p["herisse"] % 2, round(cy - ry - 1))}, FONCE)
    image = Image.new("RGBA", (L, HT))
    contour = Image.new("RGBA", (L, HT))
    for (x, y), col in c.items():
        image.putpixel((x, y), col)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            v = (x + dx, y + dy)
            if v not in c and 0 <= v[0] < L and 0 <= v[1] < HT:
                contour.putpixel(v, ENCRE)
    contour.alpha_composite(image)
    contour.putpixel((round(tx + 0.5), round(ty - 0.6)), ABRICOT)   # l'œil
    mx, my = p["museau"]
    contour.putpixel((min(L - 1, round(mx + 0.5)), max(0, round(my - 0.3))), ENCRE)   # la truffe
    return contour


def oeil(p):
    """Où est l'œil (pour les yeux qui brillent la nuit, dessinés par le jeu) : (x, y) dans la case."""
    return (round(p["tete"][0] + 0.5), round(p["tete"][1] - 0.6))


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
    apercu = Image.new("RGBA", (L * 14 + 30, HT * 2 + 12), H("5D7052"))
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
            ex, ey = oeil(p)
            nuit.putpixel((i * L + ex, ey), ABRICOT)
            if ex + 1 < L:
                nuit.putpixel((i * L + ex - 1, ey), ABRICOT)
        apercu.alpha_composite(nuit, (x, HT + 8))
        x += planches[nom].width + 2
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(SORTIE, "apercu_loup.png"))


if __name__ == "__main__":
    main()
