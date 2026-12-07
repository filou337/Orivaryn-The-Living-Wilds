"""Génère l'arbre-refuge (vieux chêne large, 64 × 88) et les poses « assis » et « grimpe » du héros.

Usage : python3 art/outils/generer_arbre_refuge.py            (écrit les images)
        python3 art/outils/generer_arbre_refuge.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : art/export/decors/arbres/refuge_grand_{tronc,feuillage,devant}.png
          art/export/personnages/heros/<jour|nuit>/heros_{assis_bas,grimpe_haut}.png
          (toutes copiées dans le jeu), art/export/decors/arbres/apercu_refuge.png
Fiche : docs/fiches/arbre_refuge.md

L'arbre se dessine en trois couches, de l'arrière vers l'avant :
  tronc (avec encoches et corde) → feuillage (une couronne ouverte au milieu : la fourche) → devant (une touffe
  posée devant la fourche, qui cache le bas du corps du héros assis). Le jeu dessine le héros entre les deux dernières.
"""
import os
import shutil
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generer_arbres as A

RACINE = A.RACINE
EXPORT_ARBRES = A.SORTIE
JEU = os.path.join(RACINE, "game", "assets", "sprites")

TAILLE = (64, 88)
SIEGE = (32, 50)   # où s'assoit le héros, dans l'image (le pied de l'arbre est en (32, 88))
CHENE = A.ESPECES["chene"]
MODELE = {
    "taille": TAILLE,
    # Une couronne : de grosses touffes en haut et sur les côtés, le milieu reste ouvert (la fourche).
    "touffes": [(32, 14, 12), (17, 20, 10), (47, 20, 10), (11, 32, 9), (53, 32, 9),
                (15, 43, 8), (49, 43, 8), (9, 51, 6), (55, 51, 6), (19, 54, 6), (45, 54, 6)],
    "tronc": {"x": 25, "largeur": 14, "haut": 58, "evase": 3},
    "branches": [],
}
DEVANT = {"taille": TAILLE, "touffes": [(26, 57, 5), (38, 57, 5), (32, 60, 5)], "branches": []}


def ouverture(image):
    """Le creux de la fourche : feuillage sombre et irrégulier au fond (là où la couronne laisse un trou),
    quelques feuilles qui accrochent la lumière, et les deux grosses branches qui partent du tronc."""
    import random
    hasard = random.Random(3)
    cx, cy, rx, ry = 32, 42, 10, 16
    for y in range(TAILLE[1]):
        for x in range(TAILLE[0]):
            dedans = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1
            if dedans and image.getpixel((x, y))[3] == 0:
                tirage = hasard.random()
                couleur = A.VERT_NUIT if tirage < 0.45 else (A.VERT_PROFOND if tirage < 0.93 else A.VERT_MOUSSE)
                image.putpixel((x, y), couleur)
    for depart, bout in (((30, 60), (23, 40)), ((34, 60), (41, 40))):
        for d in (0, 1):
            A.ligne(image, depart[0] + d, depart[1], bout[0] + d, bout[1], A.KRAFT if d else A.BOIS)
    A.ligne(image, 26, SIEGE[1] + 1, 38, SIEGE[1] + 1, A.ECORCE)   # le creux où l'on s'assoit
    return image


def details_tronc(image):
    """Encoches claires en échelle, une branche basse cassée et la vieille corde qui pend."""
    for i, y in enumerate(range(63, 84, 5)):
        x = 28 if i % 2 == 0 else 33
        for dx in range(3):
            image.putpixel((x + dx, y), A.SABLE)
            image.putpixel((x + dx, y + 1), A.ECORCE)
    for d in (0, 1):
        A.ligne(image, 25, 62 + d, 17, 58 + d, A.BOIS if d == 0 else A.KRAFT)
    image.putpixel((16, 58), A.ECORCE)
    for y in range(60, 78):
        image.putpixel((18, y), A.SABLE if y % 3 else A.KRAFT)
    for x, y in ((17, 78), (18, 78), (19, 78), (18, 79)):   # le nœud au bout
        image.putpixel((x, y), A.KRAFT)
    return image


def heros_assis(repos_bas):
    """Assis, de face, jambes pendantes : le haut du corps descend de 3 pixels sur les jambes."""
    image = Image.new("RGBA", (16, 18))
    image.alpha_composite(repos_bas.crop((0, 13, 16, 18)), (0, 13))
    image.alpha_composite(repos_bas.crop((0, 0, 16, 13)), (0, 3))
    return image


