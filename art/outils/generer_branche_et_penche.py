"""Génère la branche (icône 16 × 16 et branche au sol 12 × 8) et la pose « penché » du héros (récolte progressive).

Usage : python3 art/outils/generer_branche_et_penche.py            (écrit les images)
        python3 art/outils/generer_branche_et_penche.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : art/export/objets/icones/branche.png, art/export/decors/sol/branche.png,
          art/export/personnages/heros/<jour|nuit>/heros_penche_<bas|haut|cote>.png
          (toutes copiées dans le jeu), art/export/objets/apercu_branche_penche.png
Fiche : docs/fiches/recolte_progressive.md

La pose « penché » part de la pose de repos (16 × 18) : le haut du corps (tête et buste, rangées 0 à 12)
descend d'un pixel ; de profil, il avance aussi d'un pixel vers l'avant (il se penche vers l'objet).
"""
import os
import shutil
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generer_recolte import motif, H   # les mêmes couleurs que les autres icônes

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets")

BRANCHE = [   # e encre, b bois, k kraft, r écorce sombre, v vert tendre, m vert lumière
    "...........ee.",
    "..........evme",
    "......ee..evve",
    ".....evme.ebe.",
    ".....evve.ebe.",
    "......eke.ebe.",
    "......ebeebe..",
    "......ebbbke..",
    ".....ebbkke...",
    "....ebbke.....",
    "...ebbke......",
    "..ebbke.......",
    ".ebkre........",
    ".erre.........",
    "..ee..........",
]

BRANCHE_SOL = [
    "........ee..",
    ".......eve..",
    "..eeeeeeke..",
    ".ebbbbbbbkee",
    "erkkkkkkkke.",
    ".eeeeeeeee..",
]

HAUT_DU_CORPS = 13   # rangées 0 à 12 : tête et buste


def penche(repos, direction):
    image = Image.new("RGBA", repos.size)
    image.alpha_composite(repos.crop((0, HAUT_DU_CORPS, 16, 18)), (0, HAUT_DU_CORPS))   # les jambes ne bougent pas
    avance = 1 if direction == "cote" else 0
    image.alpha_composite(repos.crop((0, 0, 16, HAUT_DU_CORPS)), (avance, 1))
    return image


def main():
    ecrire = "--apercu" not in sys.argv
    icone = motif(BRANCHE, (16, 16))
    sol = motif(BRANCHE_SOL, (12, 8))
    apercu = Image.new("RGBA", (16 * 9, 20), H("5D7052"))
    apercu.alpha_composite(icone, (0, 2))
    apercu.alpha_composite(sol, (18, 10))
    if ecrire:
        for image, export, jeu in ((icone, "objets/icones/branche.png", "sprites/objets/icones/branche.png"),
                                   (sol, "decors/sol/branche.png", "sprites/decors/sol/branche.png")):
            image.save(os.path.join(EXPORT, export))
            shutil.copy(os.path.join(EXPORT, export), os.path.join(JEU, jeu))
    for variante in ("jour", "nuit"):
        for direction in ("bas", "cote", "haut"):
            dossier = os.path.join(EXPORT, "personnages", "heros", variante)
            repos = Image.open(os.path.join(JEU, "sprites", "heros", variante, f"heros_repos_{direction}.png")).convert("RGBA").crop((0, 0, 16, 18))
            image = penche(repos, direction)
            if ecrire:
                chemin = os.path.join(dossier, f"heros_penche_{direction}.png")
                image.save(chemin)
                shutil.copy(chemin, os.path.join(JEU, "sprites", "heros", variante, f"heros_penche_{direction}.png"))
    # Aperçu : pour chaque direction, repos → penché → accroupi.
    planche = Image.new("RGBA", (16 * 3 * 3 + 20, 22), H("5D7052"))
    for k, direction in enumerate(("bas", "cote", "haut")):
        repos = Image.open(os.path.join(JEU, "sprites", "heros", "jour", f"heros_repos_{direction}.png")).convert("RGBA").crop((0, 0, 16, 18))
        accroupi = Image.open(os.path.join(JEU, "sprites", "heros", "jour", f"heros_ramasse_{direction}.png")).convert("RGBA").crop((0, 0, 16, 18))
        for i, im in enumerate((repos, penche(repos, direction), accroupi)):
            planche.alpha_composite(im, (k * 52 + i * 16 + 2, 2))
    final = Image.new("RGBA", (max(apercu.width, planche.width), apercu.height + planche.height), H("5D7052"))
    final.alpha_composite(apercu.crop((0, 0, 34, 20)), (0, 0))
    final.alpha_composite(planche, (0, 20))
    final.resize((final.width * 6, final.height * 6), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_branche_penche.png"))


if __name__ == "__main__":
    main()
