"""Génère le titre du jeu « CLAIRSÈVE » (logo du menu principal) : lettres pixel de 12 px, lierre sur le C et le E
final, l'accent grave dessiné au-dessus du È.

Usage : python3 art/outils/generer_titre.py            (écrit le titre dans le jeu + l'aperçu)
        python3 art/outils/generer_titre.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : game/assets/interface/titre.png, art/export/interface/apercu_titre.png
Fiche : docs/fiches/titre.md

Chaque lettre est un petit dessin : « # » = pixel de la lettre, « . » = vide. Pour retoucher une lettre,
il suffit de changer ses lignes ci-dessous. Le contour encre, l'ombre et le reflet sable sont ajoutés tout seuls.
Le lierre est décrit pixel par pixel dans LIERRE_O et LIERRE_N (t = tige, f = feuille, l = reflet de feuille) ;
ils se posent sur la première et la dernière lettre (le C et le E, depuis le nom Clairsève, 2026-12-14).
"""
import os
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
JEU = os.path.join(RACINE, "game", "assets", "interface", "titre.png")
APERCU = os.path.join(RACINE, "art", "export", "interface", "apercu_titre.png")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, SABLE = H("2A2620"), H("F9F6EF"), H("E3CD8B")
MOUSSE, TENDRE, LUMIERE, PROFOND = H("4A5E3C"), H("7E8F55"), H("A7B067"), H("34472F")

LETTRES = {
    "C": [
        "..#######.",
        ".########.",
        "###.....##",
        "##.......#",
        "##........",
        "##........",
        "##........",
        "##........",
        "##.......#",
        "###.....##",
        ".########.",
        "..#######.",
    ],
    "L": [
        "####....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##.....",
        ".##...##",
        "########",
    ],
    "S": [
        ".#######..",
        "#########.",
        "##.....##.",
        "##........",
        "###.......",
        ".#######..",
        "..#######.",
        ".......###",
        "........##",
        ".##.....##",
        ".#########",
        "..#######.",
    ],
    "E": [
        "#########",
        "#########",
        ".##....##",
        ".##......",
        ".##...#..",
        ".######..",
        ".######..",
        ".##...#..",
        ".##......",
        ".##....##",
        "#########",
        "#########",
    ],
    "O": [
        "..######..",
        ".########.",
        "###....###",
        "##......##",
        "##......##",
        "##......##",
        "##......##",
        "##......##",
        "##......##",
        "###....###",
        ".########.",
        "..######..",
    ],
    "R": [
        "#######...",
        "########..",
        ".##...###.",
        ".##....##.",
        ".##....##.",
        ".##...###.",
        ".#######..",
        ".######...",
        ".##..###..",
        ".##...###.",
        ".##....##.",
        "####...###",
    ],
    "I": [
        "######",
        "######",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "######",
        "######",
    ],
    "V": [
        "####..####",
        ".##....##.",
        ".##....##.",
        ".##....##.",
        ".##....##.",
        "..##..##..",
        "..##..##..",
        "..##..##..",
        "...####...",
        "...####...",
        "....##....",
        "....##....",
    ],
    "A": [
        "....##....",
        "...####...",
        "...####...",
        "..##..##..",
        "..##..##..",
        ".##....##.",
        ".##....##.",
        ".########.",
        ".########.",
        ".##....##.",
        ".##....##.",
        "####..####",
    ],
    "Y": [
        "####..####",
        ".##....##.",
        "..##..##..",
        "..##..##..",
        "...####...",
        "....##....",
        "....##....",
        "....##....",
        "....##....",
        "....##....",
        "....##....",
        "..######..",
    ],
    "N": [
        "###...####",
        ".###...##.",
        ".####..##.",
        ".##.##.##.",
        ".##.##.##.",
        ".##..####.",
        ".##..####.",
        ".##...###.",
        ".##...###.",
        ".##....##.",
        ".##....##.",
        "####...##.",
    ],
}
LETTRES["È"] = LETTRES["E"]   # l'accent est ajouté au-dessus dans dessiner_mot
ACCENT = [(3, -4), (4, -4), (4, -3), (5, -3), (5, -2), (6, -2)]   # l'accent grave, par rapport au coin de la lettre
MOT = "CLAIRSÈVE"
ESPACE = 2          # pixels entre deux lettres
MARGE = 6           # autour du mot (place pour le lierre, le contour et l'ombre)

