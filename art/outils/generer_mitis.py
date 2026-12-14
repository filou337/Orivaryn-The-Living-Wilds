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
SABLE, OS = H("E3CD8B"), H("B3AC9E")
L, HT = 32, 24   # taille d'une case de Mitis (deux fois la masse du héros)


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
def profil(corps_y=14.0, tete=(26.0, 6.0), pattes=((8, 0), (10, 0), (17, 0), (19, 0)), sol=22,
           pointes=0, queue=0.0, etire=0.0, yeux=True, crin=0):
    """Une pose de profil (case 32 × 24).
    corps_y : hauteur du centre des hanches (les épaules sont plus hautes : dos voûté) ; tete : centre de la
    crinière ; pattes : (x du haut, décalage du pied) pour patte arrière fond, arrière, avant fond, avant ;
    sol : rangée des pieds ; pointes : longueur en plus des pointes du dos (0 = au repos, 2-3 = dressées) ;
    queue : phase de l'ondulation ; etire : allonge le corps (bond) ; yeux : ouverts ou fermés ; crin : gonfle la crinière."""
    c = Calque()
    oy = Calque()
    epaules_y = corps_y - 2.0
    # Queue : trait fin qui part des hanches et ondule vers la gauche.
    x0 = 4.5 - etire
    for i in range(9):
        y = corps_y - 1 + i * 0.4 + math.sin(queue + i * 0.8) * 1.2 * (i / 8)
        c.point(x0 - i * 0.55, y, ECORCE)
    # Pattes : celles du fond d'abord (plus sombres), puis le corps, puis celles de devant.
    # Les pattes avant (sous les épaules) sont plus épaisses et ont des griffes couleur os.
    def patte(x, decalage, couleur, haut, avant):
        c.trait(x, haut, x + decalage, sol, couleur, 2 if avant else 1)
        if avant:
            c.point(x + decalage + 2, sol, OS)
            c.point(x + decalage + 2.6, sol - 0.4, OS)
    patte(pattes[0][0] - etire, pattes[0][1], NUIT, corps_y + 1, False)
    patte(pattes[2][0] + etire, pattes[2][1], NUIT, epaules_y + 2, True)
    # Corps : hanches maigres derrière, épaules massives et plus hautes devant (dos voûté).
    c.ellipse(9.5 - etire * 0.5, corps_y, 5 + etire * 0.5, 2.8, ECORCE, haut=TAUPE)
    c.ellipse(16.5 + etire * 0.5, epaules_y, 5.5 + etire * 0.3, 4.2, ECORCE, haut=TAUPE)
    patte(pattes[1][0] - etire, pattes[1][1], ECORCE, corps_y + 1, False)
    patte(pattes[3][0] + etire, pattes[3][1], ECORCE, epaules_y + 2, True)
    # Cou : épais, part du haut des épaules vers la tête.
    c.trait(20 + etire * 0.5, epaules_y - 2, tete[0] - 2.5, tete[1] + 1.5, ECORCE, 3)
    # Mousse et petites feuilles sur le dos.
    for x, dy, couleur in ((8, 2.6, MOUSSE), (10, 2.8, TENDRE), (13, 4.6, MOUSSE), (15, 4.9, TENDRE), (18, 4.6, MOUSSE)):
        base_y = (corps_y if x < 12 else epaules_y) - dy + 0.4
        c.point(x + (etire * 0.5 if x > 12 else -etire * 0.5), base_y, couleur)
    # Pointes du dos : une crête qui suit la courbe du dos, plus haute sur les épaules.
    for x, base in ((9, 2.8), (11, 3.4), (13, 4.8), (15, 5.2), (17, 5.2), (19, 4.6)):
        haut_dos = (corps_y if x < 12 else epaules_y) - base
        longueur = (2 if x >= 13 else 1) + pointes
        for h in range(1, longueur + 1):
            c.point(x + (etire * 0.5 if x > 12 else -etire * 0.5), haut_dos - h + 0.5, NUIT if h < longueur else PROFOND)
    # Tête sous la crinière : boule vert nuit, mèches qui pendent dessous, museau qui dépasse.
    tx, ty = tete
    c.ellipse(tx, ty, 3.4 + crin * 0.5, 2.9 + crin * 0.4, NUIT, haut=PROFOND)
    for dx in (-2, -0.5, 1, 2.5):
        c.point(tx + dx, ty + 3.3 + crin * 0.4 + (0.6 if dx in (-0.5, 2.5) else 0), NUIT)
    c.point(tx + 3.8 + crin * 0.5, ty + 1.2, ECORCE)
    c.point(tx + 3.8 + crin * 0.5, ty + 2, ECORCE)
    if yeux:
        oy.point(tx + 2, ty + 0.4, SABLE)
    return c.image(), oy


