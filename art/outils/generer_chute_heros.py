"""Génère la chute du héros (coup de l'ours, fiche docs/fiches/impact.md) : 4 images par direction (bas, haut,
cote), jour et nuit, cases de 16 × 18.

Usage : python3 art/outils/generer_chute_heros.py            (écrit les planches)
        python3 art/outils/generer_chute_heros.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties :
  art/export/personnages/heros/<jour|nuit>/heros_tombe_<bas|haut|cote>.png   (copiées dans game/assets/sprites/heros/)
  art/export/personnages/heros/apercu_chute.png

Images : 1 = il se baisse (pose « ramasser » de la direction) ; 2 et 3 = allongé sur le côté (la pose de repos de
profil, tournée d'un quart de tour : une rotation de 90° ne déforme pas les pixels), posé au sol ; 4 = il se relève
(pose « ramasser »). La même pose allongée sert pour les trois directions.
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(RACINE, "art", "export", "personnages", "heros")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "heros")
L, HT = 16, 18


def allonge(moment):
    repos = Image.open(os.path.join(JEU, moment, "heros_repos_cote.png")).convert("RGBA")
    couche = repos.rotate(90, expand=True)          # la tête à gauche, les pieds à droite
    boite = couche.getbbox()
    couche = couche.crop(boite)
    case = Image.new("RGBA", (L, HT))
    x = (L - couche.width) // 2
    case.alpha_composite(couche, (max(0, x), HT - couche.height))   # posé sur le bas de la case
    return case


def main():
    ecrire = "--apercu" not in sys.argv
    apercu = Image.new("RGBA", (L * 4 * 3 + 20, HT * 2 + 6), (93, 112, 82, 255))
    for r, moment in enumerate(("jour", "nuit")):
        couche = allonge(moment)
        for d, direction in enumerate(("bas", "haut", "cote")):
            baisse = Image.open(os.path.join(JEU, moment, f"heros_ramasse_{direction}.png")).convert("RGBA")
            planche = Image.new("RGBA", (L * 4, HT))
            for i, image in enumerate((baisse, couche, couche, baisse)):
                planche.alpha_composite(image, (i * L, 0))
            if ecrire:
                chemin = os.path.join(SOURCE, moment, f"heros_tombe_{direction}.png")
                os.makedirs(os.path.dirname(chemin), exist_ok=True)
                planche.save(chemin)
                shutil.copy(chemin, os.path.join(JEU, moment, f"heros_tombe_{direction}.png"))
            apercu.alpha_composite(planche, (2 + d * (L * 4 + 6), 2 + r * (HT + 2)))
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(SOURCE, "apercu_chute.png"))


if __name__ == "__main__":
    main()
