"""Redessine les jambes du héros : pantalon kraft, chaussures encre, 2 pixels de plus (cases de 16 × 18).

Ajoute aussi la COURSE (6 images par direction : grandes foulées, phase en l'air, corps penché, bras qui
balancent) : heros_course_<bas|haut|cote>.png. Fiche : docs/fiches/course_heros.md

Usage : python3 art/outils/generer_jambes_heros.py            (écrit les planches)
        python3 art/outils/generer_jambes_heros.py --apercu   (n'écrit que l'aperçu, pour valider)
Lit le haut du corps (tête, buste : rangées 0 à 13) des planches actuelles de art/export/personnages/heros/,
ajoute les nouvelles jambes (rangées 14 à 17), et écrit les planches en 16 × 18 :
  art/export/personnages/heros/<jour|nuit>/heros_<repos|marche|ramasse>_<bas|haut|cote>.png
  art/export/personnages/heros/apercu_jambes.png   (aperçu agrandi)
puis les copie dans game/assets/sprites/heros/.
Fiche : docs/fiches/jambes_heros.md

Chaque jambe est décrite rangée par rangée : la colonne de gauche de la jambe (2 pixels de large) à chaque rangée,
puis la chaussure (3 pixels, encre). Les rangées de la jambe forment un trait : il plie au genou quand la colonne change.
On peut relancer sans risque : le haut du corps (rangées 0 à 13) n'est jamais modifié.
Attention : relancer ÉCRASE les retouches faites à la main sur les jambes.
"""
import os
import shutil
import sys

from PIL import Image

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SOURCE = os.path.join(RACINE, "art", "export", "personnages", "heros")
JEU = os.path.join(RACINE, "game", "assets", "sprites", "heros")

H = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
ENCRE, KRAFT, ECORCE, BOIS = H("2A2620"), H("6E4A38"), H("3B2A22"), H("8F6243")
LARGEUR, HAUTEUR, HAUT_CORPS = 16, 18, 14   # le corps occupe les rangées 0 à 13 ; les jambes, 14 à 17


def jambe(debut, colonnes, chaussure, sens=0):
    """Une jambe : `debut` = première rangée, `colonnes` = x de gauche de la jambe à chaque rangée,
    `chaussure` = (x, y) du coin gauche de la chaussure, sens = -1 / 0 / +1 (de profil : orteils vers la droite = +1)."""
    return {"debut": debut, "colonnes": colonnes, "chaussure": chaussure, "sens": sens}


# ----- Face (bas) et dos (haut) : jambes côte à côte -----
def poses_face():
    """Repos + 4 images de marche. Le corps monte d'1 pixel quand une jambe passe (images 1 et 3)."""
    g_plante = jambe(14, [5, 5, 5], (4, 17))
    d_plante = jambe(14, [9, 9, 9], (9, 17))
    repos = {"decalage": 0, "jambes": [g_plante, d_plante]}
    # Image 1 : corps relevé d'1 pixel ; jambe droite tendue, jambe gauche pliée (pied levé, genou vers l'avant).
    g_levee = jambe(13, [5, 5], (4, 15))
    d_tendue = jambe(13, [9, 9, 9, 9], (9, 17))
    d_levee = jambe(13, [9, 9], (9, 15))
    g_tendue = jambe(13, [5, 5, 5, 5], (4, 17))
    # Images 0 et 2 : pas posé, les pieds un peu écartés (talon qui vient de toucher le sol).
    g_pose = jambe(14, [5, 4, 4], (3, 17))
    d_pose = jambe(14, [9, 10, 10], (10, 17))
    marche = [
        {"decalage": 0, "jambes": [g_pose, d_plante]},
        {"decalage": -1, "jambes": [g_levee, d_tendue]},
        {"decalage": 0, "jambes": [g_plante, d_pose]},
        {"decalage": -1, "jambes": [g_tendue, d_levee]},
    ]
    return repos, marche