# Lierre : chaque dessin est posé avec son coin haut-gauche à (x, y) par rapport au coin de la lettre.
# Sur le O (aujourd'hui le C) : la tige passe par-dessus le haut du O, descend le long de son côté gauche et finit sous la lettre.
LIERRE_O = (-5, -4, [
    "......ffl.......",
    "....tttfftt.....",
    "...t.......tff..",
    "..t.........fl..",
    "fft.............",
    "flt.............",
    "..t.............",
    "...t............",
    "...t............",
    "..tff...........",
    "..tlf...........",
    "...t............",
    "...t............",
    "..fft...........",
    "..lf.tt.........",
    "................",
])
# Sur le N final (aujourd'hui le E) : une tige s'accroche en haut à droite et descend le long du côté droit, avec des feuilles.
LIERRE_N = (5, -4, [
    "..ff...",
    "..lftt.",
    "......t",
    ".....tf",
    ".....tl",
    ".....t.",
    "....t..",
    "...fft.",
    "...lft.",
    ".....t.",
    ".....tf",
    ".....tl",
    "......t",
    ".....t.",
    "....ff.",
    "....lf.",
])
COULEURS_LIERRE = {"t": MOUSSE, "f": TENDRE, "l": LUMIERE}


def dessiner_mot():
    largeur = sum(len(LETTRES[c][0]) for c in MOT) + ESPACE * (len(MOT) - 1) + 2 * MARGE
    hauteur = 12 + 2 * MARGE + 1
    lettres = set()      # pixels des lettres
    coins = {}
    x = MARGE
    for i, c in enumerate(MOT):
        coins[i] = (x, MARGE)
        for dy, ligne in enumerate(LETTRES[c]):
            for dx, p in enumerate(ligne):
                if p == "#":
                    lettres.add((x + dx, MARGE + dy))
        if c == "È":
            for ax, ay in ACCENT:
                lettres.add((x + ax, MARGE + ay))
        x += len(LETTRES[c][0]) + ESPACE
    image = Image.new("RGBA", (largeur, hauteur))
    voisins = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)]
    # 1. Ombre : les lettres décalées d'1 pixel vers le bas, plus leur contour, en encre.
    # 2. Contour encre autour des lettres.
    for (px, py) in lettres:
        for dx, dy in voisins + [(0, 2), (1, 2), (-1, 2)]:
            q = (px + dx, py + dy)
            if q not in lettres and 0 <= q[0] < largeur and 0 <= q[1] < hauteur:
                image.putpixel(q, ENCRE)
    # 3. Les lettres : papier en haut, sable en bas (reflet), et une ligne sable sous chaque trait horizontal.
    for (px, py) in lettres:
        rang = py - MARGE
        couleur = PAPIER if rang < 7 else SABLE
        if rang < 7 and (px, py + 1) not in lettres:
            couleur = SABLE   # le dessous d'un trait est un peu dans l'ombre
        image.putpixel((px, py), couleur)
    # 4. Le lierre, par-dessus, avec son contour encre là où il touche le vide.
    for indice, (ox, oy, dessin) in ((0, LIERRE_O), (len(MOT) - 1, LIERRE_N)):
        cx, cy = coins[indice]
        feuilles = {}
        for dy, ligne in enumerate(dessin):
            for dx, p in enumerate(ligne):
                if p in COULEURS_LIERRE:
                    feuilles[(cx + ox + dx, cy + oy + dy)] = COULEURS_LIERRE[p]
        for (px, py), couleur in feuilles.items():
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (px + dx, py + dy)
                if q not in feuilles and q not in lettres and 0 <= q[0] < largeur and 0 <= q[1] < hauteur:
                    if image.getpixel(q)[3] == 0:
                        image.putpixel(q, ENCRE)
        for (px, py), couleur in feuilles.items():
            if 0 <= px < largeur and 0 <= py < hauteur:
                image.putpixel((px, py), couleur)
    return image


def main():
    titre = dessiner_mot()
    if "--apercu" not in sys.argv:
        os.makedirs(os.path.dirname(JEU), exist_ok=True)
        titre.save(JEU)
    # Aperçu : sur l'herbe de jour (sauge), puis sur la forêt de nuit (vert nuit). Le titre lui-même n'est pas
    # teinté par la nuit dans le jeu (il est sur le calque de l'interface).
    fond = Image.new("RGBA", (titre.width + 8, titre.height * 2 + 12), H("5D7052"))
    fond.paste(H("233026"), (0, titre.height + 6, fond.width, fond.height))
    fond.alpha_composite(titre, (4, 4))
    fond.alpha_composite(titre, (4, titre.height + 8))
    os.makedirs(os.path.dirname(APERCU), exist_ok=True)
    fond.resize((fond.width * 6, fond.height * 6), Image.NEAREST).save(APERCU)


if __name__ == "__main__":
    main()
