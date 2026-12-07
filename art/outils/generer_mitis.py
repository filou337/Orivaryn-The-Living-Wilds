"""Dessine Mitis (la créature cachée) et son oiseau. Fiche : docs/fiches/mitis_apparence.md

Usage : python3 art/outils/generer_mitis.py            (écrit les planches + l'aperçu)
        python3 art/outils/generer_mitis.py --apercu   (n'écrit que l'aperçu, pour valider)
Sorties : art/export/creatures/mitis/mitis_<animation>_<cote|bas|haut>.png, oiseau_<animation>.png
          (copiées dans game/assets/sprites/mitis/), art/export/creatures/mitis/apercu_mitis.png

Comment c'est dessiné : chaque image est un « calque » de pixels colorés posés par de petites formes
(ellipse pour le corps, traits pour le cou, les pattes et la queue, points pour les pointes du dos).
Le contour encre est ajouté tout seul autour de ce qui est dessiné. Une pose = quelques nombres
(hauteur du corps, position de la tête, des pattes…) : pour retoucher une pose, on change ses nombres.
Les yeux sont dessinés sur une planche à part (mitis_yeux_*.png) : le jeu les affiche sans la teinte de la nuit.
"""
import math
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SORTIE = os.path.join(RACINE, "art", "export", "creatures", "mitis")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "mitis")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, ECORCE, TAUPE, KRAFT = H("2A2620"), H("3B2A22"), H("6A645A"), H("6E4A38")
NUIT, PROFOND, MOUSSE, TENDRE = H("233026"), H("34472F"), H("4A5E3C"), H("7E8F55")
SABLE = H("E3CD8B")
L, HT = 24, 16   # taille d'une case de Mitis


