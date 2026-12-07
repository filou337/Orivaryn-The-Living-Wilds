"""Génère les pièges (fiche docs/fiches/pieges.md) : collet, assommoir, fosse à pieux, mâchoires, chacun dans ses
états (armé, avec une prise, déclenché ou cassé), leurs icônes, le lapin pris et l'appât.

Usage : python3 art/outils/generer_pieges.py            (écrit les images)
        python3 art/outils/generer_pieges.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu, game/assets/sprites/) :
  objets/icones/<collet|assommoir|machoires>.png      icônes 16 × 16
  decors/pieges/<piege>_<etat>.png                    posés au sol, 16 de large, le pied en bas
  art/export/objets/apercu_pieges.png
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
    "t": H("6A645A"), "d": H("4A4640"), "f": H("E8DCC0"), "v": H("A8473A"), "o": H("1E1B17"),
}

# Le collet : deux piquets, la boucle de corde (caramel) tendue entre eux, au ras du sol.
COLLET_ARME = [
    "..e.......e.",
    ".ebe.....ebe",
    ".ebecccccebe",
    ".ebc.....cbe",
    ".ebc.....cbe",
    "..ecccccce..",
]
# Le lapin pris (couché, les yeux fermés), qu'on pose sur le collet ou sous la pierre.
LAPIN_PRIS = [
    "..ee......",
    ".ellee....",
    "eggggggee.",
    "eggggggggee",
    ".eeggegggfe",
    "...e..e.ee.",
]
# L'assommoir : une pierre plate en équilibre sur des bâtons en « 4 ».
ASSOMMOIR_ARME = [
    "..eeeeeeeeee..",
    ".ellllllllgge.",
    ".egggggggggte.",
    "..eeeeeeeeee..",
    "....eb...e....",
    "....eb..eb....",
    "....ebeebe....",
    "....ebbbe.....",
    "....eb.e......",
    "....eb........",
    "....ee........",
]
# Déclenché : la pierre tombée à plat, un bâton qui dépasse.
ASSOMMOIR_TOMBE = [
    "......eb......",
    "..eeeeeebeee..",
    ".ellllllllgge.",
    ".egggggggggte.",
    "..eeeeeeeeee..",
]
# La fosse : un trou sombre, la terre retournée autour, les pieux de bois taillé qui pointent.
FOSSE_ARMEE = [
    "...kkkkkkkkkk...",
    "..kbbbbbbbbbbk..",
    ".kbeooooooooebk.",
    ".kbo.s..s..sobk.",
    "kbeo.e.se.se.obk",
    "kbeos.e.b.eb.obk",
    "kbeoeb.eb.eb.obk",
    ".kbooooooooooobk",
    ".kbbbbbbbbbbbbk.",
    "..kkkkkkkkkkkk..",
]
FOSSE_CASSEE = [
    "...kkkkkkkkkk...",
    "..kbbbbbbbbbbk..",
    ".kbeooooooooebk.",
    ".kbo.........obk",
    "kbeo...e....oobk",
    "kbeo.e.b..e..obk",
    "kbeoeb.e.ebe.obk",
    ".kbooooooooooobk",
    ".kbbbbbbbbbbbbk.",
    "..kkkkkkkkkkkk..",
]
# Les mâchoires : deux arcs de bois de cerf dentés, liés par la corde, sur une planchette.
MACHOIRES_OUVERTES = [
    "es.s.s..s.s.se",
    "es..........se",
    ".es........se.",
    "..essccccsse..",
    ".ekbbbbbbbbke.",
    "..eeeeeeeeee..",
]
MACHOIRES_FERMEES = [
    "....esssse....",
    "...esssssse...",
    "..essccccsse..",
    ".ekbbbbbbbbke.",
    "..eeeeeeeeee..",
]
# L'appât : un morceau de viande crue.
APPAT = [
    ".evve.",
    "evvave",
    "evvvve",
    ".eeee.",
]

PIEGES = {
    "collet_arme": (COLLET_ARME, []),
    "collet_pris": (COLLET_ARME, [(LAPIN_PRIS, 1, -1)]),
    "assommoir_arme": (ASSOMMOIR_ARME, []),
    "assommoir_tombe": (ASSOMMOIR_TOMBE, []),
    "assommoir_pris": (ASSOMMOIR_TOMBE, [(LAPIN_PRIS, 2, 0)]),
    "fosse_armee": (FOSSE_ARMEE, []),
    "fosse_cassee": (FOSSE_CASSEE, []),
    "machoires_ouvertes": (MACHOIRES_OUVERTES, []),
    "machoires_fermees": (MACHOIRES_FERMEES, []),
    "appat": (APPAT, []),
}


def dessiner(lignes, image, x0=0, y0=0):
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c not in ". " and 0 <= x0 + x < image.width and 0 <= y0 + y < image.height:
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def piege(lignes, dessus):
    """Une image de 16 de large, le pied en bas ; `dessus` : (dessin, x, décalage vers le bas) posés par-dessus."""
    hauteur = len(lignes) + 2
    image = Image.new("RGBA", (16, max(hauteur, 8)))
    largeur = max(len(l) for l in lignes)
    y0 = image.height - len(lignes)
    dessiner(lignes, image, (16 - largeur) // 2, y0)
    for dessin, x, dy in dessus:
        dessiner(dessin, image, x, image.height - len(dessin) + dy)
    return image


def icone(lignes):
    largeur = max(len(l) for l in lignes)
    return dessiner(lignes, Image.new("RGBA", (16, 16)), (16 - largeur) // 2, (16 - len(lignes)) // 2)


def main():
    ecrire = "--apercu" not in sys.argv
    images = {os.path.join("decors", "pieges", f"{nom}.png"): piege(*v) for nom, v in PIEGES.items()}
    icones = {"collet": icone(COLLET_ARME), "assommoir": icone(ASSOMMOIR_ARME), "machoires": icone(MACHOIRES_OUVERTES)}
    for nom, image in icones.items():
        images[os.path.join("objets", "icones", f"{nom}.png")] = image
    if ecrire:
        for chemin, image in images.items():
            export, jeu = os.path.join(EXPORT, chemin), os.path.join(JEU, chemin)
            for c in (export, jeu):
                os.makedirs(os.path.dirname(c), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
    # Aperçu : les icônes sur le papier ; sur l'herbe, chaque piège dans ses états, le héros pour l'échelle, et
    # un appât posé sur les mâchoires.
    apercu = Image.new("RGBA", (240, 54), H("5D7052"))
    papier = Image.new("RGBA", (240, 22), H("DBC8B0"))
    for i, image in enumerate(icones.values()):
        papier.alpha_composite(image, (4 + i * 20, 3))
    apercu.alpha_composite(papier, (0, 0))
    heros = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    apercu.alpha_composite(heros, (4, 32))
    x = 24
    for nom in ["collet_arme", "collet_pris", "assommoir_arme", "assommoir_tombe", "assommoir_pris", "fosse_armee",
                "fosse_cassee", "machoires_ouvertes", "machoires_fermees"]:
        image = images[os.path.join("decors", "pieges", f"{nom}.png")]
        apercu.alpha_composite(image, (x, 50 - image.height))
        x += 19
    ouvertes = images[os.path.join("decors", "pieges", "machoires_ouvertes.png")].copy()
    ouvertes.alpha_composite(images[os.path.join("decors", "pieges", "appat.png")], (0, -1))
    apercu.alpha_composite(ouvertes, (x + 2, 50 - ouvertes.height))
    os.makedirs(os.path.join(EXPORT, "objets"), exist_ok=True)
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_pieges.png"))


if __name__ == "__main__":
    main()
