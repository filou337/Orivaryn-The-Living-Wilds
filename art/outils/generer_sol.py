"""Génère les dessins de la pioche, du pic et de la pelle : icônes (silex, argile, ver), éclats d'un rocher cassé,
trou creusé, tas de terre d'une souche arrachée.

Usage : python3 art/outils/generer_sol.py            (écrit les images)
        python3 art/outils/generer_sol.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu) :
  art/export/objets/icones/{silex,argile,ver}.png     icônes 16 × 16
  art/export/decors/sol/{eclats,trou,tas_terre}.png   au sol
  art/export/decors/apercu_sol.png                    aperçu agrandi
Fiche : docs/fiches/pioche_pelle.md
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
C = {"e": H("2A2620"), "p": H("F9F6EF"), "l": H("B3AC9E"), "g": H("8A8378"), "t": H("6A645A"),
     "d": H("4A4640"), "k": H("6E4A38"), "b": H("8F6243"), "r": H("3B2A22"), "c": H("C18845"),
     "a": H("F0BE86"), "s": H("E3CD8B"), "o": H("A85A3C")}

ICONES = {
    # Un éclat de silex : sombre, bords tranchants clairs, cassure conchoïdale.
    "silex": [
        "....eee.....",
        "...elgde....",
        "..elddtde...",
        ".elgdtdtde..",
        "elgdddttdde.",
        "eltdtddtdtde",
        ".eltddtdtde.",
        "..eelgdtde..",
        "....eeee....",
    ],
    # Une motte d'argile ocre, lisse, une empreinte de doigt.
    "argile": [
        "...eeeeee...",
        "..eaacccce..",
        ".eacccocccce",
        "eaccooccocce",
        "ecccoccccoce",
        "ecocccccccoe",
        ".eoccoccooe.",
        "..eeeeeeee..",
    ],
    # Un ver de terre rose-ocre qui ondule.
    "ver": [
        "..........ee",
        ".........eae",
        "..eee...eae.",
        ".eaaae..eae.",
        "eae.eaeeae..",
        "ee...eaaae..",
        ".....eeee...",
    ],
}
SOL = {
    # Éclats gris d'un rocher cassé, éparpillés (16 × 7).
    "eclats": [
        "...l.......g....",
        "..ldg..t...lt...",
        ".......dl.....g.",
        "lg..t........ld.",
        ".d....lgt..g....",
        "......td...dl..t",
        "..g.............",
    ],
    # Un trou creusé : ovale sombre, bord de terre (14 × 7).
    "trou": [
        "....bbbbbb....",
        "..bbkrrrrkbb..",
        ".bkrreeeerrkb.",
        "bkreeeeeeeerkb",
        ".bkrreeeerrkb.",
        "..bbkkkkkkbb..",
        "....bbbbbb....",
    ],
    # Le tas de terre retournée d'une souche arrachée (12 × 6).
    "tas_terre": [
        "....kkkk....",
        "..kbbkbbkk..",
        ".kbkbbbkbbk.",
        "kbbbkbbbkbbk",
        "rkkbkkkbkkkr",
        ".rrrrrrrrrr.",
    ],
}


def dessiner(lignes, taille=None):
    largeur = max(len(l) for l in lignes)
    image = Image.new("RGBA", taille or (largeur, len(lignes)))
    x0 = (image.width - largeur) // 2
    y0 = (image.height - len(lignes)) // 2
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), C[c])
    return image


def main():
    ecrire = "--apercu" not in sys.argv
    icones = {n: dessiner(l, (16, 16)) for n, l in ICONES.items()}
    sol = {n: dessiner(l) for n, l in SOL.items()}
    if ecrire:
        for n, im in icones.items():
            chemin = os.path.join(EXPORT, "objets", "icones", n + ".png")
            im.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "objets", "icones", n + ".png"))
        os.makedirs(os.path.join(EXPORT, "decors", "sol"), exist_ok=True)
        os.makedirs(os.path.join(JEU, "decors", "sol"), exist_ok=True)
        for n, im in sol.items():
            chemin = os.path.join(EXPORT, "decors", "sol", n + ".png")
            im.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "decors", "sol", n + ".png"))
    planche = Image.new("RGBA", (150, 30), H("DBC8B0"))
    for i, n in enumerate(icones):
        planche.alpha_composite(icones[n], (4 + i * 20, 7))
    for i, n in enumerate(sol):
        fond = Image.new("RGBA", (24, 22), H("5D7052"))
        fond.alpha_composite(sol[n], ((24 - sol[n].width) // 2, (22 - sol[n].height) // 2))
        planche.alpha_composite(fond, (66 + i * 27, 4))
    planche.resize((planche.width * 6, planche.height * 6), Image.NEAREST).save(os.path.join(EXPORT, "decors", "apercu_sol.png"))


if __name__ == "__main__":
    main()