def poses_profil():
    p = {}
    # Tapie : corps au sol, cou allongé devant, pattes repliées sous le corps.
    tapie = dict(corps_y=19, tete=(26.5, 18.5), pattes=((8, 0), (10, 0), (17, 0), (19, 0)), sol=21)
    p["tapie"] = [dict(tapie, queue=0.0), dict(tapie, queue=1.6, yeux=False)]
    # Rôde : marche lente, pattes en diagonale (arrière fond + avant proche ensemble), tête qui balance.
    p["rode"] = [
        dict(pattes=((8, -1), (10, 1), (17, 1), (19, -1)), tete=(26, 6), queue=0.0),
        dict(corps_y=13.5, pattes=((8, 0), (10, 0), (17, 0), (19, 0)), tete=(26, 5.5), queue=0.8),
        dict(pattes=((8, 1), (10, -1), (17, -1), (19, 1)), tete=(26, 6), queue=1.6),
        dict(corps_y=13.5, pattes=((8, 0), (10, 0), (17, 0), (19, 0)), tete=(26, 5.5), queue=2.4),
    ]
    # Signal : ramassée, pointes dressées, crinière gonflée, tête basse et en avant.
    signal = dict(corps_y=15.5, tete=(27, 11), pattes=((8, -1), (10, -1), (17, 1), (19, 1)), pointes=3, crin=1)
    p["signal"] = [dict(signal, queue=0.5), dict(signal, pointes=2, queue=2.0, tete=(27, 10.5))]
    # Bond : étirée en l'air ; puis atterrissage, pattes ramenées.
    p["bond"] = [
        dict(corps_y=11, tete=(28, 7), pattes=((8, -4), (10, -3), (17, 4), (19, 4)), sol=19, etire=1.5, pointes=2, queue=3.0),
        dict(corps_y=14.5, tete=(27, 9), pattes=((8, 1), (10, 1), (17, -1), (19, -1)), etire=0.5, pointes=2, queue=1.0),
    ]
    # Touchée : recule, tête rejetée en arrière, yeux fermés.
    p["touchee"] = [dict(corps_y=14, tete=(24, 3.5), pattes=((8, 1), (10, 1), (17, -1), (19, -1)), pointes=3, yeux=False, queue=2.5)]
    return p


# ---------------------------------------------------------------- Mitis de face (bas) et de dos (haut)
CX = 15.5   # le milieu de la case (Mitis est symétrique de face et de dos)


