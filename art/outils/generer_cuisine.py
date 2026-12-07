"""Génère les images de la cuisine et des soins (fiche docs/fiches/cuisine_soins.md) : les plats cuits, le bandage,
la gourde (vide, d'eau, d'eau bouillie), la broche au-dessus du feu.

Usage : python3 art/outils/generer_cuisine.py            (écrit les images)
        python3 art/outils/generer_cuisine.py --apercu   (n'écrit que l'aperçu)
Sorties (copiées dans game/assets/sprites/) :
  objets/icones/<viande_grillee|champignons_grilles|baies_cuites|ver_grille|bandage|gourde_eau|gourde_bouillie>.png
  decors/feu/broche.png         la broche posée en travers du feu (24 × 12), avec un morceau dessus
  art/export/objets/apercu_cuisine.png
Même style que les icônes de récolte (aplats, contour encre). La gourde vide garde son icône (generer_etabli.py).
"""
import os
import shutil
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generer_recolte import COULEURS, H, motif  # noqa: E402

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPORT = os.path.join(RACINE, "art", "export")
JEU = os.path.join(RACINE, "game", "assets", "sprites")
COULEURS.update({
    "o": H("3F6663"),  # eau claire
    "u": H("8FB0A4"),  # écume
    "n": H("4A5E3C"),  # vert sombre (feuille)
})

ICONES = {
    # La viande grillée : la même forme que la crue, dorée, avec deux traits du gril.
    "viande_grillee": [
        ".....eeee.....",
        "...eecccce....",
        "..ecspccccee..",
        ".eccceccecce..",
        ".ecceccecccee.",
        "ecceccecceccke",
        "ececcecceccrke",
        ".ekkrkkrkkrre.",
        "..eerrrreee.ee",
        "....eeee..eplpe",
        "...........epe.",
    ],
    # Deux champignons grillés, piqués sur une brochette.
    "champignons_grilles": [
        ".eeee....eeee.",
        "eccpce..eccpce",
        "eccccke.ecccck",
        "ekkkkre.ekkkkr",
        ".eeeee...eeeee",
        "kkkepekkkkepek",
        "...epe....epe.",
        "...eee....eee.",
    ],
    # Les baies cuites : une compote dans un petit bol de bois.
    "baies_cuites": [
        "....a..c......",
        "..eeaeeaaee...",
        ".eaacaacaaae..",
        "ecaapaaaacaae.",
        "ekbbbbbbbbbke.",
        ".ekbbbbbbbke..",
        "..ekkkkkkke...",
        "...eeeeeee....",
    ],
    "ver_grille": [
        "..........ee",
        ".........ece",
        "..eee...ece.",
        ".eccce..ece.",
        "ece.eceece..",
        "ee...eccce..",
        ".....eeee...",
    ],
    # Le bandage : un rouleau de bande claire, le bout qui pend, une croix sable.
    "bandage": [
        "...eeeeee.....",
        "..epppppple...",
        ".eppsppppple..",
        ".epsssppplle..",
        ".eppspppplle..",
        ".epppppplll...",
        "..eppppplle...",
        "...eeeeepppe..",
        "........eplpe.",
        ".........eeee.",
    ],
}


def gourde(eau, bouillie):
    """La gourde de l'établi, avec une goutte d'eau (et un filet de vapeur si l'eau est bouillie)."""
    lignes = [
        ".....ee.....",
        "....ekke....",
        "...ssees....",
        "..sepppe.s..",
        ".eplppplpe.s",
        "epppepppppes",
        "eplpppplppe.",
        "epppplppppe.",
        ".epppppple..",
        "..eeeeeee...",
    ]
    image = motif(lignes, (16, 16))
    if eau:
        d = ImageDraw.Draw(image)
        d.rectangle([3, 9, 8, 13], fill=COULEURS["o"])        # l'eau qu'on voit à travers la toile
        d.line([(3, 9), (8, 9)], fill=COULEURS["u"])
    if bouillie:
        d = ImageDraw.Draw(image)
        for x, y in [(13, 2), (14, 1), (13, 0), (12, 4), (13, 3)]:
            d.point((x, y), fill=COULEURS["p"])
    return image