# ----- Profil (côté, tourné vers la droite) : jambe proche en kraft, jambe du fond plus sombre (écorce) -----
def poses_profil():
    """Repos + 6 images de marche (le cycle de la tête existant : milieu, bas, haut, milieu, bas, haut)."""
    def pas(avant, arriere):
        return [dict(arriere, fond=True), avant]
    repos = {"decalage": 0, "jambes": [dict(jambe(14, [6, 6, 6], (6, 17), 1), fond=True), jambe(14, [8, 8, 8], (8, 17), 1)]}
    # Contact : jambe avant tendue en avant, jambe arrière en arrière sur la pointe.
    avant_contact = lambda: jambe(14, [8, 9, 10], (10, 17), 1)
    arriere_contact = lambda: jambe(14, [7, 6, 5], (4, 17), 1)
    # Appui : le pied avant revient sous le corps, le genou arrière commence à plier.
    avant_appui = lambda: jambe(14, [8, 9, 9], (9, 17), 1)
    arriere_appui = lambda: jambe(14, [7, 6, 6], (5, 16), 1)
    # Passage : jambe d'appui droite, l'autre pliée, genou en avant, pied levé derrière.
    appui_droit = lambda: jambe(14, [8, 8, 8], (8, 17), 1)
    pliee = lambda: jambe(14, [8, 9], (7, 16), 1)

    def proche_fond(proche, fond):
        return [dict(fond, fond=True), proche]

    marche = [
        {"decalage": 0, "jambes": proche_fond(avant_contact(), arriere_contact())},
        {"decalage": 0, "jambes": proche_fond(avant_appui(), arriere_appui())},
        {"decalage": 0, "jambes": proche_fond(appui_droit(), pliee())},
        {"decalage": 0, "jambes": proche_fond(arriere_contact(), avant_contact())},
        {"decalage": 0, "jambes": proche_fond(arriere_appui(), avant_appui())},
        {"decalage": 0, "jambes": proche_fond(pliee(), appui_droit())},
    ]
    return repos, marche


# ----- Course -----
def poses_course_face():
    """6 images (face et dos) : appui jambe gauche, compression, envol, puis la même chose de l'autre côté.
    decalage = rebond du corps (−2 en l'air), mains = (décalage vertical main gauche, main droite)."""
    appui_g = {"decalage": 0, "mains": (1, -1), "jambes": [jambe(14, [4, 4, 4], (3, 17)), jambe(14, [9, 9], (9, 15))]}
    compression_g = {"decalage": 1, "mains": (1, -1), "jambes": [jambe(15, [5, 5], (4, 17)), jambe(15, [9], (9, 16))]}
    envol_g = {"decalage": -2, "mains": (0, 0), "jambes": [jambe(12, [5, 5, 5], (4, 15)), jambe(12, [9, 9], (9, 14))]}
    appui_d = {"decalage": 0, "mains": (-1, 1), "jambes": [jambe(14, [5, 5], (4, 15)), jambe(14, [10, 10, 10], (10, 17))]}
    compression_d = {"decalage": 1, "mains": (-1, 1), "jambes": [jambe(15, [5], (4, 16)), jambe(15, [9, 9], (9, 17))]}
    envol_d = {"decalage": -2, "mains": (0, 0), "jambes": [jambe(12, [5, 5], (4, 14)), jambe(12, [9, 9, 9], (9, 15))]}
    return [appui_g, compression_g, envol_g, appui_d, compression_d, envol_d]