def face_dos(dos=False, corps_y=14.0, tete_y=6.0, levees=(0, 0, 0, 0), sol=22, pointes=0, queue=0.0,
             etire=0.0, yeux=True, crin=0, couchee=False):
    """Une pose de face (dos=False : elle vient vers nous) ou de dos (case 32 × 24).
    levees : de combien chaque patte est levée (avant gauche, avant droite, arrière gauche, arrière droite) ;
    etire : allonge le corps (bond) ; couchee : corps aplati et élargi (tapie) ; le reste comme le profil."""
    c = Calque()
    oy = Calque()
    if dos:
        # Queue : elle part des hanches, descend vers nous et s'enroule sur le côté en ondulant.
        for i in range(10):
            c.point(CX + i * 0.7 + math.sin(queue + i * 0.8) * 1.4 * (i / 9), corps_y + 3 + etire + i * 0.6, ECORCE)

    def patte(x, levee, couleur, avant, longueur=0):
        ecart = 1 if x > CX else -1
        c.trait(x, corps_y, x + ecart, sol - levee - longueur, couleur, 2 if avant else 1)
        if avant and not dos:   # griffes, vues de face
            for dx in (-0.5, 1.5):
                c.point(x + ecart + dx, sol - levee + 0.4, OS)
    if not couchee:
        patte(CX - 3, levees[2], NUIT, False, 1)
        patte(CX + 3, levees[3], NUIT, False, 1)
    if couchee:
        c.ellipse(CX, corps_y, 9, 2.6, ECORCE, haut=TAUPE)
    else:
        # Les épaules massives (plus larges) ; de dos, les hanches maigres passent devant.
        c.ellipse(CX, corps_y - 1.5, 6.5, 3.8 + etire, ECORCE, haut=TAUPE)
        if dos:
            c.ellipse(CX, corps_y + 1.5, 4.5, 2.6 + etire, ECORCE, haut=TAUPE)
        patte(CX - 5.5, levees[0], ECORCE, True)
        patte(CX + 4.5, levees[1], ECORCE, True)
    haut_corps = corps_y - (2.6 if couchee else 5.3)
    if dos:
        # La crête de pointes le long de l'échine, la mousse de chaque côté, la tête (crinière) au fond.
        for y in range(int(haut_corps), int(corps_y + 3 + etire)):
            c.point(CX - 0.5, y, NUIT)
            c.point(CX + 0.5, y, NUIT)
            if y % 2 == 0:
                for h in range(1, 2 + pointes):
                    c.point(CX - 0.5 - h, y - h * 0.5, NUIT)
                    c.point(CX + 0.5 + h, y - h * 0.5, NUIT)
        for dx, dy, couleur in ((-4, -2, MOUSSE), (4, -1, TENDRE), (-3.5, 1, TENDRE), (3.5, 2, MOUSSE)):
            c.point(CX + dx, corps_y + dy, couleur)
        c.trait(CX - 1, haut_corps, CX - 1, tete_y + 1, ECORCE, 3)
        c.ellipse(CX, tete_y, 3.3 + crin * 0.5, 2.8 + crin * 0.4, NUIT, haut=PROFOND)
        return c.image(), oy
    # De face : pointes au-dessus des épaules, cou épais, la tête par-dessus.
    largeur = 8 if couchee else 5.5
    for dx in (-largeur, -largeur + 2, largeur - 2, largeur):
        longueur = (1 if abs(dx) == largeur else 2) + pointes
        for h in range(1, longueur + 1):
            c.point(CX + dx, haut_corps + (1.2 if abs(dx) == largeur else 0) - h + 0.5, NUIT)
    c.point(CX - 3, haut_corps + 1.5, MOUSSE)
    c.point(CX + 3, haut_corps + 2, TENDRE)
    c.trait(CX - 1, tete_y + 1, CX - 1, haut_corps + 2, ECORCE, 3)
    c.ellipse(CX, tete_y, 3.8 + crin * 0.5, 3.1 + crin * 0.4, NUIT, haut=PROFOND)
    for dx in (-2.5, -0.5, 1.5, 3):
        c.point(CX + dx - 0.5, tete_y + 3.4 + crin * 0.4 + (0.6 if dx in (-0.5, 3) else 0), NUIT)
    if yeux:
        oy.point(CX - 1.6, tete_y + 0.6, SABLE)   # deux yeux, séparés par deux pixels de crinière
        oy.point(CX + 1.6, tete_y + 0.6, SABLE)
    return c.image(), oy


def poses_face_dos():
    p = {}
    p["tapie"] = [dict(corps_y=18.5, tete_y=18, sol=21, queue=0.0, couchee=True),
                  dict(corps_y=18.5, tete_y=18, sol=21, queue=1.6, yeux=False, couchee=True)]
    p["rode"] = [
        dict(levees=(1, 0, 0, 1), queue=0.0),
        dict(corps_y=13.5, tete_y=5.5, queue=0.8),
        dict(levees=(0, 1, 1, 0), queue=1.6),
        dict(corps_y=13.5, tete_y=5.5, queue=2.4),
    ]
    p["signal"] = [dict(corps_y=15.5, tete_y=10, pointes=3, crin=1, queue=0.5),
                   dict(corps_y=15.5, tete_y=9.5, pointes=2, crin=1, queue=2.0)]
    p["bond"] = [dict(corps_y=11, tete_y=5, levees=(3, 3, 2, 2), sol=20, etire=1, pointes=2, queue=3.0),
                 dict(corps_y=14.5, tete_y=8, levees=(0, 0, 1, 1), pointes=2, queue=1.0)]
    p["touchee"] = [dict(corps_y=14, tete_y=3.5, levees=(1, 1, 0, 0), pointes=3, yeux=False, queue=2.5)]
    return p


