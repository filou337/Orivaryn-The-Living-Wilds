"""Génère l'arc et les flèches (fiche docs/fiches/arc.md) : trois arcs (simple, renforcé, de chasseur) en icône et
tenus en main (relâché et bandé), l'icône des flèches, la flèche en vol et la flèche plantée au sol.

Usage : python3 art/outils/generer_arc.py            (écrit les images)
        python3 art/outils/generer_arc.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu, game/assets/sprites/) :
  objets/icones/<arc|arc_renforce|arc_chasseur|fleche>.png       icônes 16 × 16
  objets/outils/<arc|arc_renforce|arc_chasseur>.png              tenu, relâché, 11 × 16 (la main serre la ligne 8)
  objets/outils/<arc|arc_renforce|arc_chasseur>_bande.png        tenu, bandé, flèche encochée, 11 × 16
  objets/fleche_vol.png            la flèche en vol, 9 × 3, pointe à droite (le jeu la tourne)
  objets/fleche_plantee.png        la flèche plantée au sol, 5 × 7
  art/export/objets/apercu_arc.png
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
# Les couleurs de la palette maîtresse (les mêmes lettres que generer_chasse.py).
COULEURS = {
    "e": H("2A2620"), "p": H("F9F6EF"), "a": H("F0BE86"), "s": H("E3CD8B"), "c": H("C18845"),
    "k": H("6E4A38"), "b": H("8F6243"), "r": H("3B2A22"), "l": H("B3AC9E"), "g": H("8A8378"),
    "t": H("6A645A"), "d": H("4A4640"), "f": H("E8DCC0"),
}
# Chaque arc : le bois (1), son ombre (2), les bouts (3), la poignée (4), les liens sur les branches (5).
#   simple : branche brune, poignée de corde ;  renforcé : bouts en bois de cerf, liens caramel ;
#   de chasseur : bois sombre, bouts en bois de cerf, poignée de cuir (peau de cerf).
ARCS = {
    "arc": {"1": "b", "2": "k", "3": "b", "4": "c", "5": "b"},
    "arc_renforce": {"1": "b", "2": "k", "3": "s", "4": "c", "5": "c"},
    "arc_chasseur": {"1": "k", "2": "r", "3": "s", "4": "a", "5": "s"},
}

# Tenu en main, relâché : la corde (f) droite à gauche, le bois qui bombe vers la droite (le héros regarde à
# droite ; le jeu le retourne). La main serre la poignée (4), lignes 7-8.
TENU = [
    "...3e......",
    "...e3e.....",
    "...f.12e...",
    "...f..12e..",
    "...f...52e.",
    "...f....1e.",
    "...f....1e.",
    "...f....4e.",
    "...f....4e.",
    "...f....1e.",
    "...f....1e.",
    "...f...52e.",
    "...f..12e..",
    "...f.12e...",
    "...e3e.....",
    "...3e......",
]
# Bandé : la corde tirée en V jusqu'à la main arrière, la flèche encochée (pointe de silex à droite).
BANDE = [
    "...3e......",
    "...e3e.....",
    "...f.12e...",
    "..f...12e..",
    "..f....52e.",
    ".f......1e.",
    ".f......1e.",
    "ppbbbbbb4dl",
    "f.......4e.",
    ".f......1e.",
    ".f......1e.",
    "..f....52e.",
    "..f...12e..",
    "...f.12e...",
    "...e3e.....",
    "...3e......",
]
# Icône des flèches : trois flèches en faisceau, pointes de silex, empennage clair.
ICONE_FLECHES = [
    "..........dl.",
    ".........dld.",
    "......dl.bd..",
    ".....dldb....",
    "......bb.....",
    ".....b.b.....",
    "....b.b......",
    "...b.b.......",
    "..b.b........",
    ".pb.b........",
    "pp.bp........",
    ".p.pp........",
    "...p.........",
]
FLECHE_VOL = [
    "p......e.",
    "ppbbbbbtl",
    "p......e.",
]
FLECHE_PLANTEE = [
    "p.p..",
    ".pp..",
    "..b..",
    "...b.",
    "...b.",
    "..ege",
    ".g...",
]


def dessiner(lignes, image, x0=0, y0=0, teintes=None):
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if teintes and c in teintes:
                c = teintes[c]
            if c not in ". ":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def icone(lignes, teintes=None):
    largeur = max(len(l) for l in lignes)
    return dessiner(lignes, Image.new("RGBA", (16, 16)), (16 - largeur) // 2, (16 - len(lignes)) // 2, teintes)


def main():
    ecrire = "--apercu" not in sys.argv
    images = {}
    for nom, teintes in ARCS.items():
        images[os.path.join("objets", "icones", f"{nom}.png")] = icone(TENU, teintes)
        images[os.path.join("objets", "outils", f"{nom}.png")] = dessiner(TENU, Image.new("RGBA", (11, 16)), 0, 0, teintes)
        images[os.path.join("objets", "outils", f"{nom}_bande.png")] = dessiner(BANDE, Image.new("RGBA", (11, 16)), 0, 0, teintes)
    images[os.path.join("objets", "icones", "fleche.png")] = icone(ICONE_FLECHES)
    images[os.path.join("objets", "fleche_vol.png")] = dessiner(FLECHE_VOL, Image.new("RGBA", (9, 3)))
    images[os.path.join("objets", "fleche_plantee.png")] = dessiner(FLECHE_PLANTEE, Image.new("RGBA", (5, 7)))
    if ecrire:
        for chemin, image in images.items():
            export, jeu = os.path.join(EXPORT, chemin), os.path.join(JEU, chemin)
            for c in (export, jeu):
                os.makedirs(os.path.dirname(c), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
    # Aperçu : les icônes sur le papier ; puis, sur l'herbe, le héros de côté avec chaque arc relâché puis bandé,
    # une flèche en vol et une flèche plantée.
    apercu = Image.new("RGBA", (200, 56), H("5D7052"))
    papier = Image.new("RGBA", (200, 24), H("DBC8B0"))
    for i, nom in enumerate(["arc", "arc_renforce", "arc_chasseur"]):
        papier.alpha_composite(images[os.path.join("objets", "icones", f"{nom}.png")], (4 + i * 20, 4))
    papier.alpha_composite(images[os.path.join("objets", "icones", "fleche.png")], (64, 4))
    apercu.alpha_composite(papier, (0, 0))
    heros = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_cote.png")).convert("RGBA").crop((0, 0, 16, 18))
    x = 4
    for nom in ["arc", "arc_renforce", "arc_chasseur"]:
        for suffixe in ("", "_bande"):
            apercu.alpha_composite(heros, (x, 32))
            apercu.alpha_composite(images[os.path.join("objets", "outils", f"{nom}{suffixe}.png")], (x + 10, 32 + 10 - 8))
            x += 26
    apercu.alpha_composite(images[os.path.join("objets", "fleche_vol.png")], (x + 2, 40))
    apercu.alpha_composite(images[os.path.join("objets", "fleche_plantee.png")], (x + 16, 44))
    os.makedirs(os.path.join(EXPORT, "objets"), exist_ok=True)
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_arc.png"))


if __name__ == "__main__":
    main()