def poses_course_profil():
    """6 images de profil (tourné vers la droite) : contact, compression, envol, puis l'autre jambe.
    mains = (décalage horizontal de la main proche, de la main du fond)."""
    def p(dec, mains, proche, fond):
        return {"decalage": dec, "mains": mains, "penche": 1, "jambes": [dict(fond, fond=True), proche]}
    # Jambe tendue loin devant / jambe repliée haut derrière / jambes ramassées en l'air.
    devant = lambda d: jambe(14 + d, [8, 9, 10, 11][: 4 - d], (11 - d, 17), 1)
    derriere = lambda d: jambe(14 + d, [7, 6], (4, 15 + d), 1)
    sous = lambda d: jambe(14 + d, [8, 8][: 2 - d] or [8], (8, 16), 1)
    replie = lambda d: jambe(14 + d, [7], (5, 15 + d), 1)
    air_avant = jambe(12, [8, 9, 10], (11, 15), 1)
    air_arriere = jambe(12, [7, 6], (3, 14), 1)
    return [
        p(0, (1, -1), devant(0), derriere(0)),
        p(1, (0, 0), sous(1), replie(1)),
        p(-2, (-1, 1), air_arriere, air_avant),
        p(0, (-1, 1), derriere(0), devant(0)),
        p(1, (0, 0), replie(1), sous(1)),
        p(-2, (1, -1), air_avant, air_arriere),
    ]


def decaler_rangees(case, y0, y1, dx, dy=0):
    """Déplace les rangées y0 à y1 − 1 de dx pixels vers la droite et de dy vers le bas."""
    bloc = case.crop((0, y0, LARGEUR, y1))
    for y in range(y0, y1):
        for x in range(LARGEUR):
            case.putpixel((x, y), (0, 0, 0, 0))
    case.alpha_composite(bloc, (dx, y0 + dy))


def pencher(case, decalage):
    """Corps penché de profil (variante B, validée le 2026-12-14) : la tête (au-dessus du col) avance d'1 pixel
    vers la droite, et le haut de la capuche d'1 pixel de plus : la tête part en avant, en escalier."""
    col = HAUT_CORPS - 1 + decalage - 4    # le col est 4 rangées au-dessus de la ceinture
    decaler_rangees(case, 0, col, 1)
    decaler_rangees(case, 0, col - 3, 1)


def rentrer_tete(case, decalage):
    """De face et de dos, quand il touche le sol : la tête rentre d'1 pixel dans les épaules (le corps plonge
    vers l'avant). En l'air, elle reste normale."""
    col = HAUT_CORPS - 1 + decalage - 4
    decaler_rangees(case, 0, col, 0, 1)


def bouger_mains(case, decalage, mains, profil, ampleur=1):
    """Les mains (les 2 pixels qui dépassent sur les côtés, à la rangée de la ceinture − 1) bougent, en restant
    toujours collées au corps. De face / dos : vers le haut (−1) ou le bas (+1).
    De profil : la main proche (devant) sort vers l'avant (+1) ou rentre (−1) ; la main du fond sort vers
    l'arrière (−1) ou se cache derrière le corps (+1). ampleur (profil) : de combien de pixels la main sort."""
    y = HAUT_CORPS - 2 + decalage
    if profil:
        # (pixel de la manche, pixel du bord, sens vers l'extérieur, déplacement qui fait « sortir » la main)
        for (manche, bord, dehors, sortir), deplacement in zip([(12, 13, 1, 1), (3, 2, -1, -1)], mains):
            if deplacement == 0:
                continue
            couleur = case.getpixel((manche, y))
            if deplacement == sortir:   # le bras s'allonge de `ampleur` pixels
                for k in range(ampleur):
                    case.putpixel((bord + k * dehors, y), couleur)
                case.putpixel((bord + ampleur * dehors, y), ENCRE)
            else:                       # la main rentre : le bord redevient vide, la manche devient contour
                case.putpixel((bord, y), (0, 0, 0, 0))
                case.putpixel((manche, y), ENCRE)
        return
    for (manche, bord), deplacement in zip([(3, 2), (12, 13)], mains):
        if deplacement == 0:
            continue
        couleur = case.getpixel((manche, y))
        case.putpixel((bord, y), (0, 0, 0, 0))
        case.putpixel((manche, y), ENCRE)
        case.putpixel((manche, y + deplacement), couleur)
        case.putpixel((bord, y + deplacement), ENCRE)


