"""Génère l'établi, les icônes des objets de l'établi, les outils tenus en main et la pose « travaille » du héros.

Usage : python3 art/outils/generer_etabli.py            (écrit les images)
        python3 art/outils/generer_etabli.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/decors/etabli.png                                  l'établi posé, 28 × 18
  art/export/objets/icones/<objet>.png                          icônes 16 × 16 (etabli, feu_de_camp, hache, pioche,
                                                                pic, couteau, pelle, planche, colle, gourde,
                                                                torche_longue, torche_longue_eteinte)
  art/export/objets/outils/<outil>.png                          tenus en main, 7 × 14 (la main serre la ligne 11)
  art/export/personnages/heros/<jour|nuit>/heros_travaille_haut.png   2 images de 16 × 18
  art/export/objets/apercu_etabli.png                           aperçu agrandi
Fiche : docs/fiches/etabli.md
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
    "t": H("6A645A"), "d": H("4A4640"), "m": H("7E8F55"),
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
    return dessiner(lignes, image, (16 - largeur) // 2, (16 - len(lignes)) // 2)


# L'établi : un rondin fendu (le plat dessus, cernes), posé sur deux pierres ; corde, copeaux, hachette plantée.
ETABLI = [
    "......................e.....",
    ".....................elg....",
    "....................elgge...",
    "..eeeeeeeeeeeeeeeeeeekeee...",
    ".esbsssbssssbsscssessbsssse.",
    "esssbsssessesscccsesbssbsse.",
    "esbssseseseesceeecsesssbsbse",
    "essssbsssssscceeecsssbssssse",
    "esbssssbssssccccccsssssbssse",
    "ekkbkkkrkkbkkrkkkkbkkrkkbkke",
    "erkkrkkkbkkrkkkbkkkrkkkbkkre",
    ".erkkrkkkrkkkrkkkrkkkrkkkre.",
    "..eeeeeeeeeeeeeeeeeeeeeeee..",
    "..eglle............eglle....",
    ".eglllge..........eglllge...",
    ".egglgge..........egglgge...",
    ".eddgdde..........eddgdde...",
    "..eeeee............eeeee....",
]

ICONES = {
    "etabli": [
        "..eeeeeeeeeeee..",
        ".esbsssscccsbse.",
        "essbssscceccsbse",
        "esssbsssccccssse",
        "ekkbkkrkkkbkkrke",
        ".erkkkrkkkrkkre.",
        "..eeeeeeeeeeee..",
        "..egle....egle..",
        ".eglgge..eglgge.",
        "..eeee....eeee..",
    ],
    "feu_de_camp": [
        "....eleele....",
        "..elge..egle..",
        ".egd.ekbke.dge",
        "eg..ekbbbke..e",
        "eg.ekkbkbkke.e",
        ".egd.eeeeee.ge",
        "..eggdgggdge..",
        "....eeeeee....",
    ],
    "hache": [
        "........eee.",
        ".......eglle",
        "......eglllle",
        ".....esglllge",
        "....ebsegge..",
        "...ebke.ee...",
        "..ebke.......",
        ".ebke........",
        "ebke.........",
        "eke..........",
        "ee...........",
    ],
    "pioche": [
        "...eeee.......",
        "..egllle......",
        "..eeeglle.....",
        ".....eslle....",
        "....ebsegle...",
        "...ebke..ele..",
        "..ebke....ee..",
        ".ebke.........",
        "ebke..........",
        "eke...........",
        "ee............",
    ],
    "pic": [
        "......ee",
        ".....ele",
        "....elge",
        "...eslge",
        "..ebse..",
        ".ebke...",
        "ebke....",
        "eke.....",
        "ee......",
    ],
    "couteau": [
        "........ee",
        ".......ele",
        "......elge",
        ".....elge.",
        "....elge..",
        "...ssge...",
        "..ekce....",
        ".ekce.....",
        "eke.......",
        "ee........",
    ],
    "pelle": [
        "........eee",
        ".......ebbbe",
        "......ebsbbe",
        "......ebbbbe",
        ".....essbbe.",
        "....ebkeee..",
        "...ebke.....",
        "..ebke......",
        ".ebke.......",
        "eke.........",
        "ee..........",
    ],
    "planche": [
        "eeeeeeeeeeeeee",
        "esbssssbsssbse",
        "essssbsssssbse",
        "ekkkkkkkkkkkke",
        "eeeeeeeeeeeeee",
    ],
    "colle": [
        "....eeee....",
        "...eppppe...",
        "..eekkkkee..",
        ".erkrrrrkre.",
        ".erreekrrre.",
        ".errekkrrre.",
        ".errrrrrrre.",
        "..errrrrre..",
        "...eeeeee...",
    ],
    "gourde": [
        ".....ee.....",
        "....ekke....",
        "...ssees....",
        "..sepppe.s..",
        ".eplppplpe.s",
        "epppepppppes",
        "eplpppplppe.",
        "epppplppppe.",
        ".epppppple..",
        "..eeeeeee...",
    ],
    "torche_longue": [
        ".........c..",
        "........cac.",
        "........asa.",
        ".......caspa",
        "......eeeee.",
        ".....esscse.",
        ".....ekcke..",
        "....ebke....",
        "...ebke.....",
        "..ebke......",
        ".ebke.......",
        "eke.........",
        "ee..........",
    ],
    "torche_longue_eteinte": [
        ".........t..",
        "........t...",
        ".........t..",
        "............",
        "......eeeee.",
        ".....esrtre.",
        ".....ertre..",
        "....ebke....",
        "...ebke.....",
        "..ebke......",
        ".ebke.......",
        "eke.........",
        "ee..........",
    ],
}

# Tenus en main : 7 × 14, la main serre la ligne 11 (comme la torche et le bâton taillé).
MANCHE = ["..ebe.."] * 7 + ["...e..."]
OUTILS = {
    "hache": [".eeee..", "egllle.", "eglllge", ".eslle.", "..ebe..", "..ebe.."] + MANCHE,
    "pioche": ["eeeeeee", "egllsle", "ee.e.ee", "...e...", "..ebe..", "..ebe.."] + MANCHE,
    "pic": ["...e...", "..ele..", "..elg..", "..esg..", "..ebe..", "..ebe.."] + MANCHE,
    "couteau": [".......", ".......", "...e...", "..ele..", "..elg..", "..elg..", "..elg..", "..ess..",
                "..eke..", "..eke..", "..eke..", "..eke..", "..eke..", "...e..."],
    "pelle": [".eeeee.", "ebbbbbe", "ebsbbbe", "ebbbbbe", ".ebbbe.", "..ebe.."] + MANCHE,
}


def corde_enroulee(image):
    """La corde posée sur le plateau : deux anneaux caramel (dessous kraft), le bois visible au milieu."""
    for x in range(11, 19):
        for y in range(4, 9):
            image.putpixel((x, y), COULEURS["s"])
    for x, y in ((12, 4), (13, 4), (14, 4), (15, 4), (16, 4), (17, 4), (11, 5), (18, 5), (11, 6), (18, 6),
                 (13, 6), (14, 6), (15, 6), (16, 6)):
        image.putpixel((x, y), COULEURS["c"])
    for x, y in ((12, 7), (13, 7), (14, 7), (15, 7), (16, 7), (17, 7), (14, 5), (15, 5)):
        image.putpixel((x, y), COULEURS["k"])
    image.putpixel((19, 7), COULEURS["c"])   # le bout qui dépasse
    image.putpixel((20, 8), COULEURS["c"])


def travaille(repos_haut, grimpe_haut):
    """De dos, face à l'établi : un bras levé (1re image de « grimpe », sans monter), puis les bras baissés."""
    planche = Image.new("RGBA", (32, 18))
    planche.alpha_composite(grimpe_haut.crop((0, 0, 16, 18)), (0, 0))
    planche.alpha_composite(repos_haut, (16, 0))
    return planche


