"""Génère la cabane (fiche docs/fiches/cabane.md), étape par étape : le plan (piquets et corde), le sol (plancher,
pierres aux coins), la charpente (poteaux et traverses), les murs (avec la porte), le toit d'écorce, la cheminée ;
et l'icône du plan de cabane.

Vue de dessus en 3/4 : la cabane couvre 3 × 3 cases (48 × 48 px au sol) ; l'image fait 52 × 78, le bas de l'image
est le bord avant de la cabane (son « pied »), centré.

Origine dans le jeu : le milieu du bord avant (x = 26, y = 78 dans l'image).

Usage : python3 art/outils/generer_cabane.py            (écrit les images)
        python3 art/outils/generer_cabane.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties (copiées dans le jeu, game/assets/sprites/) :
  decors/cabane/cabane_<plan|sol|charpente|murs|toit|cheminee>.png
  objets/icones/plan_cabane.png
  art/export/decors/apercu_cabane.png
"""
import os
import shutil
import sys

from PIL import Image, ImageDraw

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")
H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, PAPIER, SABLE, CARAMEL = H("2A2620"), H("F9F6EF"), H("E3CD8B"), H("C18845")
BOIS_CLAIR, BOIS, BOIS_SOMBRE, ECORCE = H("C18845"), H("8F6243"), H("6E4A38"), H("3B2A22")
PIERRE_CLAIRE, PIERRE, PIERRE_SOMBRE = H("B3AC9E"), H("8A8378"), H("6A645A")
NOIR_PORTE = H("1E1B17")

L, HT = 52, 78
X0, X1 = 2, 49           # bords gauche et droit de la cabane au sol
FOND, AVANT = 38, 77     # bord arrière et bord avant du sol
MUR = 22                 # hauteur des murs (et des poteaux)


def plan(d):
    """Quatre piquets aux coins, la corde tendue entre eux."""
    for x, y in [(X0, FOND), (X1, FOND), (X0, AVANT), (X1, AVANT)]:
        d.rectangle([x - 1, y - 5, x, y], fill=BOIS)
        d.point((x - 1, y - 5), fill=ENCRE)
        d.point((x, y - 5), fill=ENCRE)
    for (a, b) in [((X0, FOND - 3), (X1, FOND - 3)), ((X0, AVANT - 3), (X1, AVANT - 3)),
                   ((X0, FOND - 3), (X0, AVANT - 3)), ((X1, FOND - 3), (X1, AVANT - 3))]:
        d.line([a, b], fill=CARAMEL)


def sol(d):
    """Le plancher : des planches en long, un trait d'encre entre elles ; une pierre à chaque coin."""
    d.rectangle([X0, FOND, X1, AVANT], fill=BOIS, outline=ENCRE)
    for y in range(FOND + 4, AVANT, 5):
        d.line([(X0 + 1, y), (X1 - 1, y)], fill=BOIS_SOMBRE)
        d.line([(X0 + 1, y - 4), (X1 - 1, y - 4)], fill=BOIS_CLAIR)
    for i, y in enumerate(range(FOND + 1, AVANT - 1, 5)):   # les joints des planches, décalés
        x = X0 + 8 + (i % 3) * 13
        d.line([(x, y), (x, y + 3)], fill=BOIS_SOMBRE)
    for x, y in [(X0, FOND), (X1, FOND), (X0, AVANT), (X1, AVANT)]:
        d.rectangle([x - 2, y - 2, x + 2, y + 1], fill=PIERRE, outline=ENCRE)
        d.point((x - 1, y - 1), fill=PIERRE_CLAIRE)


def poteaux(d, avant_aussi=True):
    coins = [(X0, FOND), (X1, FOND)] + ([(X0, AVANT), (X1, AVANT)] if avant_aussi else [])
    for x, y in coins:
        d.rectangle([x - 1, y - MUR, x + 1, y], fill=BOIS, outline=ENCRE)
        d.line([(x, y - MUR + 1), (x, y - 1)], fill=BOIS_CLAIR)


def charpente(d):
    """Quatre poteaux et les traverses en haut (les cordes qui les lient, caramel)."""
    poteaux(d)
    for (a, b) in [((X0, FOND - MUR), (X1, FOND - MUR)), ((X0, AVANT - MUR), (X1, AVANT - MUR)),
                   ((X0, FOND - MUR), (X0, AVANT - MUR)), ((X1, FOND - MUR), (X1, AVANT - MUR))]:
        d.line([a, b], fill=BOIS_SOMBRE, width=2)
    for x, y in [(X0, FOND - MUR), (X1, FOND - MUR), (X0, AVANT - MUR), (X1, AVANT - MUR)]:
        d.point((x, y + 1), fill=CARAMEL)