def dessiner_jambes(image, ox, jambes):
    """Dessine les jambes dans la case qui commence à x = ox. Les jambes du fond d'abord."""
    for j in sorted(jambes, key=lambda j: not j.get("fond", False)):
        tissu = ECORCE if j.get("fond") else KRAFT
        pixels = []
        for i, x in enumerate(j["colonnes"]):
            pixels += [(x, j["debut"] + i), (x + 1, j["debut"] + i)]
        # Contour encre sur les côtés (là où il n'y a rien), pour que la jambe ressorte sur l'herbe.
        for x, y in pixels:
            for dx in (-1, 1):
                voisin = (x + dx, y)
                if voisin not in pixels and 0 <= ox + voisin[0] < ox + LARGEUR and image.getpixel((ox + voisin[0], y))[3] == 0:
                    image.putpixel((ox + voisin[0], y), ENCRE)
        for x, y in pixels:
            image.putpixel((ox + x, y), tissu)
        cx, cy = j["chaussure"]
        for x in range(cx, cx + 3):
            image.putpixel((ox + x, cy), ENCRE)


def ceinture(planche, i):
    """La rangée du bas du buste (la « ceinture ») dans l'image i : la plus basse rangée, entre 0 et 13, qui a
    au moins 10 pixels d'encre d'affilée. Selon les planches, elle est en 12 ou en 13."""
    for y in range(HAUT_CORPS - 1, -1, -1):
        suite = meilleure = 0
        for x in range(16):
            suite = suite + 1 if planche.getpixel((i * 16 + x, y)) == ENCRE else 0
            meilleure = max(meilleure, suite)
        if meilleure >= 10:
            return y
    raise ValueError("ceinture introuvable")


def corps(planche, i, decalage):
    """Le haut du corps de l'image i (tout ce qui est au-dessus de la ceinture, ceinture comprise), posé dans une
    case 16 × 18 avec la ceinture en rangée 13 + `decalage`. Ce qui est sous la ceinture (anciennes jambes) est
    ignoré : relancer l'outil donne toujours le même résultat."""
    case = Image.new("RGBA", (LARGEUR, HAUTEUR))
    bas = ceinture(planche, i)
    buste = planche.crop((i * 16, 0, i * 16 + 16, bas + 1))
    haut = HAUT_CORPS - 1 + decalage - bas   # où poser le buste pour que sa ceinture tombe au bon endroit
    if haut < 0:
        buste = buste.crop((0, -haut, 16, buste.height))
        haut = 0
    case.alpha_composite(buste, (0, haut))
    return recoller_tete(case)


def recoller_tete(case):
    """Si une rangée vide sépare la tête du buste (la tête qui « saute » trop haut), descend la tête d'1 pixel
    jusqu'à ce qu'elle touche le buste."""
    def vide(y):
        return all(case.getpixel((x, y))[3] == 0 for x in range(LARGEUR))
    for y in range(1, HAUT_CORPS):
        if vide(y) and not vide(y - 1) and not vide(y + 1):
            tete = case.crop((0, 0, LARGEUR, y))
            for yy in range(y + 1):
                for x in range(LARGEUR):
                    case.putpixel((x, yy), (0, 0, 0, 0))
            case.alpha_composite(tete, (0, 1))
            return recoller_tete(case)
    return case


def planche(cases):
    resultat = Image.new("RGBA", (LARGEUR * len(cases), HAUTEUR))
    for i, case in enumerate(cases):
        resultat.alpha_composite(case, (i * LARGEUR, 0))
    return resultat