def main():
    ecrire = "--apercu" not in sys.argv
    etabli = dessiner(ETABLI, Image.new("RGBA", (28, 18)))
    corde_enroulee(etabli)
    icones = {nom: icone(lignes) for nom, lignes in ICONES.items()}
    outils = {nom: dessiner(lignes, Image.new("RGBA", (7, 14))) for nom, lignes in OUTILS.items()}
    poses = {}
    for variante in ("jour", "nuit"):
        dossier = os.path.join(JEU, "heros", variante)
        repos = Image.open(os.path.join(dossier, "heros_repos_haut.png")).convert("RGBA").crop((0, 0, 16, 18))
        grimpe = Image.open(os.path.join(dossier, "heros_grimpe_haut.png")).convert("RGBA")
        poses[variante] = travaille(repos, grimpe)
    if ecrire:
        def ecrit(image, export, jeu):
            os.makedirs(os.path.dirname(export), exist_ok=True)
            os.makedirs(os.path.dirname(jeu), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
        ecrit(etabli, os.path.join(EXPORT, "decors", "etabli.png"), os.path.join(JEU, "decors", "etabli.png"))
        for nom, image in icones.items():
            ecrit(image, os.path.join(EXPORT, "objets", "icones", f"{nom}.png"), os.path.join(JEU, "objets", "icones", f"{nom}.png"))
        for nom, image in outils.items():
            ecrit(image, os.path.join(EXPORT, "objets", "outils", f"{nom}.png"), os.path.join(JEU, "objets", "outils", f"{nom}.png"))
        for variante, planche in poses.items():
            ecrit(planche, os.path.join(EXPORT, "personnages", "heros", variante, "heros_travaille_haut.png"),
                  os.path.join(JEU, "heros", variante, "heros_travaille_haut.png"))
    apercu(etabli, icones, outils, poses)


def apercu(etabli, icones, outils, poses):
    planche = Image.new("RGBA", (280, 64), H("DBC8B0"))
    for i, (nom, image) in enumerate(icones.items()):
        planche.alpha_composite(image, (4 + i * 19, 4))
    # L'établi sur l'herbe, le héros qui y travaille (2 images), et un fantôme papier / abricot (placement).
    for k in range(2):
        fond = Image.new("RGBA", (40, 38), H("5D7052"))
        fond.alpha_composite(etabli, (6, 4))
        fond.alpha_composite(poses["jour"].crop((k * 16, 0, k * 16 + 16, 18)), (12, 18))
        planche.alpha_composite(fond, (4 + k * 42, 24))
    for k, teinte in enumerate(("p", "a")):
        fond = Image.new("RGBA", (34, 24), H("5D7052"))
        fantome = Image.new("RGBA", etabli.size)
        for y in range(etabli.height):
            for x in range(etabli.width):
                if etabli.getpixel((x, y))[3]:
                    fantome.putpixel((x, y), COULEURS[teinte][:3] + (150,))
        fond.alpha_composite(fantome, (3, 3))
        planche.alpha_composite(fond, (92 + k * 36, 24))
    # Les outils tenus en main, à côté du héros debout (de face, main droite).
    debout = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    for i, (nom, image) in enumerate(outils.items()):
        fond = Image.new("RGBA", (20, 24), H("5D7052"))
        fond.alpha_composite(debout, (3, 5))
        fond.alpha_composite(image, (3, 5 + 10 - 11))
        planche.alpha_composite(fond, (166 + i * 22, 24))
    planche.resize((planche.width * 4, planche.height * 4), Image.NEAREST).save(
        os.path.join(EXPORT, "objets", "apercu_etabli.png"))


if __name__ == "__main__":
    main()