def mur_planches(d, x0, y0, x1, y1):
    d.rectangle([x0, y0, x1, y1], fill=BOIS, outline=ENCRE)
    for y in range(y0 + 4, y1, 4):
        d.line([(x0 + 1, y), (x1 - 1, y)], fill=BOIS_SOMBRE)
        d.line([(x0 + 1, y - 3), (x1 - 1, y - 3)], fill=BOIS_CLAIR)


def murs(d):
    """Le mur du fond et les côtés (vus d'en haut, minces), le mur de devant avec la porte."""
    mur_planches(d, X0, FOND - MUR, X1, FOND)                  # le fond
    d.rectangle([X0, FOND - MUR, X0 + 3, AVANT - MUR], fill=BOIS_SOMBRE, outline=ENCRE)   # côté gauche (le dessus)
    d.rectangle([X1 - 3, FOND - MUR, X1, AVANT - MUR], fill=BOIS_SOMBRE, outline=ENCRE)   # côté droit
    mur_planches(d, X0, AVANT - MUR, X1, AVANT)                # le devant
    porte = [L // 2 - 5, AVANT - 16, L // 2 + 4, AVANT]
    d.rectangle(porte, fill=NOIR_PORTE, outline=ENCRE)
    d.rectangle([porte[0] + 1, porte[1] + 1, porte[2] - 1, porte[3]], fill=BOIS_SOMBRE)
    d.line([(porte[0] + 4, porte[1] + 1), (porte[0] + 4, porte[3])], fill=ECORCE)
    d.point((porte[2] - 2, porte[1] + 8), fill=SABLE)          # la poignée
    poteaux(d)


def toit(d):
    """Le toit d'écorce : la pente de devant, en rangs qui se chevauchent, le faîte en haut ; il déborde un peu."""
    haut, bas = 4, AVANT - MUR + 3
    d.polygon([(X0 - 2, bas), (X1 + 2, bas), (X1, haut), (X0, haut)], fill=BOIS_SOMBRE, outline=ENCRE)
    for i, y in enumerate(range(haut + 4, bas, 5)):
        d.line([(X0, y), (X1, y)], fill=ECORCE)                  # le bas de chaque rang d'écorce
        for x in range(X0 + 2 + (i % 2) * 3, X1 - 1, 6):
            d.line([(x, y - 3), (x + 2, y - 3)], fill=BOIS)      # le relief de l'écorce
    d.line([(X0, haut), (X1, haut)], fill=BOIS, width=2)            # le faîte
    d.line([(X0 - 2, bas), (X1 + 2, bas)], fill=ENCRE)


def cheminee(d):
    """La cheminée de pierres, à droite du toit."""
    x0, x1, y0, y1 = 36, 44, 0, 20
    d.rectangle([x0, y0, x1, y1], fill=PIERRE, outline=ENCRE)
    for y in range(y0 + 3, y1, 4):
        d.line([(x0 + 1, y), (x1 - 1, y)], fill=PIERRE_SOMBRE)
        x = x0 + 2 + (y % 8 == 3) * 3
        d.line([(x, y - 3), (x, y - 1)], fill=PIERRE_SOMBRE)
    d.line([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], fill=NOIR_PORTE)


# Deux couches dans le jeu : au sol (le plan, le plancher : on marche dessus, sous le héros) et debout (poteaux, murs,
# toit, triés avec le héros). Les images « debout » n'ont pas le plancher : le jeu le dessine dessous.
ETAPES = {
    "plan": [plan],
    "sol": [sol],
    "charpente": [charpente],
    "murs": [murs],
    "toit": [murs, toit],
    "cheminee": [murs, toit, cheminee],
}
AU_SOL = ["plan", "sol"]


def etape(nom):
    image = Image.new("RGBA", (L, HT))
    d = ImageDraw.Draw(image)
    for dessiner in ETAPES[nom]:
        dessiner(d)
    return image


def icone():
    """Le plan de cabane : un petit rouleau de papier, le dessin d'une maison à l'encre."""
    image = Image.new("RGBA", (16, 16))
    d = ImageDraw.Draw(image)
    d.rectangle([2, 3, 13, 12], fill=PAPIER, outline=ENCRE)
    d.line([(2, 13), (13, 13)], fill=SABLE)
    d.polygon([(5, 7), (8, 4), (11, 7)], outline=ENCRE)
    d.rectangle([5, 7, 11, 10], outline=ENCRE)
    d.point((8, 10), fill=ENCRE)
    d.point((8, 9), fill=ENCRE)
    return image


# L'intérieur, vu de côté (une vignette du panneau, quand on est dans la cabane) : 112 × 56.
VL, VH = 112, 56
SOL_Y = 44               # le haut du plancher
FENETRE = (14, 12, 29, 25)


def interieur(avec_cheminee):
    """Le mur du fond en planches, le plancher, la fenêtre (le ciel est peint par le jeu), la paillasse en peaux,
    le coffre ; à droite, la cheminée de pierres (le feu est ajouté par le jeu) ou le mur."""
    image = Image.new("RGBA", (VL, VH))
    d = ImageDraw.Draw(image)
    d.rectangle([0, 0, VL - 1, SOL_Y], fill=BOIS)
    for y in range(4, SOL_Y, 5):
        d.line([(0, y), (VL - 1, y)], fill=BOIS_SOMBRE)
        d.line([(0, y - 4), (VL - 1, y - 4)], fill=BOIS_CLAIR)
    for x in (0, 40, 80):
        d.rectangle([x, 0, x + 2, SOL_Y], fill=BOIS_SOMBRE, outline=ENCRE)     # les poteaux
    d.rectangle([0, SOL_Y, VL - 1, VH - 1], fill=BOIS_SOMBRE)
    for y in range(SOL_Y + 3, VH, 4):
        d.line([(0, y), (VL - 1, y)], fill=ECORCE)
    d.line([(0, SOL_Y), (VL - 1, SOL_Y)], fill=ENCRE)
    # La fenêtre : le cadre, la croisée ; le carreau reste transparent (le ciel derrière, peint par le jeu).
    x0, y0, x1, y1 = FENETRE
    d.rectangle([x0 - 1, y0 - 1, x1 + 1, y1 + 1], outline=ENCRE)
    d.rectangle([x0, y0, x1, y1], fill=(0, 0, 0, 0))
    d.line([((x0 + x1) // 2, y0), ((x0 + x1) // 2, y1)], fill=BOIS_SOMBRE)
    d.line([(x0, (y0 + y1) // 2), (x1, (y0 + y1) // 2)], fill=BOIS_SOMBRE)
    d.line([(x0 - 2, y1 + 2), (x1 + 2, y1 + 2)], fill=BOIS_CLAIR)
    # La paillasse : une peau grise sur de la paille, une couverture fauve pliée.
    d.rectangle([4, SOL_Y - 3, 34, SOL_Y + 3], fill=SABLE, outline=ENCRE)
    d.rectangle([6, SOL_Y - 6, 32, SOL_Y - 1], fill=PIERRE, outline=ENCRE)
    d.rectangle([24, SOL_Y - 7, 32, SOL_Y - 2], fill=CARAMEL, outline=ENCRE)
    # Le coffre : planches, bande de fer, serrure.
    d.rectangle([60, SOL_Y - 12, 77, SOL_Y + 1], fill=BOIS, outline=ENCRE)
    d.line([(61, SOL_Y - 8), (76, SOL_Y - 8)], fill=ENCRE)
    d.rectangle([61, SOL_Y - 11, 76, SOL_Y - 9], fill=BOIS_CLAIR)
    d.line([(64, SOL_Y - 11), (64, SOL_Y)], fill=PIERRE_SOMBRE)
    d.line([(73, SOL_Y - 11), (73, SOL_Y)], fill=PIERRE_SOMBRE)
    d.rectangle([68, SOL_Y - 8, 69, SOL_Y - 6], fill=SABLE)
    if avec_cheminee:
        # La cheminée : un massif de pierres jusqu'au plafond, le foyer noir en bas (le feu y brûle).
        d.rectangle([84, 0, VL - 1, SOL_Y + 2], fill=PIERRE, outline=ENCRE)
        for y in range(3, SOL_Y, 4):
            d.line([(85, y), (VL - 2, y)], fill=PIERRE_SOMBRE)
            for x in range(87 + (y % 8 == 3) * 4, VL - 2, 8):
                d.line([(x, y - 3), (x, y - 1)], fill=PIERRE_SOMBRE)
        d.rectangle([88, SOL_Y - 16, 107, SOL_Y + 1], fill=NOIR_PORTE, outline=ENCRE)
        d.rectangle([86, SOL_Y - 18, 109, SOL_Y - 16], fill=PIERRE_CLAIRE, outline=ENCRE)   # le linteau
    else:
        d.rectangle([94, SOL_Y - 22, 97, SOL_Y - 19], fill=BOIS_SOMBRE, outline=ENCRE)    # une patère
        d.rectangle([99, SOL_Y - 20, 104, SOL_Y - 4], fill=PIERRE_SOMBRE, outline=ENCRE)  # un sac pendu
    return image


FOYER = (98, SOL_Y)      # où le jeu pose les flammes (le bas, au milieu du foyer)
ASSIS = (44, SOL_Y + 6)  # où le jeu pose le héros assis (ses pieds)


def main():
    ecrire = "--apercu" not in sys.argv
    images = {os.path.join("decors", "cabane", f"cabane_{nom}.png"): etape(nom) for nom in ETAPES}
    images[os.path.join("objets", "icones", "plan_cabane.png")] = icone()
    images[os.path.join("decors", "cabane", "interieur.png")] = interieur(False)
    images[os.path.join("decors", "cabane", "interieur_cheminee.png")] = interieur(True)
    if ecrire:
        for chemin, image in images.items():
            export, jeu = os.path.join(EXPORT, chemin), os.path.join(JEU, chemin)
            for c in (export, jeu):
                os.makedirs(os.path.dirname(c), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
    # Aperçu : les six étapes sur l'herbe, le héros devant la porte de la dernière, l'icône du plan, et un peu de
    # fumée au-dessus de la cheminée.
    apercu = Image.new("RGBA", (6 * 56 + 24, 96), H("5D7052"))
    for i, nom in enumerate(ETAPES):
        if nom not in AU_SOL:   # le plancher, dessous (comme dans le jeu)
            apercu.alpha_composite(images[os.path.join("decors", "cabane", "cabane_sol.png")], (4 + i * 56, 96 - HT - 6))
        apercu.alpha_composite(images[os.path.join("decors", "cabane", f"cabane_{nom}.png")], (4 + i * 56, 96 - HT - 6))
    d = ImageDraw.Draw(apercu)
    for k, (x, y) in enumerate([(44, -4), (46, -9), (43, -14)]):
        d.ellipse([4 + 5 * 56 + x - 2 + k, 96 - HT - 6 + y - 2, 4 + 5 * 56 + x + 2 + k, 96 - HT - 6 + y + 2],
                  fill=(179, 172, 158, 200 - 50 * k))
    heros = Image.open(os.path.join(JEU, "heros", "jour", "heros_repos_haut.png")).convert("RGBA").crop((0, 0, 16, 18))
    apercu.alpha_composite(heros, (4 + 5 * 56 + L // 2 - 8, 96 - 18 - 2))
    apercu.alpha_composite(images[os.path.join("objets", "icones", "plan_cabane.png")], (6 * 56 + 4, 4))
    os.makedirs(os.path.join(EXPORT, "decors"), exist_ok=True)
    apercu.resize((apercu.width * 3, apercu.height * 3), Image.NEAREST).save(os.path.join(EXPORT, "decors", "apercu_cabane.png"))
    # Aperçu de l'intérieur : sans cheminée le jour, avec la cheminée allumée la nuit ; le héros assis.
    vignettes = Image.new("RGBA", (VL * 2 + 12, VH + 8), H("DBC8B0"))
    assis = Image.open(os.path.join(JEU, "heros", "jour", "heros_assis_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    assis_nuit = Image.open(os.path.join(JEU, "heros", "nuit", "heros_assis_bas.png")).convert("RGBA").crop((0, 0, 16, 18))
    flammes = Image.open(os.path.join(JEU, "decors", "feu", "flammes_vif.png")).convert("RGBA").crop((0, 0, 16, 16))
    for i, (cheminee, ciel, heros_img) in enumerate([(False, H("8FB0A4"), assis), (True, H("2E3A4A"), assis_nuit)]):
        v = Image.new("RGBA", (VL, VH), ciel)
        if cheminee:
            ImageDraw.Draw(v).point((24, 15), fill=PAPIER)   # une étoile
        v.alpha_composite(interieur(cheminee))
        if cheminee:
            v.alpha_composite(flammes, (FOYER[0] - 8, FOYER[1] - 16))
            sombre = Image.new("RGBA", (VL, VH), (20, 24, 40, 90))
            v.alpha_composite(sombre)
            for r in range(60, 10, -10):   # des cercles de plus en plus petits : un halo doux
                couche = Image.new("RGBA", (VL, VH))
                ImageDraw.Draw(couche).ellipse([FOYER[0] - r, FOYER[1] - r * 2 // 3, FOYER[0] + r, FOYER[1] + r * 2 // 3],
                                               fill=(240, 190, 134, 14))
                v.alpha_composite(couche)
        v.alpha_composite(heros_img, (ASSIS[0] - 8, ASSIS[1] - 18))
        vignettes.alpha_composite(v, (4 + i * (VL + 4), 4))
    vignettes.resize((vignettes.width * 4, vignettes.height * 4), Image.NEAREST).save(os.path.join(EXPORT, "decors", "apercu_cabane_interieur.png"))


if __name__ == "__main__":
    main()