def accroupi(buste_repos, sens_profil):
    """Héros accroupi (ramasser) : le corps descend de 3 pixels, genoux pliés vers l'avant, pieds à plat."""
    case = Image.new("RGBA", (LARGEUR, HAUTEUR))
    case.alpha_composite(corps(buste_repos, 0, 3), (0, 0))
    if sens_profil:
        jambes = [dict(jambe(17, [6], (5, 17), 1), fond=True), jambe(16, [10], (9, 17), 1)]
        # Genou proche, devant le buste.
        for x, y, c in ((10, 15, KRAFT), (11, 15, KRAFT), (12, 15, ENCRE), (10, 16, KRAFT), (11, 16, KRAFT), (12, 16, ENCRE)):
            case.putpixel((x, y), c)
        for x in range(9, 12):
            case.putpixel((x, 17), ENCRE)
        for x in range(5, 8):
            case.putpixel((x, 17), ENCRE)
        return case
    # Face / dos : genoux écartés de part et d'autre, pieds sous le corps.
    for x, y, c in ((2, 15, ENCRE), (3, 15, KRAFT), (3, 16, KRAFT), (2, 16, ENCRE),
                    (13, 15, ENCRE), (12, 15, KRAFT), (12, 16, KRAFT), (13, 16, ENCRE)):
        case.putpixel((x, y), c)
    for x in list(range(3, 7)) + list(range(9, 13)):
        case.putpixel((x, 17), ENCRE)
    return case


def main():
    seulement_apercu = "--apercu" in sys.argv
    apercu_cases = []
    for variante in ("jour", "nuit"):
        dossier = os.path.join(SOURCE, variante)
        sorties = {}
        for direction in ("bas", "haut", "cote"):
            repos_src = Image.open(os.path.join(dossier, f"heros_repos_{direction}.png")).convert("RGBA")
            marche_src = Image.open(os.path.join(dossier, f"heros_marche_{direction}.png")).convert("RGBA")
            repos, marche = poses_profil() if direction == "cote" else poses_face()
            case = corps(repos_src, 0, repos["decalage"])
            dessiner_jambes(case, 0, repos["jambes"])
            sorties[f"repos_{direction}"] = planche([case])
            cases = []
            for i, pose in enumerate(marche):
                case = corps(marche_src, i, pose["decalage"])
                dessiner_jambes(case, 0, pose["jambes"])
                cases.append(case)
            sorties[f"marche_{direction}"] = planche(cases)
            sorties[f"ramasse_{direction}"] = planche([accroupi(repos_src, direction == "cote")])
            cases = []
            profil = direction == "cote"
            for pose in (poses_course_profil() if profil else poses_course_face()):
                case = corps(repos_src, 0, pose["decalage"])
                if pose.get("penche"):
                    pencher(case, pose["decalage"])
                elif pose["decalage"] >= 0:   # face / dos, au sol
                    rentrer_tete(case, pose["decalage"])
                bouger_mains(case, pose["decalage"], pose["mains"], profil, 2 if profil else 1)
                dessiner_jambes(case, 0, pose["jambes"])
                cases.append(case)
            sorties[f"course_{direction}"] = planche(cases)
        for nom, image in sorties.items():
            if seulement_apercu:
                break
            image.save(os.path.join(dossier, f"heros_{nom}.png"))
            os.makedirs(os.path.join(JEU, variante), exist_ok=True)
            shutil.copy(os.path.join(dossier, f"heros_{nom}.png"), os.path.join(JEU, variante, f"heros_{nom}.png"))
        if variante == "jour":
            apercu_cases = sorties
    # Aperçu : une ligne par direction (repos, marche…, ramasse), sur l'herbe.
    lignes = [["repos_bas", "marche_bas", "ramasse_bas"], ["repos_cote", "marche_cote", "ramasse_cote"],
              ["repos_haut", "marche_haut", "ramasse_haut"], ["course_bas"], ["course_cote"], ["course_haut"]]
    apercu = Image.new("RGBA", (16 * 9, 20 * 6), H("5D7052"))
    for y, noms in enumerate(lignes):
        x = 0
        for nom in noms:
            apercu.alpha_composite(apercu_cases[nom], (x, y * 20 + 1))
            x += apercu_cases[nom].width + (2 if nom.startswith(("repos", "marche")) else 0)
    apercu.resize((apercu.width * 6, apercu.height * 6), Image.NEAREST).save(os.path.join(SOURCE, "apercu_jambes.png"))


if __name__ == "__main__":
    main()
