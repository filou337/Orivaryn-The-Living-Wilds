"""Génère les dessins de la fabrication à la main : icônes (écorce, corde, bâton taillé), le bâton taillé tenu
en main, la pose « fabrique » du héros (2 images, jour et nuit).

Usage : python3 art/outils/generer_fabrication.py            (écrit les images)
        python3 art/outils/generer_fabrication.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/objets/icones/{ecorce,corde,baton_taille}.png     icônes de sac 16 × 16
  art/export/objets/baton/baton_taille.png                      tenu en main, 7 × 14 (comme la torche)
  art/export/personnages/heros/<jour|nuit>/heros_fabrique_bas.png   2 images de 16 × 18
  art/export/objets/apercu_fabrication.png                      aperçu agrandi
Fiche : docs/fiches/fabrication.md

Les étincelles de la torche et la tache claire du bouleau pelé sont dessinées par le jeu.
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
COULEURS = {
    "e": H("2A2620"), "p": H("F9F6EF"), "a": H("F0BE86"), "s": H("E3CD8B"), "c": H("C18845"),
    "k": H("6E4A38"), "b": H("8F6243"), "r": H("3B2A22"), "l": H("B3AC9E"), "g": H("8A8378"),
    "t": H("6A645A"),
}


def dessiner(lignes, image, x0=0, y0=0):
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def icone(lignes):
    image = Image.new("RGBA", (16, 16))
    largeur = max(len(l) for l in lignes)
    return dessiner(lignes, image, (16 - largeur) // 2, 16 - len(lignes) - 1)


# Un rouleau d'écorce de bouleau : blanc strié d'encre, l'intérieur caramel visible au bout.
ECORCE = [
    "....eeeeeeee....",
    "..eeppppplppee..",
    ".eplpepppplppcce",
    "epppppepppplcace",
    "eplppepppppplcce",
    ".eppppplppepcce.",
    "..eeppppppppee..",
    "....eeeeeeee....",
]
# Une corde enroulée (3 tours) et son bout qui dépasse.
CORDE = [
    "....eeeeeee.....",
    "..eesscsscsee...",
    ".escceeeeeccse..",
    "escee.....eecse.",
    "esce.eeeee.ecse.",
    "esce.escse.ecse.",
    "escee.eee.eecse.",
    ".escceeeeeccse..",
    "..eesscsscssee..",
    "....eeeeeeeeesce",
    "............eee.",
]
# Le bâton taillé, en diagonale : pointe claire (taillée) en haut à droite.
BATON_ICONE = [
    "............el",
    "...........elp",
    "..........ebe.",
    ".........ebke.",
    "........ebke..",
    ".......ebke...",
    "......ebke....",
    ".....ebke.....",
    "....ebke......",
    "...ebke.......",
    "..ebke........",
    ".ebke.........",
    "eke...........",
    "ee............",
]
# Tenu en main : 7 × 14, la main serre la ligne 11 (comme la torche).
BATON_TENU = [
    "...e...",
    "..ele..",
    "..epe..",
    "..ebe..",
    "..ebe..",
    "..ebe..",
    "..ekbe.",
    "..ebe..",
    "..ebe..",
    "..ebe..",
    "..ebe..",
    "..ebe..",
    "..ebe..",
    "...e...",
]


def fabrique(ramasse):
    """Accroupi de face, les mains devant lui qui frottent une brindille : 2 images (mains en haut, puis en bas)."""
    planche = Image.new("RGBA", (32, 18))
    peau = COULEURS["g"]   # ses mains (gris, comme dans la pose debout)
    for i, decale in enumerate((0, 1)):
        case = ramasse.copy()
        # Les bras le long du corps (colonnes 2-3 et 12-13, lignes 15-16) : rentrés vers le milieu.
        for x, y in ((2, 15), (2, 16), (13, 15), (13, 16)):
            case.putpixel((x, y), (0, 0, 0, 0))
        for x, y in ((3, 15), (3, 16), (12, 15), (12, 16)):
            case.putpixel((x, y), COULEURS["e"])
        # La brindille, en travers, et les deux mains qui la frottent (gauche en haut, puis droite en haut).
        for x in range(3, 13):
            case.putpixel((x, 16), COULEURS["k"])
        for x, y in ((5, 15 - decale), (9, 14 + decale)):   # chaque main : 2 × 2 px, contour encre au-dessus
            for dx in (0, 1):
                case.putpixel((x + dx, y), peau)
                case.putpixel((x + dx, y + 1), peau)
                case.putpixel((x + dx, y - 1), COULEURS["e"])
        planche.alpha_composite(case, (i * 16, 0))
    return planche


def main():
    ecrire = "--apercu" not in sys.argv
    icones = {"ecorce": icone(ECORCE), "corde": icone(CORDE), "baton_taille": icone(BATON_ICONE)}
    tenu = dessiner(BATON_TENU, Image.new("RGBA", (7, 14)))
    poses = {}
    for variante in ("jour", "nuit"):
        ramasse = Image.open(os.path.join(JEU, "heros", variante, "heros_ramasse_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
        poses[variante] = fabrique(ramasse)
    if ecrire:
        for nom, image in icones.items():
            chemin = os.path.join(EXPORT, "objets", "icones", f"{nom}.png")
            image.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "objets", "icones", f"{nom}.png"))
        os.makedirs(os.path.join(EXPORT, "objets", "baton"), exist_ok=True)
        os.makedirs(os.path.join(JEU, "objets", "baton"), exist_ok=True)
        chemin = os.path.join(EXPORT, "objets", "baton", "baton_taille.png")
        tenu.save(chemin)
        shutil.copy(chemin, os.path.join(JEU, "objets", "baton", "baton_taille.png"))
        for variante, planche in poses.items():
            chemin = os.path.join(EXPORT, "personnages", "heros", variante, "heros_fabrique_bas.png")
            planche.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "heros", variante, "heros_fabrique_bas.png"))
    apercu(icones, tenu, poses)


def apercu(icones, tenu, poses):
    planche = Image.new("RGBA", (200, 44), H("DBC8B0"))
    for i, nom in enumerate(("ecorce", "corde", "baton_taille")):
        planche.alpha_composite(icones[nom], (4 + i * 20, 4))
    # Le bâton tenu dans la main droite (de face), à côté du héros debout.
    debout = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    fond = Image.new("RGBA", (24, 22), H("5D7052"))
    fond.alpha_composite(debout, (4, 4))
    fond.alpha_composite(tenu, (4 + 3 - 3, 4 + 10 - 11))
    planche.alpha_composite(fond, (68, 2))
    # La pose « fabrique », jour et nuit, ses 2 images ; quelques étincelles sur la 2e image du jour.
    for k, variante in enumerate(("jour", "nuit")):
        for i in range(2):
            fond = Image.new("RGBA", (20, 22), H("5D7052") if variante == "jour" else H("233026"))
            fond.alpha_composite(poses[variante].crop((i * 16, 0, i * 16 + 16, 18)), (2, 4))
            if i == 1:
                for x, y in ((1, 17), (2, 15), (17, 16), (18, 18), (16, 14)):
                    fond.putpixel((x, y), COULEURS["a"] if (x + y) % 2 else COULEURS["s"])
            planche.alpha_composite(fond, (96 + (k * 2 + i) * 22, 2))
    # Le bas d'un tronc de bouleau, intact puis pelé (tache caramel / bois, 2 × 3, à 11 px du sol).
    tronc = Image.open(os.path.join(JEU, "decors", "arbres", "bouleau_grand_tronc.png")).convert("RGBA")
    bas = tronc.crop((18, tronc.height - 22, 30, tronc.height))
    for k in range(2):
        morceau = bas.copy()
        if k == 1:
            for x, y, c in ((5, 8, "c"), (6, 8, "b"), (5, 9, "b"), (6, 9, "c"), (5, 10, "c"), (6, 10, "b")):
                morceau.putpixel((x, y), COULEURS[c])
        fond = Image.new("RGBA", (14, 22), H("5D7052"))
        fond.alpha_composite(morceau, (1, 0))
        planche.alpha_composite(fond, (4 + k * 16, 22))
    planche.resize((planche.width * 5, planche.height * 5), Image.NEAREST).save(
        os.path.join(EXPORT, "objets", "apercu_fabrication.png"))


if __name__ == "__main__":
    main()