def heros_grimpe(repos_haut):
    """2 images de dos : le bras gauche levé (main au-dessus de la tête), puis le droit, le corps un peu plus
    haut sur la 2e. Un bras levé : contour encre, manche grise, main abricot ; le bras qui pendait est effacé."""
    planche = Image.new("RGBA", (32, 18))
    gris, abricot = (138, 131, 120, 255), (240, 190, 134, 255)
    for i, (gauche, monte) in enumerate(((True, 0), (False, 1))):
        case = repos_haut.copy()
        ext, manche = (1, 2) if gauche else (14, 13)        # colonne du contour extérieur, colonne de la manche
        pendant = (2, 3) if gauche else (12, 13)             # le bras qui pendait le long du corps
        for x in pendant:
            for y in (11, 12):
                case.putpixel((x, y), A.ENCRE if x in (3, 12) else (0, 0, 0, 0))
        for y in range(4, 11):
            case.putpixel((ext, y), A.ENCRE)
            case.putpixel((manche, y), gris)
        for x in (ext, manche):
            case.putpixel((x, 2), abricot)
            case.putpixel((x, 3), abricot)
            case.putpixel((x, 1), A.ENCRE)
        if monte:
            case = case.crop((0, 1, 16, 18)).resize((16, 17))
            haut = Image.new("RGBA", (16, 18))
            haut.alpha_composite(case, (0, 0))
            case = haut
        planche.alpha_composite(case, (i * 16, 0))
    return planche


def main():
    ecrire = "--apercu" not in sys.argv
    feuillage, haut, bas = A.feuillage(CHENE, MODELE, graine=7)
    feuillage = ouverture(feuillage)
    tronc = details_tronc(A.tronc(CHENE, MODELE, MODELE["tronc"]["haut"] - 3, graine=8))
    devant, _, _ = A.feuillage(CHENE, DEVANT, graine=9)
    bande = A.vent(feuillage, haut, bas, part=0.3)
    heros = {}
    for variante in ("jour", "nuit"):
        dossier = os.path.join(JEU, "heros", variante)
        repos_bas = Image.open(os.path.join(dossier, "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
        repos_haut = Image.open(os.path.join(dossier, "heros_repos_haut.png")).convert("RGBA").crop((0, 0, 16, 18))
        heros[variante] = {"assis_bas": heros_assis(repos_bas), "grimpe_haut": heros_grimpe(repos_haut)}
    if ecrire:
        for nom, image in (("tronc", tronc), ("feuillage", bande), ("devant", devant)):
            chemin = os.path.join(EXPORT_ARBRES, f"refuge_grand_{nom}.png")
            image.save(chemin)
            shutil.copy(chemin, os.path.join(JEU, "decors", "arbres", f"refuge_grand_{nom}.png"))
        for variante, poses in heros.items():
            for nom, image in poses.items():
                chemin = os.path.join(RACINE, "art", "export", "personnages", "heros", variante, f"heros_{nom}.png")
                image.save(chemin)
                shutil.copy(chemin, os.path.join(JEU, "heros", variante, f"heros_{nom}.png"))
    # Aperçu : l'arbre seul ; l'arbre avec le héros assis ; un grand chêne et le héros debout pour l'échelle ;
    # les deux images « grimpe ».
    apercu = Image.new("RGBA", (64 * 2 + 48 + 60, 92), A.SAUGE)
    for k, avec_heros in enumerate((False, True)):
        x0 = k * 64
        apercu.alpha_composite(tronc, (x0, 2))
        apercu.alpha_composite(feuillage, (x0, 2))
        if avec_heros:
            apercu.alpha_composite(heros["jour"]["assis_bas"], (x0 + SIEGE[0] - 8, 2 + SIEGE[1] - 15))
        apercu.alpha_composite(devant, (x0, 2))
    chene_t = Image.open(os.path.join(JEU, "decors", "arbres", "chene_grand_tronc.png")).convert("RGBA")
    chene_f = Image.open(os.path.join(JEU, "decors", "arbres", "chene_grand_feuillage.png")).convert("RGBA").crop((0, 0, 48, 80))
    apercu.alpha_composite(chene_t, (128, 10))
    apercu.alpha_composite(chene_f, (128, 10))
    debout = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    apercu.alpha_composite(debout, (180, 72))
    apercu.alpha_composite(heros["jour"]["grimpe_haut"], (198, 72))
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(EXPORT_ARBRES, "apercu_refuge.png"))


if __name__ == "__main__":
    main()
