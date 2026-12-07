"""Génère ce qui vient de la chasse (fiche docs/fiches/chasse.md) : la lance (icône et tenue en main), les icônes
des peaux, du bois de cerf et de la graisse, le petit tas d'os qui reste après le dépeçage, et un aperçu avec les
bêtes mortes (leurs poses « mort » sont dessinées par generer_loup.py, generer_ours.py, generer_cerf.py et
generer_mouton.py).

Usage : python3 art/outils/generer_chasse.py            (écrit les images)
        python3 art/outils/generer_chasse.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu, game/assets/sprites/) :
  objets/icones/<lance|peau_loup|peau_cerf|peau_ours|bois_cerf|graisse>.png   icônes 16 × 16
  objets/outils/lance.png          tenue en main, 7 × 22 (la main serre la ligne 15)
  decors/os.png                    le tas d'os, 12 × 7
  art/export/objets/apercu_chasse.png
"""
import importlib.util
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
    "t": H("6A645A"), "d": H("4A4640"), "m": H("7E8F55"), "f": H("E8DCC0"),
}

ICONES = {
    # La lance : une pointe de silex (gris sombre, arête claire) liée par une corde caramel, la hampe en diagonale.
    "lance": [
        "...........ee",
        "..........ele",
        ".........eltde",
        "........edtde.",
        ".......eccde..",
        "......ebcc e..",
        ".....ebke....",
        "....ebke.....",
        "...ebke......",
        "..ebke.......",
        ".ebke........",
        "ebke.........",
        "ee...........",
    ],
    # Peau de loup : étalée, gris, les quatre pattes et la queue, le dos plus sombre.
    "peau_loup": [
        ".ee.......ee..",
        "egge.....egge.",
        ".egteeeeetge..",
        "..ettdddtte...",
        ".egtdtttdtge..",
        "egggtttttggge.",
        ".egggggggggeee",
        "..eglggggle.egd",
        ".egge.eeeegge.e",
        "egge......egge.",
        ".ee........ee..",
    ],
    # Peau de cerf : fauve, ventre clair, plus grande, sans queue.
    "peau_cerf": [
        ".ee........ee.",
        "ecce......ecce",
        ".ecceeeeeecce.",
        "..ecckkkkcce..",
        "..eccckkccce..",
        "..ecccccccce..",
        "..ecssssssce..",
        ".ecceeeeeecce.",
        "ecce......ecce",
        ".ee........ee.",
    ],
    # Peau d'ours : brun sombre, large, griffes claires.
    "peau_ours": [
        "pe.e........e.ep",
        "ebbe........ebbe",
        ".ebbeeeeeeeebbe.",
        "..ebbrrrrrrbbe..",
        "..ebrrbbbbrrbe..",
        "..ebbbbbbbbbbe..",
        "..ebbbbbbbbbbe..",
        "..ebbkkkkkkbbe..",
        ".ebbeeeeeeeebbe.",
        "ebbe........ebbe",
        "pe.e........e.ep",
    ],
    # Bois de cerf : une ramure sable, quatre andouillers.
    "bois_cerf": [
        "e.....e.....",
        "se...ese....",
        ".se.es.se..e",
        "..ess...ses.",
        "...es...ese.",
        "....es.ese..",
        ".....ese....",
        ".....ese....",
        "....eske....",
        "....eee.....",
    ],
    # Graisse : un pain crème enveloppé dans une feuille.
    "graisse": [
        "....eeee....",
        "..eeffffee..",
        ".efffpppfe..",
        "eemfffffffe.",
        "emmeffffffee",
        ".emmeeeeeeme",
        "..emmmmmmme.",
        "...eeeeeee..",
    ],
}

# Tenue en main : 7 × 22, la main serre la ligne 15 (la torche et les outils de 7 × 14 la serrent à la ligne 11 :
# même centre décalé de 4 lignes).
LANCE_TENUE = ["...e...", "..ele..", "..eld..", "..etd..", "..eld..", "..ecc..", "..ecc..", "..ebe.."] + \
              ["..ebe.."] * 13 + ["...e..."]

# Le tas d'os : deux os croisés, une côte, un petit crâne.
OS = [
    "....pe.ep...",
    ".epplppe....",
    "eplpe..eppe.",
    ".ee.eppple.e",
    "...epllpe.ep",
    "....eeee.ep.",
    "..........e.",
]


def dessiner(lignes, image, x0=0, y0=0):
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c not in ". ":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def icone(lignes):
    largeur = max(len(l) for l in lignes)
    return dessiner(lignes, Image.new("RGBA", (16, 16)), (16 - largeur) // 2, (16 - len(lignes)) // 2)


def generateur(nom):
    spec = importlib.util.spec_from_file_location(nom, os.path.join(os.path.dirname(os.path.abspath(__file__)), f"{nom}.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def main():
    ecrire = "--apercu" not in sys.argv
    icones = {nom: icone(lignes) for nom, lignes in ICONES.items()}
    tenue = dessiner(LANCE_TENUE, Image.new("RGBA", (7, 22)))
    os_ = dessiner(OS, Image.new("RGBA", (12, 7)))
    if ecrire:
        def ecrit(image, chemin):
            export, jeu = os.path.join(EXPORT, chemin), os.path.join(JEU, chemin)
            for c in (export, jeu):
                os.makedirs(os.path.dirname(c), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
        for nom, image in icones.items():
            ecrit(image, os.path.join("objets", "icones", f"{nom}.png"))
        ecrit(tenue, os.path.join("objets", "outils", "lance.png"))
        ecrit(os_, os.path.join("decors", "os.png"))
    # Aperçu : les bêtes mortes sur l'herbe, le tas d'os ; les icônes ; le héros qui tient la lance.
    loup, ours, cerf, mouton = (generateur(f"generer_{n}") for n in ("loup", "ours", "cerf", "mouton"))
    morts = [loup.dessiner(loup.POSES["mort"][0]), cerf.dessiner(cerf.POSES["mort"][0], False),
             cerf.dessiner(cerf.POSES["mort"][0], True), ours.dessiner(ours.POSES["mort"][0]),
             mouton.dessiner(mouton.POSES["mort"][0], "brebis", False),
             mouton.dessiner(mouton.POSES["mort"][0], "belier", True),
             mouton.dessiner(mouton.POSES["mort"][0], "agneau", False)]
    apercu = Image.new("RGBA", (250, 76), H("5D7052"))
    x = 3
    for image in morts:
        apercu.alpha_composite(image, (x, 30 - image.height))
        x += image.width + 2
    apercu.alpha_composite(os_, (x + 2, 22))
    fond = Image.new("RGBA", (250, 24), H("DBC8B0"))
    for i, image in enumerate(icones.values()):
        fond.alpha_composite(image, (4 + i * 20, 4))
    apercu.alpha_composite(fond, (0, 34))
    heros = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    scene = Image.new("RGBA", (24, 26), H("5D7052"))
    scene.alpha_composite(heros, (4, 8))
    scene.alpha_composite(tenue, (16 - 4, 8 + 9 - 15 + 4))
    apercu.alpha_composite(scene, (130, 44 + 6))
    os.makedirs(os.path.join(EXPORT, "objets"), exist_ok=True)
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_chasse.png"))


if __name__ == "__main__":
    main()