class Calque:
    """Une image en cours de dessin : un dictionnaire (x, y) → couleur, puis le contour, puis l'image."""

    def __init__(self, largeur=L, hauteur=HT):
        self.l, self.h = largeur, hauteur
        self.pixels = {}

    def point(self, x, y, couleur):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.l and 0 <= y < self.h:
            self.pixels[(x, y)] = couleur

    def ellipse(self, cx, cy, rx, ry, couleur, haut=None):
        """Ellipse pleine ; `haut` = couleur de la rangée du dessus (le dos éclairé)."""
        for y in range(self.h):
            for x in range(self.l):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    dessus = ((x - cx) / rx) ** 2 + ((y - 1 - cy) / ry) ** 2 > 1.0
                    self.pixels[(x, y)] = haut if (haut and dessus) else couleur

    def trait(self, x0, y0, x1, y1, couleur, epaisseur=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(n + 1):
            t = i / n
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for dx in range(epaisseur):
                self.point(x + dx, y, couleur)

    def image(self):
        img = Image.new("RGBA", (self.l, self.h))
        for (x, y), c in self.pixels.items():
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (x + dx, y + dy)
                if q not in self.pixels and 0 <= q[0] < self.l and 0 <= q[1] < self.h:
                    img.putpixel(q, ENCRE)
        for (x, y), c in self.pixels.items():
            img.putpixel((x, y), c)
        return img


# ---------------------------------------------------------------- Mitis de profil (tournée vers la droite)
def profil(corps_y=9.5, tete=(19.5, 5.5), pattes=((6, 0), (8, 0), (12, 0), (14, 0)), sol=14,
           pointes=1, queue=0.0, etire=0.0, yeux=True, crin=0):
    """Une pose de profil.
    corps_y : hauteur du centre du corps ; tete : centre de la crinière ; pattes : (x du haut, décalage du pied)
    pour patte arrière fond, arrière, avant fond, avant ; sol : rangée des pieds ; pointes : hauteur des pointes
    du dos (1 = couchées, 2-3 = dressées) ; queue : phase de l'ondulation ; etire : allonge le corps (bond) ;
    yeux : ouverts ou fermés ; crin : gonfle la crinière."""
    c = Calque()
    oy = Calque()   # les yeux, à part
    # Queue : trait fin qui part de l'arrière du corps et ondule vers la gauche.
    x0 = 4 - etire
    for i in range(7):
        x = x0 - i
        y = corps_y - 0.5 + i * 0.35 + math.sin(queue + i * 0.9) * 0.9 * (i / 6)
        c.point(x, y, ECORCE)
    # Pattes (fines), d'abord celles du fond (plus sombres), puis le corps par-dessus, puis celles de devant.
    def patte(x, decalage, couleur):
        c.trait(x, corps_y + 1, x + decalage, sol, couleur)
    patte(pattes[0][0] - etire, pattes[0][1], NUIT)
    patte(pattes[2][0] + etire, pattes[2][1], NUIT)
    # Corps : ellipse écorce, dos taupe.
    c.ellipse(10, corps_y, 5.5 + etire, 2.4, ECORCE, haut=TAUPE)
    patte(pattes[1][0] - etire, pattes[1][1], ECORCE)
    patte(pattes[3][0] + etire, pattes[3][1], ECORCE)
    # Cou : trait épais de l'avant du corps à la tête.
    c.trait(14 + etire, corps_y - 1, tete[0] - 2, tete[1] + 1.5, ECORCE, 2)
    # Mousse et feuilles sur le dos.
    dos = corps_y - 2.4
    for x, couleur in ((6, MOUSSE), (7, TENDRE), (9, MOUSSE), (12, MOUSSE), (13, TENDRE)):
        c.point(x - (etire if x < 10 else -etire) * 0.5, dos, couleur)
    # Pointes du dos (pelage hérissé) : sur la partie arrière et le milieu.
    for x in (5, 8, 11):
        for h in range(1, pointes + 1):
            c.point(x - (etire * 0.5 if x < 11 else -etire * 0.5), dos - h, NUIT if h < pointes or pointes == 1 else PROFOND)
    # Tête sous la crinière : boule vert nuit, mèches qui pendent dessous.
    tx, ty = tete
    c.ellipse(tx, ty, 2.6 + crin * 0.4, 2.2 + crin * 0.3, NUIT, haut=PROFOND)
    for dx in (-1, 0.5, 2):
        c.point(tx + dx, ty + 2.6 + crin * 0.3, NUIT)
    c.point(tx + 3 + crin * 0.4, ty + 1, ECORCE)   # le bout du museau qui dépasse
    if yeux:
        oy.point(tx + 1.4, ty + 0.4, SABLE)
    return c.image(), oy


def poses_profil():
    p = {}
    # Tapie : corps au sol, cou allongé devant, pattes repliées (cachées sous le corps).
    tapie = dict(corps_y=12, tete=(20.5, 11.5), pattes=((6, 0), (8, 0), (12, 0), (14, 0)), sol=13, pointes=1)
    p["tapie"] = [dict(tapie, queue=0.0), dict(tapie, queue=1.6, yeux=False)]
    # Rôde : marche lente, pattes en diagonale (arrière fond + avant proche ensemble).
    p["rode"] = [
        dict(pattes=((6, -1), (8, 1), (12, 1), (14, -1)), tete=(20, 3.5), queue=0.0),
        dict(corps_y=9, pattes=((6, 0), (8, 0), (12, 0), (14, 0)), tete=(20, 3), queue=0.8),
        dict(pattes=((6, 1), (8, -1), (12, -1), (14, 1)), tete=(20, 3.5), queue=1.6),
        dict(corps_y=9, pattes=((6, 0), (8, 0), (12, 0), (14, 0)), tete=(20, 3), queue=2.4),
    ]
    # Signal : ramassée, pointes dressées, crinière gonflée, tête basse et en avant.
    signal = dict(corps_y=10.5, tete=(20.5, 7), pattes=((6, -1), (8, -1), (12, 1), (14, 1)), pointes=3, crin=1)
    p["signal"] = [dict(signal, queue=0.5), dict(signal, pointes=2, queue=2.0, tete=(20.5, 6.5))]
    # Bond : étirée en l'air ; puis atterrissage, pattes ramenées.
    p["bond"] = [
        dict(corps_y=7.5, tete=(21, 4), pattes=((6, -3), (8, -2), (12, 3), (14, 3)), sol=12, etire=1.5, pointes=2, queue=3.0),
        dict(corps_y=9.5, tete=(20.5, 5), pattes=((6, 1), (8, 1), (12, -1), (14, -1)), etire=0.5, pointes=2, queue=1.0),
    ]
    # Touchée : recule, tête rejetée en arrière (plus haut, plus près du corps), yeux fermés.
    p["touchee"] = [dict(corps_y=9.5, tete=(18, 2.5), pattes=((6, 1), (8, 1), (12, -1), (14, -1)), pointes=3, yeux=False, queue=2.5)]
    return p


# ---------------------------------------------------------------- Mitis de face (bas) et de dos (haut)
CX = 11.5   # le milieu de la case (Mitis est symétrique de face et de dos)


def face_dos(dos=False, corps_y=9.5, tete_y=3.5, levees=(0, 0, 0, 0), sol=14, pointes=1, queue=0.0,
             etire=0.0, yeux=True, crin=0, couchee=False):
    """Une pose de face (dos=False : elle vient vers nous) ou de dos.
    levees : de combien chaque patte est levée (avant gauche, avant droite, arrière gauche, arrière droite) ;
    etire : allonge le corps (bond) ; couchee : corps aplati et élargi (tapie) ;
    les autres nombres comme pour le profil."""
    c = Calque()
    oy = Calque()
    if dos:
        # Queue : elle part du bas du corps, descend vers nous et s'enroule sur le côté en ondulant.
        for i in range(8):
            c.point(CX + i * 0.7 + math.sin(queue + i * 0.9) * 1.2 * (i / 7), corps_y + 2 + etire + i * 0.6, ECORCE)
    # Pattes : de face, les avant (proches) devant le corps ; de dos, les arrière sont les proches.
    # Les pattes s'écartent un peu vers l'extérieur (elle est basse et large sur ses pattes).
    def patte(x, levee, couleur, longueur=0):
        ecart = 1 if x > CX else -1
        c.trait(x, corps_y + 1, x + ecart, sol - levee - longueur, couleur)
    if not couchee:
        patte(CX - 2, levees[2], NUIT, 1)
        patte(CX + 2, levees[3], NUIT, 1)
    if couchee:
        c.ellipse(CX, corps_y, 6.5, 1.8, ECORCE, haut=TAUPE)
    else:
        c.ellipse(CX, corps_y, 4.5, 2.7 + etire, ECORCE, haut=TAUPE)
        patte(CX - 3.5, levees[0], ECORCE)
        patte(CX + 3.5, levees[1], ECORCE)
    if dos:
        # De dos : la crête de pointes court le long de l'échine, la mousse de chaque côté.
        for y in range(int(corps_y - 2), int(corps_y + 2 + etire)):
            c.point(CX - 0.5, y, NUIT)
            c.point(CX + 0.5, y, NUIT)
            if pointes > 1 and y % 2 == 0:
                c.point(CX - 1.5, y - 1, NUIT)
                c.point(CX + 1.5, y - 1, NUIT)
            if pointes > 2:
                c.point(CX - 0.5, corps_y - 3, PROFOND)
        for dx, dy, couleur in ((-2.5, -1, MOUSSE), (2.5, 0, TENDRE), (-2.5, 1, TENDRE), (2.5, 1.5, MOUSSE)):
            c.point(CX + dx, corps_y + dy, couleur)
        # Le cou monte vers la tête (vue de derrière : la crinière, sans les yeux).
        c.trait(CX - 0.5, corps_y - 2, CX - 0.5, tete_y + 1, ECORCE, 2)
        c.ellipse(CX, tete_y, 2.6 + crin * 0.4, 2.2 + crin * 0.3, NUIT, haut=PROFOND)
        return c.image(), oy
    # De face : pointes sur les épaules, cou qui descend de la tête au corps, la tête par-dessus.
    largeur_epaules = 5 if couchee else 3.5
    for dx in (-largeur_epaules, -largeur_epaules + 1.5, largeur_epaules - 1.5, largeur_epaules):
        for h in range(1, pointes + 1):
            c.point(CX + dx, corps_y - (1.8 if couchee else 2.7) - h + (0.5 if abs(dx) < 3 else 0), NUIT)
    c.point(CX - 2, corps_y - 2, MOUSSE)
    c.point(CX + 2, corps_y - 1.6, TENDRE)
    c.trait(CX - 0.5, tete_y + 1, CX - 0.5, corps_y - 1, ECORCE, 2)
    c.ellipse(CX, tete_y, 3 + crin * 0.4, 2.4 + crin * 0.3, NUIT, haut=PROFOND)
    for dx in (-2, 0, 2):
        c.point(CX + dx - 0.5 + 0.5, tete_y + 2.7 + crin * 0.3, NUIT)
    if yeux:
        oy.point(CX - 1.5, tete_y + 0.5, SABLE)
        oy.point(CX + 1.5, tete_y + 0.5, SABLE)
    return c.image(), oy


def poses_face_dos():
    p = {}
    p["tapie"] = [dict(corps_y=11.5, tete_y=11.5, sol=13, queue=0.0, couchee=True),
                  dict(corps_y=11.5, tete_y=11.5, sol=13, queue=1.6, yeux=False, couchee=True)]
    p["rode"] = [
        dict(levees=(1, 0, 0, 1), queue=0.0),
        dict(corps_y=9, tete_y=3, queue=0.8),
        dict(levees=(0, 1, 1, 0), queue=1.6),
        dict(corps_y=9, tete_y=3, queue=2.4),
    ]
    p["signal"] = [dict(corps_y=10, tete_y=7, pointes=3, crin=1, queue=0.5),
                   dict(corps_y=10, tete_y=6.5, pointes=2, crin=1, queue=2.0)]
    p["bond"] = [dict(corps_y=7, tete_y=3, levees=(2, 2, 1, 1), sol=13, etire=1, pointes=2, queue=3.0),
                 dict(corps_y=9, tete_y=5, levees=(0, 0, 1, 1), pointes=2, queue=1.0)]
    p["touchee"] = [dict(corps_y=9, tete_y=2.5, levees=(1, 1, 0, 0), pointes=3, yeux=False, queue=2.5)]
    return p


ANIMATIONS = ("tapie", "rode", "signal", "bond", "touchee")


def toutes_les_images():
    """{(animation, direction): [(corps, yeux), …]} pour les 3 directions."""
    resultat = {}
    pp, pf = poses_profil(), poses_face_dos()
    for nom in ANIMATIONS:
        resultat[(nom, "cote")] = [profil(**pose) for pose in pp[nom]]
        resultat[(nom, "bas")] = [face_dos(False, **pose) for pose in pf[nom]]
        resultat[(nom, "haut")] = [face_dos(True, **pose) for pose in pf[nom]]
    return resultat


def planche(images, largeur, hauteur):
    img = Image.new("RGBA", (largeur * len(images), hauteur))
    for i, im in enumerate(images):
        img.alpha_composite(im, (i * largeur, 0))
    return img


def yeux_image(calque):
    img = Image.new("RGBA", (calque.l, calque.h))
    for (x, y), coul in calque.pixels.items():
        img.putpixel((x, y), coul)
    return img


# ---------------------------------------------------------------- L'oiseau (8 × 8)
def oiseau(pose):
    c = Calque(8, 8)
    oy = Calque(8, 8)
    if pose in ("perche", "tourne"):
        c.ellipse(3.5, 5, 2.2, 1.6, NUIT, haut=PROFOND)       # corps
        c.ellipse(5, 3, 1.2, 1.2, NUIT)                       # tête
        c.point(1, 6, NUIT)                                   # queue
        bec = (7, 3) if pose == "perche" else (6, 2)
        c.point(*bec, TAUPE)
        oy.point(5 if pose == "perche" else 4, 3 if pose == "perche" else 2, SABLE)
    elif pose in ("vol_haut", "vol_bas"):
        c.ellipse(4, 4.5, 2, 1.2, NUIT)
        c.point(6.5, 4, NUIT)
        c.point(7, 4, TAUPE)
        if pose == "vol_haut":
            c.trait(2, 3.5, 1, 1, PROFOND); c.trait(4, 3.5, 4, 1, PROFOND)
        else:
            c.trait(2, 5.5, 0, 7, PROFOND); c.trait(4, 5.5, 4, 7, PROFOND)
        oy.point(6, 4, SABLE)
    else:   # piqué : ailes repliées, tête en avant vers le bas
        c.trait(1, 1, 5, 5, NUIT, 2)
        c.point(6, 6, NUIT)
        c.point(7, 7, TAUPE)
        oy.point(6, 5, SABLE)
    return c.image(), oy


def fusion(corps, yeux):
    img = corps.copy()
    for (x, y), coul in yeux.pixels.items():
        img.putpixel((x, y), coul)
    return img


def main():
    os.makedirs(SORTIE, exist_ok=True)
    toutes = toutes_les_images()
    oiseaux = {p: oiseau(p) for p in ("perche", "tourne", "vol_haut", "vol_bas", "pique")}
    if "--apercu" not in sys.argv:
        os.makedirs(JEU, exist_ok=True)
        fichiers = {}
        for (nom, direction), images in toutes.items():
            fichiers[f"mitis_{nom}_{direction}.png"] = planche([c for c, _ in images], L, HT)
            fichiers[f"mitis_yeux_{nom}_{direction}.png"] = planche([yeux_image(y) for _, y in images], L, HT)
        groupes = {"perche": ("perche", "tourne"), "vol": ("vol_haut", "vol_bas"), "pique": ("pique",)}
        for nom, poses in groupes.items():
            fichiers[f"oiseau_{nom}.png"] = planche([oiseaux[p][0] for p in poses], 8, 8)
            fichiers[f"oiseau_yeux_{nom}.png"] = planche([yeux_image(oiseaux[p][1]) for p in poses], 8, 8)
        for nom, image in fichiers.items():
            image.save(os.path.join(SORTIE, nom))
            shutil.copy(os.path.join(SORTIE, nom), os.path.join(JEU, nom))
    # Aperçu : 3 colonnes de directions (côté, face, dos), une ligne par animation, puis l'oiseau et la nuit.
    largeur_bloc = (L + 1) * 4 + 6
    apercu = Image.new("RGBA", (largeur_bloc * 3, (HT + 2) * 7), H("5D7052"))
    for b, direction in enumerate(("cote", "bas", "haut")):
        for y, nom in enumerate(ANIMATIONS):
            for x, (c, yx) in enumerate(toutes[(nom, direction)]):
                apercu.alpha_composite(fusion(c, yx), (b * largeur_bloc + x * (L + 1), y * (HT + 2)))
    for x, p in enumerate(oiseaux):
        apercu.alpha_composite(fusion(*oiseaux[p]), (x * 12 + 2, 5 * (HT + 2) + 4))
    for b, direction in enumerate(("cote", "bas", "haut")):
        scene = fusion(*toutes[("rode", direction)][0])
        perche = fusion(*oiseaux["perche"])
        scene.alpha_composite(perche, (6, 0) if direction == "cote" else (8, 1))
        apercu.alpha_composite(scene, (b * largeur_bloc + 70, 5 * (HT + 2)))
    nuit = Image.new("RGBA", (largeur_bloc * 3, HT + 2), H("233026"))
    for b, direction in enumerate(("cote", "bas", "haut")):
        nuit.alpha_composite(fusion(*toutes[("tapie", direction)][0]), (b * largeur_bloc, 1))
    apercu.alpha_composite(nuit, (0, 6 * (HT + 2)))
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(SORTIE, "apercu_mitis.png"))


if __name__ == "__main__":
    main()
