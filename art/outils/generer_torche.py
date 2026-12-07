"""Génère la torche tenue en main (allumée : 3 images de flamme ; éteinte) et ses icônes de sac.

Usage : python3 art/outils/generer_torche.py            (écrit les images)
        python3 art/outils/generer_torche.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties :
  art/export/objets/torche/torche_allumee.png   3 images de 7 × 14 (la flamme danse), copiées dans le jeu
  art/export/objets/torche/torche_eteinte.png   7 × 14
  art/export/objets/icones/torche.png           icône de sac 16 × 16 (allumée)
  art/export/objets/icones/torche_eteinte.png   icône de sac 16 × 16
  art/export/objets/torche/apercu_torche.png    aperçu agrandi
Fiche : docs/fiches/torche.md

La torche est un petit dessin posé par le jeu dans la main du héros (le héros lui-même ne change pas).
La main tient le manche à la ligne PRISE (comptée depuis le haut de l'image).
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export", "objets")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "objets")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
COULEURS = {
    "e": H("2A2620"), "p": H("F9F6EF"), "a": H("F0BE86"), "s": H("E3CD8B"), "c": H("C18845"),
    "k": H("6E4A38"), "b": H("8F6243"), "r": H("3B2A22"), "t": H("6A645A"),
}
TAILLE = (7, 14)
PRISE = 11   # la ligne du manche que la main serre

# Le manche (bois, contour encre) et la tête enroulée (écorce et fibres) : communs aux deux états.
MANCHE = [
    "..eee..",   # 6 : la tête enroulée
    ".ekcke.",   # 7
    ".erkre.",   # 8
    "..ebe..",   # 9 : le manche
    "..ebe..",   # 10
    "..ebe..",   # 11 (la main)
    "..ebe..",   # 12
    "...e...",   # 13
]
# 3 images de flamme (6 lignes au-dessus de la tête). c = caramel (bord), a = abricot, s = sable, p = papier (cœur).
FLAMMES = [
    ["...c...",
     "..cac..",
     "..asa..",
     ".casac.",
     ".aspsa.",
     "..sps.."],
    ["..c....",
     "..ac...",
     ".casa..",
     ".aspac.",
     ".asps..",
     "..sps.."],
    ["....c..",
     "...ca..",
     "..asac.",
     ".caspa.",
     "..aspa.",
     "..sps.."],
]
ETEINTE = [  # pas de flamme : un fil de fumée et la tête noircie
    ".......",
    ".......",
    "...t...",
    "....t..",
    "...t...",
    ".......",
]
TETE_NOIRCIE = ["..eee..", ".errre.", ".etrte."]


def dessiner(lignes, image, x0=0, y0=0):
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def torche(flamme, eteinte=False):
    image = Image.new("RGBA", TAILLE)
    dessiner(flamme, image)
    dessiner(MANCHE, image, 0, 6)
    if eteinte:
        dessiner(TETE_NOIRCIE, image, 0, 6)
    return image


def icone(allumee):
    """Icône de sac 16 × 16 : la torche en diagonale (la tête en haut à droite), agrandie 1 fois et demie à la main."""
    image = Image.new("RGBA", (16, 16))
    manche = [(3, 13), (4, 12), (5, 11), (6, 10), (7, 9), (8, 8)]
    for x, y in manche:
        for dx, dy, c in ((0, 0, "b"), (-1, 0, "e"), (0, 1, "e"), (1, -1, "k")):
            if image.getpixel((x + dx, y + dy))[3] == 0 or c == "b":
                image.putpixel((x + dx, y + dy), COULEURS[c])
    tete = ["..ee.", ".ekce", "ekcke", "erkre", ".eee."] if allumee else ["..ee.", ".erre", "ertre", "errte", ".eee."]
    dessiner(tete, image, 8, 4)
    if allumee:
        dessiner(["..c..", ".cac.", ".asa.", "caspa"], image, 9, 0)
    else:
        dessiner(["..t..", ".t...", "..t.."], image, 10, 0)
    image.putpixel((2, 14), COULEURS["e"])
    return image


def main():
    ecrire = "--apercu" not in sys.argv
    allumees = [torche(f) for f in FLAMMES]
    eteinte = torche(ETEINTE, eteinte=True)
    bande = Image.new("RGBA", (TAILLE[0] * 3, TAILLE[1]))
    for i, image in enumerate(allumees):
        bande.alpha_composite(image, (i * TAILLE[0], 0))
    icones = {"torche": icone(True), "torche_eteinte": icone(False)}
    dossier = os.path.join(EXPORT, "torche")
    if ecrire:
        os.makedirs(dossier, exist_ok=True)
        os.makedirs(os.path.join(JEU, "torche"), exist_ok=True)
        for nom, image in (("torche_allumee", bande), ("torche_eteinte", eteinte)):
            image.save(os.path.join(dossier, f"{nom}.png"))
            shutil.copy(os.path.join(dossier, f"{nom}.png"), os.path.join(JEU, "torche", f"{nom}.png"))
        for nom, image in icones.items():
            chemin = os.path.join(EXPORT, "icones", f"{nom}.png")
            image.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "icones", f"{nom}.png"))
    apercu(allumees, eteinte, icones, dossier)


# Où est la main dans l'image du héros (16 × 18), selon la direction et la main ; et si la torche passe derrière lui.
MAINS = {
    # direction : { main : (x de la main, derrière ?) }
    "bas": {"gauche": (12, False), "droite": (3, False)},
    "haut": {"gauche": (3, False), "droite": (12, False)},
    "droite": {"gauche": (3, True), "droite": (10, False)},
    "gauche": {"gauche": (5, False), "droite": (12, True)},
}
Y_MAIN = 10   # la main, coude plié : 2 pixels au-dessus de la main au repos (ligne 12)


def apercu(allumees, eteinte, icones, dossier):
    heros = os.path.join(RACINE, "game", "assets", "sprites", "heros", "jour")
    poses = {}
    for d, fichier in (("bas", "bas"), ("haut", "haut"), ("droite", "cote"), ("gauche", "cote")):
        image = Image.open(os.path.join(heros, f"heros_repos_{fichier}.png")).convert("RGBA").crop((0, 0, 16, 18))
        poses[d] = image.transpose(Image.FLIP_LEFT_RIGHT) if d == "gauche" else image
    l, h = 24, 30
    sauge, nuit = H("5D7052"), H("233026")
    planche = Image.new("RGBA", (l * 8 + 4, h * 2 + 26), H("DBC8B0"))
    for rang, fond in enumerate((sauge, nuit)):
        for k, (main, d) in enumerate([(m, d) for m in ("gauche", "droite") for d in ("bas", "haut", "droite", "gauche")]):
            case = Image.new("RGBA", (l, h), fond)
            if rang == 1:   # la nuit : le halo de la torche
                for y in range(h):
                    for x in range(l):
                        dist = ((x - l / 2) ** 2 + (y - 10) ** 2) ** 0.5
                        if dist < 12:
                            a = 0.28 * (1 - dist / 12)
                            p = case.getpixel((x, y))
                            case.putpixel((x, y), tuple(int(p[i] * (1 - a) + COULEURS["a"][i] * a) for i in range(3)) + (255,))
            x_main, derriere = MAINS[d][main]
            ox, oy = 4, h - 20
            position = (ox + x_main - 3, oy + Y_MAIN - PRISE)
            torche_img = allumees[k % 3]
            if derriere:
                case.alpha_composite(torche_img, position)
            case.alpha_composite(poses[d], (ox, oy))
            if not derriere:
                case.alpha_composite(torche_img, position)
            planche.alpha_composite(case, (2 + k * l, 2 + rang * h))
    # En bas : les 3 images de flamme, la torche éteinte, les 2 icônes, les 2 places des mains.
    y = h * 2 + 4
    for i, image in enumerate(allumees + [eteinte]):
        planche.alpha_composite(image, (4 + i * 9, y + 3))
    for i, nom in enumerate(("torche", "torche_eteinte")):
        planche.alpha_composite(icones[nom], (46 + i * 18, y + 2))
    for i, nom in enumerate(("torche", None)):
        x0 = 90 + i * 22
        for yy in range(20):
            for xx in range(20):
                bord = xx in (0, 19) or yy in (0, 19)
                planche.putpixel((x0 + xx, y + yy), COULEURS["e"] if bord else H("F9F6EF"))
        if nom:
            planche.alpha_composite(icones[nom], (x0 + 2, y + 2))
    planche.resize((planche.width * 5, planche.height * 5), Image.NEAREST).save(
        os.path.join(EXPORT if not os.path.isdir(dossier) else dossier, "apercu_torche.png"))


if __name__ == "__main__":
    main()
