"""Génère les images de la récolte et de l'inventaire.

Usage : python3 art/outils/generer_recolte.py
Sorties :
  art/export/objets/icones/<objet>.png     icônes d'inventaire 16 × 16 (pierre, bois, fibres, champignon, viande crue)
  art/export/decors/sol/brindilles.png     tas de brindilles au sol (12 × 8)
  art/export/interface/main.png            icône « interagir » (9 × 9) au-dessus des objets
  art/export/interface/sac.png             icône du sac (14 × 14) pour le bouton tactile
  art/export/interface/police_3x5.png      police pixel maison (majuscules 3 × 5, voir CARACTERES)
                                           (« --police » : ne refait QUE la police, sans écraser le reste)
  art/export/personnages/heros/<jour|nuit>/heros_ramasse_<direction>.png   héros accroupi
      (remplacé depuis par art/outils/generer_jambes_heros.py : relancer celui-ci APRÈS ce générateur)
  art/export/objets/apercu_recolte.png     aperçu agrandi

Style du héros : aplats, contour encre. Attention : relancer ÉCRASE les PNG, y compris les retouches à la main.
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
COULEURS = {
    "e": H("2A2620"),  # encre
    "p": H("F9F6EF"),  # papier
    "a": H("F0BE86"),  # abricot
    "s": H("E3CD8B"),  # sable
    "c": H("C18845"),  # caramel
    "k": H("6E4A38"),  # kraft
    "b": H("8F6243"),  # bois
    "r": H("3B2A22"),  # écorce sombre
    "l": H("B3AC9E"),  # pierre claire
    "g": H("8A8378"),  # gris
    "t": H("6A645A"),  # taupe
    "d": H("4A4640"),  # pierre sombre
    "v": H("7E8F55"),  # vert tendre
    "m": H("A7B067"),  # vert lumière
}


def motif(lignes, taille):
    """Une lettre = une couleur (voir COULEURS), '.' = transparent. Posé en bas au centre."""
    image = Image.new("RGBA", taille)
    largeur = max(len(l) for l in lignes)
    x0, y0 = (taille[0] - largeur) // 2, taille[1] - len(lignes) - (1 if taille[1] == 16 else 0)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


ICONES = {
    "pierre": [
        ".....eeeee....",
        "...eelllgge...",
        "..elllggggge..",
        ".ellggggggtte.",
        ".elgggggggtte.",
        "egggggggggttde",
        "egggggggttttde",
        "etgggggtttddde",
        ".etttttttddde.",
        "..eeeeeeeeee..",
    ],
    "bois": [
        ".....eeeeeeeee",
        "....essebbbbbe",
        "....escsbbbbke",
        "....essekkkkke",
        ".eeeeeeeeeeee.",
        "essebbbbbbbbe.",
        "escsbbbbbbbke.",
        "essekkkkkkkke.",
        ".eeeeeeeeeee..",
    ],
    "champignon": [
        "....eeee....",
        "..eeaapaee..",
        ".eapaaaaaae.",
        "eaaaaaapaace",
        "eaapaaaaacce",
        "ecccccccccce",
        ".eeeppppeee.",
        "...eppppe...",
        "...epppse...",
        "...eppsse...",
        "..epppssse..",
        "..eeeeeeee..",
    ],
    "viande_crue": [   # fiche docs/fiches/frappe.md
        ".....eeee.....",
        "...eeaaakee...",
        "..eaapaakkke..",
        ".eaaaaakkkkee.",
        ".eaaakkkkkkke.",
        "eaaakkkkkkkre.",
        "eakkkkkkkkrre.",
        ".ekkkkkkrrree.",
        "..eerrrreee.ee",
        "....eeee..eplpe",
        "...........epe.",
    ],
}

BRINDILLES = [
    "....r.......",
    "..bbkr..r...",
    ".r..bbkkbr..",
    "...r.kbbkkr.",
    ".bbkk..rbbkr",
    "r..rkkbr....",
]

MAIN = [
    "...e.e.e.",
    "..epepepe",
    "..epepepe",
    ".eepppppe",
    "epepppppe",
    "eppppppe.",
    ".epppppe.",
    "..eeeee..",
]

SAC = [
    "....eeee....",
    "...ek..ke...",
    "..eeeeeeee..",
    ".ebbbbbbbbe.",
    "ebbbsbbbbkke",
    "ebbseesbbbke",
    "ebbbsbbbbbke",
    "ebbbbbbbbbke",
    "ebbbbbbbbkke",
    ".ekkkkkkkke.",
    "..eeeeeeee..",
]

# Police : chaque caractère fait 3 pixels de large et 7 de haut :
# ligne 0 = accent, lignes 1 à 5 = la lettre, ligne 6 = ce qui descend (virgule, cédille).
CARACTERES = " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+-.,!?:'ÉÈÊÀÂÇÔÛÎÙ×/<>()"
LETTRES = {
    "A": ".#.|#.#|###|#.#|#.#", "B": "##.|#.#|##.|#.#|##.", "C": ".##|#..|#..|#..|.##",
    "D": "##.|#.#|#.#|#.#|##.", "E": "###|#..|##.|#..|###", "F": "###|#..|##.|#..|#..",
    "G": ".##|#..|#.#|#.#|.##", "H": "#.#|#.#|###|#.#|#.#", "I": "###|.#.|.#.|.#.|###",
    "J": "..#|..#|..#|#.#|.#.", "K": "#.#|#.#|##.|#.#|#.#", "L": "#..|#..|#..|#..|###",
    "M": "#.#|###|###|#.#|#.#", "N": "##.|#.#|#.#|#.#|#.#", "O": ".#.|#.#|#.#|#.#|.#.",
    "P": "##.|#.#|##.|#..|#..", "Q": ".#.|#.#|#.#|##.|.##", "R": "##.|#.#|##.|#.#|#.#",
    "S": ".##|#..|.#.|..#|##.", "T": "###|.#.|.#.|.#.|.#.", "U": "#.#|#.#|#.#|#.#|###",
    "V": "#.#|#.#|#.#|.#.|.#.", "W": "#.#|#.#|###|###|#.#", "X": "#.#|#.#|.#.|#.#|#.#",
    "Y": "#.#|#.#|.#.|.#.|.#.", "Z": "###|..#|.#.|#..|###",
    "0": "###|#.#|#.#|#.#|###", "1": ".#.|##.|.#.|.#.|###", "2": "##.|..#|.#.|#..|###",
    "3": "##.|..#|.#.|..#|##.", "4": "#.#|#.#|###|..#|..#", "5": "###|#..|##.|..#|##.",
    "6": ".##|#..|###|#.#|###", "7": "###|..#|.#.|.#.|.#.", "8": "###|#.#|###|#.#|###",
    "9": "###|#.#|###|..#|##.",
    "+": "...|.#.|###|.#.|...", "-": "...|...|###|...|...", ".": "...|...|...|...|.#.",
    ",": "...|...|...|...|.#.", "!": ".#.|.#.|.#.|...|.#.", "?": "##.|..#|.#.|...|.#.",
    ":": "...|.#.|...|.#.|...", "'": ".#.|.#.|...|...|...", "×": "...|#.#|.#.|#.#|...",
    "/": "..#|..#|.#.|#..|#..", " ": "...|...|...|...|...",
    "<": "..#|.#.|#..|.#.|..#", ">": "#..|.#.|..#|.#.|#..",
    "(": ".#.|#..|#..|#..|.#.", ")": ".#.|..#|..#|..#|.#.",
}
ACCENTS = {"É": ("E", "..#"), "È": ("E", "#.."), "Ê": ("E", ".#."), "À": ("A", "#.."), "Â": ("A", ".#."),
           "Ç": ("C", None), "Ô": ("O", ".#."), "Û": ("U", ".#."), "Î": ("I", ".#."), "Ù": ("U", "#..")}


def gerbe_de_fibres():
    """Icône « fibres » : une gerbe de brins (sable, caramel, vert) liée au milieu par un lien kraft,
    évasée en haut et en bas ; contour encre ajouté autour."""
    image = Image.new("RGBA", (16, 16))
    plein = {}
    teintes = ["s", "c", "v", "s", "m", "c", "s"]
    for i in range(7):
        haut, milieu, bas = 2 + 2 * i, 5 + i, 3 + 1.6 * i
        for y in range(2, 15):
            if y <= 8:
                x = haut + (milieu - haut) * (y - 2) / 6
            else:
                x = milieu + (bas - milieu) * (y - 8) / 6
            plein[(round(x), y)] = teintes[i]
    for x in range(4, 13):
        for y in (8, 9):
            if any((x + d, y) in plein for d in (-1, 0, 1)):
                plein[(x, y)] = "k" if y == 9 else "b"
    for (x, y) in list(plein):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            voisin = (x + dx, y + dy)
            if voisin not in plein and 0 <= voisin[0] < 16 and 0 <= voisin[1] < 16:
                image.putpixel(voisin, COULEURS["e"])
    for (x, y), c in plein.items():
        image.putpixel((x, y), COULEURS[c])
    return image


def police():
    image = Image.new("RGBA", (4 * len(CARACTERES), 7))
    for i, car in enumerate(CARACTERES):
        base, accent = ACCENTS.get(car, (car, None))
        lignes = ["..."] + LETTRES[base].split("|") + ["..."]
        if accent:
            lignes[0] = accent
        if car == ",":
            lignes[6] = "#.."
        if car == "Ç":
            lignes[6] = ".#."
        for y, ligne in enumerate(lignes):
            for x, c in enumerate(ligne):
                if c == "#":
                    image.putpixel((4 * i + x, y), (255, 255, 255, 255))   # blanc : le jeu le colore
    return image


def accroupi(image):
    """Héros accroupi, à partir de l'image de repos : le haut du corps descend de 2 pixels,
    les jambes pliées dépassent sur les côtés."""
    nouvelle = Image.new("RGBA", image.size)
    haut = image.crop((0, 0, 16, 14))
    nouvelle.alpha_composite(haut, (0, 2))
    encre = COULEURS["e"]
    for x in (4, 5, 10, 11):                 # genoux pliés
        nouvelle.putpixel((x, 15), encre)
    return nouvelle


def main():
    dossier_icones = os.path.join(EXPORT, "objets", "icones")
    dossier_interface = os.path.join(EXPORT, "interface")
    os.makedirs(dossier_icones, exist_ok=True)
    os.makedirs(dossier_interface, exist_ok=True)
    apercu = Image.new("RGBA", (16 * 9, 24), H("5D7052"))
    icones = {nom: motif(lignes, (16, 16)) for nom, lignes in ICONES.items()}
    icones["fibres"] = gerbe_de_fibres()
    for i, (nom, icone) in enumerate(icones.items()):
        icone.save(os.path.join(dossier_icones, f"{nom}.png"))
        apercu.alpha_composite(icone, (16 * i, 0))
    brindilles = motif(BRINDILLES, (12, 8))
    brindilles.save(os.path.join(EXPORT, "decors", "sol", "brindilles.png"))
    apercu.alpha_composite(brindilles, (16 * 4 + 2, 6))
    main_ = motif(MAIN, (9, 9))
    main_.save(os.path.join(dossier_interface, "main.png"))
    apercu.alpha_composite(main_, (16 * 5 + 3, 4))
    sac = motif(SAC, (14, 14))
    sac.save(os.path.join(dossier_interface, "sac.png"))
    apercu.alpha_composite(sac, (16 * 6 + 1, 1))
    for variante in ("jour", "nuit"):
        for direction in ("bas", "haut", "cote"):
            dossier = os.path.join(EXPORT, "personnages", "heros", variante)
            repos = Image.open(os.path.join(dossier, f"heros_repos_{direction}.png")).convert("RGBA").crop((0, 0, 16, 16))
            image = accroupi(repos)
            image.save(os.path.join(dossier, f"heros_ramasse_{direction}.png"))
            if variante == "jour" and direction == "cote":
                apercu.alpha_composite(image, (16 * 7, 0))
                apercu.alpha_composite(repos, (16 * 8, 0))
    lettres = police()
    lettres.save(os.path.join(dossier_interface, "police_3x5.png"))
    exemple = "+2 FIBRES  SAC PLEIN"
    for i, car in enumerate(exemple):
        n = CARACTERES.index(car)
        glyphe = lettres.crop((4 * n, 0, 4 * n + 4, 7))
        fond = Image.new("RGBA", (4, 7))
        for y in range(7):
            for x in range(4):
                if glyphe.getpixel((x, y))[3]:
                    fond.putpixel((x, y), COULEURS["p"])
        apercu.alpha_composite(fond, (2 + 4 * i, 17))
    apercu.resize((apercu.width * 6, apercu.height * 6), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_recolte.png"))


def seulement_police():
    """Ne refait que la police (l'image accroupie du héros vient maintenant de generer_jambes_heros.py)."""
    chemin = os.path.join(EXPORT, "interface", "police_3x5.png")
    police().save(chemin)
    shutil.copy(chemin, os.path.join(RACINE, "game", "assets", "polices", "police_3x5.png"))


if __name__ == "__main__":
    if "--police" in sys.argv:
        seulement_police()
    else:
        main()