# ---------------------------------------------------------------- Mitis endormie (fiche docs/fiches/gueule.md)
def endormie(souffle=0):
    """Couchée, roulée en boule, yeux fermés (case 32 × 24) : le corps rond, la queue enroulée devant, la tête
    posée sur les pattes avant, à droite ; les pointes du dos couchées. souffle : 0 ou 1 (le dos se soulève
    d'un pixel). La même image sert pour les trois directions (on la voit d'en haut, roulée)."""
    c = Calque()
    oy = Calque()
    cy = 18.0 - souffle * 0.5
    # La queue : elle fait le tour par-devant, sous le corps, et finit vers la tête.
    for i in range(16):
        t = i / 15
        c.point(6 + t * 16, 21.2 - math.sin(t * math.pi) * 0.8, ECORCE)
    # Le corps, rond et aplati ; le dos éclairé.
    c.ellipse(14.5, cy, 8.5, 3.6 + souffle * 0.4, ECORCE, haut=TAUPE)
    # La mousse et les petites feuilles sur le dos.
    for x, dy, couleur in ((9, -2.6, MOUSSE), (12, -3.4, TENDRE), (15, -3.6, MOUSSE), (18, -3.2, TENDRE)):
        c.point(x, cy + dy, couleur)
    # Les pointes du dos, couchées vers l'arrière (un pixel au-dessus du dos, décalé).
    for x in (8, 10, 12, 14, 16, 18):
        c.point(x - 0.5, cy - 3.6 - souffle * 0.4 - (0.5 if 11 <= x <= 16 else 0), NUIT)
    # Une patte avant repliée, griffes couleur os, sous la tête.
    c.trait(20, 20.5, 24, 20.5, ECORCE, 1)
    c.point(25, 20.5, OS)
    # La tête posée à droite, la crinière en boule, le museau sur la patte ; pas d'yeux (fermés).
    c.ellipse(23.5, 18.2, 3.3, 2.6, NUIT, haut=PROFOND)
    for dx in (-1.5, 0, 1.5):
        c.point(23.5 + dx, 21, NUIT)
    c.point(26.8, 19.5, ECORCE)
    return c.image(), oy


ANIMATIONS = ("tapie", "rode", "signal", "bond", "touchee", "dort")


def toutes_les_images():
    """{(animation, direction): [(corps, yeux), …]} pour les 3 directions."""
    resultat = {}
    pp, pf = poses_profil(), poses_face_dos()
    for nom in ANIMATIONS:
        if nom == "dort":
            for direction in ("cote", "bas", "haut"):
                resultat[(nom, direction)] = [endormie(0), endormie(1)]
            continue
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
    apercu = Image.new("RGBA", (largeur_bloc * 3, (HT + 2) * 8), H("5D7052"))
    for b, direction in enumerate(("cote", "bas", "haut")):
        for y, nom in enumerate(ANIMATIONS):
            for x, (c, yx) in enumerate(toutes[(nom, direction)]):
                apercu.alpha_composite(fusion(c, yx), (b * largeur_bloc + x * (L + 1), y * (HT + 2)))
    for x, p in enumerate(oiseaux):
        apercu.alpha_composite(fusion(*oiseaux[p]), (x * 12 + 2, 6 * (HT + 2) + 4))
    for b, direction in enumerate(("cote", "bas", "haut")):
        scene = fusion(*toutes[("rode", direction)][0])
        perche = fusion(*oiseaux["perche"])
        scene.alpha_composite(perche, (10, 2) if direction == "cote" else (12, 2))
        apercu.alpha_composite(scene, (b * largeur_bloc + 70, 6 * (HT + 2)))
        heros = Image.open(os.path.join(RACINE, "art", "export", "personnages", "heros", "jour", "heros_repos_bas.png")).convert("RGBA")
        apercu.alpha_composite(heros, (b * largeur_bloc + 104, 6 * (HT + 2) + 5))
    nuit = Image.new("RGBA", (largeur_bloc * 3, HT + 2), H("233026"))
    for b, direction in enumerate(("cote", "bas", "haut")):
        nuit.alpha_composite(fusion(*toutes[("tapie", direction)][0]), (b * largeur_bloc, 1))
    apercu.alpha_composite(nuit, (0, 7 * (HT + 2)))
    apercu.resize((apercu.width * 5, apercu.height * 5), Image.NEAREST).save(os.path.join(SORTIE, "apercu_mitis.png"))


if __name__ == "__main__":
    main()
