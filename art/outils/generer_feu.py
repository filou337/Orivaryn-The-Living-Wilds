"""Génère le foyer (feu de camp), ses flammes et le baluchon.

Usage : python3 art/outils/generer_feu.py
Sorties :
  art/export/decors/feu/foyer_eteint.png      cercle de pierres, bûches noircies, cendres (20 × 14)
  art/export/decors/feu/foyer_allume.png      cercle de pierres, bûches croisées (20 × 14)
  art/export/decors/feu/flammes_vif.png       4 images de 12 × 16 (flammes hautes)
  art/export/decors/feu/flammes_faible.png    4 images de 12 × 16 (flammes basses, feu qui faiblit)
  art/export/decors/baluchon.png              petit sac de toile au sol (12 × 11)
  art/export/decors/feu/apercu_feu.png        aperçu agrandi

Les étincelles, la fumée et le halo de lumière sont dessinés par le jeu (game/scripts/monde/feu_de_camp.gd).
Attention : relancer ÉCRASE les PNG, y compris les retouches faites à la main.
"""
import os

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export", "decors")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
COULEURS = {
    "e": H("2A2620"), "p": H("F9F6EF"), "a": H("F0BE86"), "s": H("E3CD8B"), "c": H("C18845"),
    "k": H("6E4A38"), "b": H("8F6243"), "r": H("3B2A22"), "l": H("B3AC9E"), "g": H("8A8378"),
    "t": H("6A645A"), "d": H("4A4640"),
}


def motif(lignes, taille):
    image = Image.new("RGBA", taille)
    largeur = max(len(l) for l in lignes)
    x0, y0 = (taille[0] - largeur) // 2, taille[1] - len(lignes)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


# Cercle de pierres vu en 3/4 (pierres du fond plus petites), bûches croisées au centre.
FOYER_ALLUME = [
    "......elle.ele......",
    "...eleglge.egle.....",
    "..egged..bk..dgle...",
    ".egle...ebbk...egle.",
    ".egd..ekbbbbke..dge.",
    "elge.ebbkbbkbbke.ge.",
    "eggd.ekkbkkbkkke.dge",
    "egge..ekkkkkkke..gge",
    ".eglle.eeeeeee.elge.",
    "..eggeleleeeleeggde.",
    "...eddgggeggggdde...",
    "....eeeeeeeeeee.....",
]
FOYER_ETEINT = [
    "......elle.ele......",
    "...eleglge.egle.....",
    "..egged..rr..dgle...",
    ".egle...errr...egle.",
    ".egd..errtrrre..dge.",
    "elge.errtrrtrrre.ge.",
    "eggd.ettttdtttte.dge",
    "egge..etdgtdtde..gge",
    ".eglle.eeeeeee.elge.",
    "..eggeleleeeleeggde.",
    "...eddgggeggggdde...",
    "....eeeeeeeeeee.....",
]
# Flammes : 4 images qui ondulent. c = caramel (bord), a = abricot, s = sable, p = papier (cœur).
FLAMMES_VIF = [
    [
        ".....c......",
        ".....ac.....",
        "....cac.....",
        "....casc....",
        "...caasc..c.",
        "...casac.cac",
        "..caspsac.c.",
        "..caspssac..",
        ".caasppsac..",
        ".casppppsac.",
        ".caspppssac.",
        "..cassssac..",
    ],
    [
        "......c.....",
        ".....cac....",
        ".....cac....",
        "....caasc...",
        "..c.casac...",
        ".cac.casac..",
        "..c.caspsac.",
        "...caspssac.",
        "..caasppsac.",
        ".casppppsac.",
        ".casspppsac.",
        "..cassssac..",
    ],
    [
        "............",
        "....c.......",
        "....ac......",
        "....cac..c..",
        "...caasc.ac.",
        "...casac.c..",
        "..caspsac...",
        "..cassppac..",
        ".caasppsac..",
        ".casppppsac.",
        ".caspppssac.",
        "..cassssac..",
    ],
    [
        ".......c....",
        "......ca....",
        ".....cac....",
        ".c..casc....",
        "cac.caasc...",
        ".c..casac...",
        "...caspsac..",
        "..caspssac..",
        "..caasppsac.",
        ".casppppsac.",
        ".casspppsac.",
        "..cassssac..",
    ],
]
FLAMMES_FAIBLE = [
    [".....c.....", "....cac....", "...casac...", "..caspsac..", "..caspssac.", "..cassssac."],
    [".....c.....", ".....cac...", "...caasc...", "..caspsac..", ".casppsac..", "..cassssac."],
    ["...........", "....cac....", "...cassc...", "..caspsac..", "..casppsac.", "..cassssac."],
    ["......c....", "....cac....", "...casac...", "..casspac..", "..caspssac.", "..cassssac."],
]
BALUCHON = [
    "....es.se...",
    ".....ese....",
    "...eesseee..",
    "..ebbsbbkke.",
    ".ebbbsbbbkke",
    ".ebbbbbbbkke",
    "ebbbbbbbbbke",
    "ebbbbbbbbkke",
    ".ekkkkkkkke.",
    "..eeeeeeee..",
]


def bande(images, taille):
    resultat = Image.new("RGBA", (taille[0] * len(images), taille[1]))
    for i, lignes in enumerate(images):
        resultat.paste(motif(lignes, taille), (taille[0] * i, 0))
    return resultat


def main():
    dossier = os.path.join(EXPORT, "feu")
    os.makedirs(dossier, exist_ok=True)
    allume, eteint = motif(FOYER_ALLUME, (20, 14)), motif(FOYER_ETEINT, (20, 14))
    vif, faible = bande(FLAMMES_VIF, (12, 16)), bande(FLAMMES_FAIBLE, (12, 16))
    baluchon = motif(BALUCHON, (12, 11))
    allume.save(os.path.join(dossier, "foyer_allume.png"))
    eteint.save(os.path.join(dossier, "foyer_eteint.png"))
    vif.save(os.path.join(dossier, "flammes_vif.png"))
    faible.save(os.path.join(dossier, "flammes_faible.png"))
    baluchon.save(os.path.join(EXPORT, "baluchon.png"))
    apercu = Image.new("RGBA", (100, 24), H("5D7052"))
    apercu.alpha_composite(eteint, (2, 8))
    for i, (flammes, x) in enumerate(((vif, 26), (faible, 50))):
        apercu.alpha_composite(allume, (x, 8))
        apercu.alpha_composite(flammes.crop((0, 0, 12, 16)), (x + 4, 0))
    apercu.alpha_composite(baluchon, (78, 12))
    apercu.resize((apercu.width * 8, apercu.height * 8), Image.NEAREST).save(os.path.join(dossier, "apercu_feu.png"))


if __name__ == "__main__":
    main()
