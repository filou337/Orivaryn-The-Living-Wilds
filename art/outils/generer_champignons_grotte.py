"""Génère les champignons de la Gueule (fiche docs/fiches/gueule.md) : le pied-pâle (comestible, blanc-sable, trapu)
et le luisant (toxique, fin, vert pâle, qui brille dans le noir).

Usage : python3 art/outils/generer_champignons_grotte.py
Sorties :
  art/export/objets/icones/<pied_pale|luisant|luisant_grille>.png   icônes du sac (16 × 16)
  art/export/decors/grotte/<touffe_pied_pale|touffe_luisant>.png     touffes au sol (16 × 14)
  art/export/decors/grotte/apercu_champignons.png                    aperçu agrandi ×6, sur le sol de la grotte
Puis copie tout dans game/assets/sprites/.
Même style que les icônes de récolte (aplats, contour encre). Attention : relancer ÉCRASE les PNG.
"""
import os
import shutil
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generer_recolte import COULEURS, H, motif  # noqa: E402

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")

COULEURS = dict(COULEURS)
COULEURS["u"] = H("8FB0A4")   # écume (le reflet du luisant)

ICONES = {
    # trapu, chapeau large et bombé blanc-sable, pied court et épais
    "pied_pale": [
        "...eeeeeee...",
        ".eepppppsse..",
        "eppppppsssse.",
        "epppppsssssse",
        "esssssssssgge",
        ".eeggllllgee.",
        "...ellllle...",
        "...ellllge...",
        "..elllllgge..",
        "..eeeeeeeee..",
    ],
    # fin : chapeau étroit et pointu vert pâle, pied long et grêle
    "luisant": [
        "......ee.....",
        ".....eume....",
        "....eummme...",
        "...emmmmvve..",
        "...eeevveee..",
        ".....eme.....",
        ".....eme.....",
        ".....emve....",
        ".....emve....",
        ".....emve....",
        "....emmvve...",
        "....eeeeee...",
    ],
    # grillé : deux luisants roussis, toujours verts par endroits
    "luisant_grille": [
        "..ee......ee..",
        ".ecve....ecve.",
        "ecckve..ecckve",
        "eeekee..eeekee",
        "..eke....eke..",
        "..eke....eke..",
        "..evke...evke.",
        ".ekkkre.ekkkre",
        ".eeeeee.eeeeee",
    ],
}

TOUFFES = {
    "touffe_pied_pale": [
        "................",
        "................",
        "....eeeee.......",
        "..eepppsse......",
        ".eppppsssse.....",
        ".esssssssgge....",
        "..eeglllgee.eeee",
        "....elllle.epsse",
        "....ellge.eppsse",
        "...elllgge.eggee",
        "...eeeeeee..ele.",
        "...........elge.",
        "...........eeee.",
        "................",
    ],
    "touffe_luisant": [
        ".....ee.........",
        "....eume........",
        "...emmmve...ee..",
        "...eevvee..eume.",
        "....eme...emmve.",
        "....eme...eevee.",
        "....emve...eme..",
        "....emve...eme..",
        "...emmvve..emve.",
        "...eeeeee.emmvve",
        "..........eeeeee",
        "................",
        "................",
        "................",
    ],
}


def dessiner(lignes, taille):
    image = Image.new("RGBA", taille)
    largeur = max(len(l) for l in lignes)
    x0, y0 = (taille[0] - largeur) // 2, taille[1] - len(lignes)
    for y, ligne in enumerate(lignes):
        for x, c in enumerate(ligne):
            if c != ".":
                image.putpixel((x0 + x, y0 + y), COULEURS[c])
    return image


def main():
    dossier_icones = os.path.join(EXPORT, "objets", "icones")
    dossier_grotte = os.path.join(EXPORT, "decors", "grotte")
    os.makedirs(dossier_icones, exist_ok=True)
    os.makedirs(dossier_grotte, exist_ok=True)
    images = {}
    for nom, lignes in ICONES.items():
        images[nom] = dessiner(lignes, (16, 16)) if nom != "pied_pale" else motif(lignes, (16, 16))
        images[nom].save(os.path.join(dossier_icones, nom + ".png"))
        shutil.copy(os.path.join(dossier_icones, nom + ".png"), os.path.join(JEU, "objets", "icones", nom + ".png"))
    for nom, lignes in TOUFFES.items():
        images[nom] = dessiner(lignes, (16, 14))
        images[nom].save(os.path.join(dossier_grotte, nom + ".png"))
        shutil.copy(os.path.join(dossier_grotte, nom + ".png"), os.path.join(JEU, "decors", "grotte", nom + ".png"))
    # Aperçu : icônes en haut, touffes en bas, sur le sol taupe de la grotte.
    apercu = Image.new("RGBA", (72, 40), H("6A645A"))
    for i, nom in enumerate(ICONES):
        apercu.alpha_composite(images[nom], (4 + i * 22, 2))
    for i, nom in enumerate(TOUFFES):
        apercu.alpha_composite(images[nom], (10 + i * 30, 23))
    apercu.resize((72 * 6, 40 * 6), Image.NEAREST).save(os.path.join(dossier_grotte, "apercu_champignons.png"))


if __name__ == "__main__":
    main()