def broche():
    """La broche : deux fourches de bois de part et d'autre du feu, la tige en travers ; un morceau au milieu
    (le jeu le dessine par-dessus, selon ce qui cuit : on garde ici la tige seule)."""
    image = Image.new("RGBA", (24, 12))
    d = ImageDraw.Draw(image)
    for x in (2, 21):
        d.line([(x, 4), (x, 11)], fill=COULEURS["b"])
        d.point((x - 1, 3), fill=COULEURS["b"])
        d.point((x + 1, 3), fill=COULEURS["b"])
    d.line([(0, 4), (23, 4)], fill=COULEURS["k"])
    d.point((0, 4), fill=COULEURS["e"])
    d.point((23, 4), fill=COULEURS["e"])
    return image


def main():
    images = {os.path.join("objets", "icones", f"{nom}.png"): motif(lignes, (16, 16)) for nom, lignes in ICONES.items()}
    images[os.path.join("objets", "icones", "gourde_eau.png")] = gourde(True, False)
    images[os.path.join("objets", "icones", "gourde_bouillie.png")] = gourde(True, True)
    images[os.path.join("decors", "feu", "broche.png")] = broche()
    if "--apercu" not in sys.argv:
        for chemin, image in images.items():
            export, jeu = os.path.join(EXPORT, chemin), os.path.join(JEU, chemin)
            for c in (export, jeu):
                os.makedirs(os.path.dirname(c), exist_ok=True)
            image.save(export)
            shutil.copy(export, jeu)
    # Aperçu : la crue et la grillée côte à côte, les autres plats, le bandage, les trois gourdes ; en dessous, le
    # feu de camp allumé avec la broche et un morceau de viande, et la rangée de choix au-dessus.
    fond = H("5D7052")
    apercu = Image.new("RGBA", (12 * 18 + 4, 72), fond)
    icones = os.path.join(JEU, "objets", "icones")
    suite = [Image.open(os.path.join(icones, "viande_crue.png")).convert("RGBA")]
    suite += [images[os.path.join("objets", "icones", f"{n}.png")] for n in
              ["viande_grillee", "champignons_grilles", "baies_cuites", "ver_grille", "bandage"]]
    suite += [Image.open(os.path.join(icones, "gourde.png")).convert("RGBA"),
              images[os.path.join("objets", "icones", "gourde_eau.png")],
              images[os.path.join("objets", "icones", "gourde_bouillie.png")]]
    for i, icone in enumerate(suite):
        apercu.alpha_composite(icone, (4 + i * 18, 4))
    feu = os.path.join(JEU, "decors", "feu")
    foyer = Image.open(os.path.join(feu, "foyer_allume.png")).convert("RGBA")
    flammes = Image.open(os.path.join(feu, "flammes_vif.png")).convert("RGBA").crop((0, 0, 12, 16))
    x0, y0 = 40, 54
    apercu.alpha_composite(foyer, (x0, y0))
    apercu.alpha_composite(flammes, (x0 + 4, y0 - 8))
    apercu.alpha_composite(images[os.path.join("decors", "feu", "broche.png")], (x0 - 2, y0 - 6))
    morceau = images[os.path.join("objets", "icones", "viande_grillee.png")].resize((8, 8), Image.NEAREST)
    apercu.alpha_composite(morceau, (x0 + 6, y0 - 7))
    # La rangée de choix au-dessus du feu : un cadre papier par chose possible, la choisie en abricot.
    d = ImageDraw.Draw(apercu)
    choix = ["torche_eteinte", "viande_crue", "champignon", "gourde"]
    gauche = x0 + 10 - len(choix) * 9
    for i, nom in enumerate(choix):
        x = gauche + i * 18
        d.rectangle([x, 26, x + 16, 42], fill=H("F9F6EF"), outline=H("F0BE86") if i == 1 else H("2A2620"))
        apercu.alpha_composite(Image.open(os.path.join(icones, f"{nom}.png")).convert("RGBA"), (x + 1, 27))
    # Le soin du bandage : une petite croix sable sous une barre de vie.
    d.rectangle([120, 44, 160, 46], fill=H("2A2620"))
    d.rectangle([120, 44, 140, 46], fill=H("F0BE86"))
    d.line([(124, 49), (124, 53)], fill=H("E3CD8B"))
    d.line([(122, 51), (126, 51)], fill=H("E3CD8B"))
    os.makedirs(os.path.join(EXPORT, "objets"), exist_ok=True)
    apercu.resize((apercu.width * 4, apercu.height * 4), Image.NEAREST).save(os.path.join(EXPORT, "objets", "apercu_cuisine.png"))


if __name__ == "__main__":
    main()
