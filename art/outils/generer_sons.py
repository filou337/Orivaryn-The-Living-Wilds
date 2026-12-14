"""Fabrique les sons « maison » d'Orivaryn (fiche docs/fiches/sons.md) : ambiances, cœur, feu, pas dans l'eau, Mitis.

Comme pour les dessins : tout sort d'un script, avec un hasard fixé (graine), donc on peut le relancer et retoucher
un son en changeant quelques nombres. Rien à créditer (ces sons sont à nous).

Lancer :  python3 art/outils/generer_sons.py
Sortie :  audio/sfx/fabriques/*.ogg (sources) puis copie dans game/assets/sons/
Ensuite : godot --headless --path game --import

Quelques mots :
- un « bruit » est un signal au hasard (comme un souffle) ; on le « filtre » pour ne garder que les graves (vent,
  grondement) ou les aigus (feuilles, frôlement) ;
- une « enveloppe » fait monter puis descendre le volume d'un son (attaque, puis chute) ;
- les ambiances et le feu tournent en BOUCLE : la fin est fondue dans le début, pour qu'on n'entende pas la reprise.
"""
import os
import shutil
import subprocess
import tempfile

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

FREQ = 44100  # échantillons par seconde
RACINE = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
SOURCES = os.path.join(RACINE, "audio", "sfx", "fabriques")
JEU = os.path.join(RACINE, "game", "assets", "sons")
hasard = np.random.default_rng(1207)


# ---------- briques de base ----------

def temps(duree):
	return np.arange(int(duree * FREQ)) / FREQ


def bruit(duree):
	return hasard.standard_normal(int(duree * FREQ))


def passe_bas(signal, coupure, ordre=2):
	return sosfilt(butter(ordre, coupure, "lowpass", fs=FREQ, output="sos"), signal)


def passe_haut(signal, coupure, ordre=2):
	return sosfilt(butter(ordre, coupure, "highpass", fs=FREQ, output="sos"), signal)


def passe_bande(signal, bas, haut, ordre=2):
	return sosfilt(butter(ordre, [bas, haut], "bandpass", fs=FREQ, output="sos"), signal)


def lent_au_hasard(duree, vitesse_hz, mini=0.0, maxi=1.0):
	"""Une courbe qui ondule doucement au hasard (pour les rafales de vent, etc.), entre mini et maxi."""
	c = passe_bas(bruit(duree + 2.0), vitesse_hz, 1)[int(FREQ):int(FREQ) + int(duree * FREQ)]
	c = (c - c.min()) / (c.max() - c.min() + 1e-9)
	return mini + c * (maxi - mini)


def enveloppe(n, attaque, chute):
	"""Monte en « attaque » secondes, puis retombe en exponentielle (chute : temps pour perdre ≈ 63 %)."""
	t = np.arange(n) / FREQ
	return np.minimum(t / max(attaque, 1e-4), 1.0) * np.exp(-np.maximum(t - attaque, 0.0) / chute)


def poser(piste, son, debut_s, volume=1.0):
	"""Ajoute un son court dans une piste, à partir de debut_s (en boucle : ce qui dépasse revient au début)."""
	indices = (int(debut_s * FREQ) + np.arange(len(son))) % len(piste)
	np.add.at(piste, indices, son * volume)


def echo_grotte(signal, duree_s=1.6, force=0.35):
	"""Une résonance de grotte : le son, suivi d'une traîne de bruit qui s'éteint (réverbération simple)."""
	n = int(duree_s * FREQ)
	traine = hasard.standard_normal(n) * np.exp(-np.arange(n) / FREQ / (duree_s / 5.0))
	traine = passe_bas(traine, 2500)
	traine[0] = 0.0
	traine /= np.sqrt(np.sum(traine ** 2))
	return signal + force * np.convolve(signal, traine)[:len(signal)]


def en_boucle(signal, duree_s, fondu_s=1.0):
	"""Coupe à duree_s et fond la fin dans le début : en boucle, on n'entend pas la reprise."""
	n, f = int(duree_s * FREQ), int(fondu_s * FREQ)
	assert len(signal) >= n + f
	sortie = signal[:n].copy()
	rampe = np.linspace(0.0, 1.0, f)
	sortie[:f] = signal[:f] * rampe + signal[n:n + f] * (1.0 - rampe)
	return sortie


def normaliser_crete(signal, crete_db):
	return signal / (np.max(np.abs(signal)) + 1e-9) * 10 ** (crete_db / 20.0)


def normaliser_moyenne(signal, moyenne_db, crete_max_db=-3.0):
	"""Règle le volume moyen (RMS) ; si une crête dépasse crete_max_db, on baisse tout (pas de saturation)."""
	signal = signal / (np.sqrt(np.mean(signal ** 2)) + 1e-9) * 10 ** (moyenne_db / 20.0)
	crete = np.max(np.abs(signal))
	if crete > 10 ** (crete_max_db / 20.0):
		signal *= 10 ** (crete_max_db / 20.0) / crete
	return signal


# ---------- les sons ----------

def chant_oiseau():
	"""Quelques notes rapides qui glissent dans les aigus (un petit passereau)."""
	notes = []
	base = hasard.uniform(2600, 4200)
	for _ in range(hasard.integers(2, 6)):
		d = hasard.uniform(0.05, 0.12)
		t = temps(d)
		glisse = base * (1.0 + hasard.uniform(-0.25, 0.35) * t / d)
		phase = 2 * np.pi * np.cumsum(glisse) / FREQ
		note = np.sin(phase) * np.sin(np.pi * t / d) ** 2
		notes.append(note)
		notes.append(np.zeros(int(hasard.uniform(0.03, 0.09) * FREQ)))
	return np.concatenate(notes)


def ambiance_jour():
	d = 26.0
	vent = passe_bas(bruit(d), 400) * lent_au_hasard(d, 0.15, 0.3, 1.0)
	feuilles = passe_bande(bruit(d), 2000, 6500) * lent_au_hasard(d, 0.25, 0.0, 1.0) ** 2 * 0.25
	piste = vent + feuilles
	oiseaux = np.zeros_like(piste)
	for debut in np.sort(hasard.uniform(0, 24.5, 7)):
		poser(oiseaux, chant_oiseau(), debut, hasard.uniform(0.25, 0.6))
	piste = normaliser_moyenne(piste, -34) + normaliser_crete(oiseaux, -16)
	return en_boucle(piste, 25.0)


def cri_grillon(t0, piste, hauteur, volume):
	"""Une stridulation : 3 ou 4 petites impulsions d'une note aiguë, très serrées."""
	for k in range(hasard.integers(3, 5)):
		d = 0.012
		t = temps(d)
		poser(piste, np.sin(2 * np.pi * hauteur * t) * np.sin(np.pi * t / d), t0 + k * 0.022, volume)


def ambiance_nuit():
	d = 26.0
	vent = passe_bas(bruit(d), 250) * lent_au_hasard(d, 0.1, 0.4, 1.0)
	piste = normaliser_moyenne(vent, -36)
	grillons = np.zeros_like(piste)
	for hauteur, rythme, volume in [(4300, 0.55, 1.0), (4700, 0.71, 0.6), (3900, 0.9, 0.35)]:
		t0 = hasard.uniform(0, 0.5)
		while t0 < 25.0:
			cri_grillon(t0, grillons, hauteur * hasard.uniform(0.99, 1.01), volume * hasard.uniform(0.7, 1.0))
			t0 += rythme * hasard.uniform(0.9, 1.1)
	# les grillons se taisent un peu par moments (moins mécanique)
	grillons *= lent_au_hasard(len(grillons) / FREQ, 0.2, 0.35, 1.0)
	piste += normaliser_crete(grillons, -22)
	return en_boucle(piste, 25.0)


def goutte():
	"""Une goutte qui tombe dans une flaque : un « plic » bref qui monte un peu dans les aigus."""
	d = 0.09
	t = temps(d)
	frequence = hasard.uniform(1300, 2400) * (1.0 + 0.6 * t / d)
	son = np.sin(2 * np.pi * np.cumsum(frequence) / FREQ) * enveloppe(len(t), 0.002, 0.018)
	return np.concatenate([son, np.zeros(int(1.6 * FREQ))])


def ambiance_grotte():
	d = 23.0
	grondement = passe_bas(bruit(d), 70, 4) * lent_au_hasard(d, 0.08, 0.6, 1.0)
	piste = normaliser_moyenne(grondement, -33)
	gouttes = np.zeros_like(piste)
	t0 = 1.3
	while t0 < 21.5:
		poser(gouttes, echo_grotte(goutte(), 1.6, 0.6), t0, hasard.uniform(0.4, 1.0))
		t0 += hasard.uniform(2.2, 5.0)
	piste += normaliser_crete(gouttes, -15)
	return en_boucle(piste, 22.0)


def craquement():
	"""Un « crac » du feu : un claquement très court, plus ou moins sec."""
	n = int(hasard.uniform(0.004, 0.02) * FREQ)
	son = passe_bande(hasard.standard_normal(n), hasard.uniform(800, 2500), hasard.uniform(4000, 9000)) * enveloppe(n, 0.0005, n / FREQ / 4)
	return son


def feu():
	d = 8.0
	souffle = passe_bande(bruit(d), 120, 700) * lent_au_hasard(d, 1.5, 0.6, 1.0)
	piste = normaliser_moyenne(souffle, -30)
	cracs = np.zeros_like(piste)
	t0 = 0.0
	while t0 < d - 0.1:
		poser(cracs, craquement(), t0, hasard.uniform(0.1, 1.0) ** 2)
		t0 += hasard.exponential(0.08)
	piste += normaliser_crete(cracs, -8)
	return en_boucle(piste, 7.0)


def coeur():
	"""« Poum-poum » : deux coups sourds, le second plus faible. Un choc très grave, plus un « toc » dans les
	médiums (harmoniques et souffle étouffé) : sans lui, un haut-parleur de téléphone ne le rendrait presque pas."""
	def coup(force):
		d = 0.16
		t = temps(d)
		frequence = 62 * (1.0 + 0.8 * np.exp(-t / 0.02))   # la note tombe vite : un choc, pas une note
		phase = 2 * np.pi * np.cumsum(frequence) / FREQ
		env = enveloppe(len(t), 0.004, 0.045)
		grave = np.sin(phase) + 0.6 * np.sin(2 * phase) + 0.45 * np.sin(3 * phase) + 0.3 * np.sin(4 * phase)
		toc = passe_bande(hasard.standard_normal(len(t)), 150, 600) * enveloppe(len(t), 0.002, 0.02)
		return (grave * env + toc * 0.8) * force
	piste = np.zeros(int(0.45 * FREQ))
	poser(piste, coup(1.0), 0.0)
	poser(piste, coup(0.7), 0.17)
	return normaliser_crete(passe_bas(piste, 1500), -1)


def pas_eau():
	"""Un pas dans l'eau peu profonde : un « floc » (bruit) et deux ou trois bulles."""
	d = 0.3
	floc = passe_bande(bruit(d), 500, 3500) * enveloppe(int(d * FREQ), 0.008, 0.05)
	piste = floc.copy()
	for _ in range(hasard.integers(2, 4)):
		b = 0.035
		t = temps(b)
		frequence = hasard.uniform(500, 1100) * (1.0 + 1.2 * t / b)
		bulle = np.sin(2 * np.pi * np.cumsum(frequence) / FREQ) * enveloppe(len(t), 0.002, 0.01)
		poser(piste, bulle, hasard.uniform(0.02, 0.16), 0.5)
	return normaliser_crete(piste, -1)


def frolement():
	"""Mitis frôle des feuilles : un froissement doux, deux ou trois petits à-coups."""
	d = 0.45
	piste = np.zeros(int(d * FREQ))
	for _ in range(hasard.integers(2, 4)):
		n = int(hasard.uniform(0.06, 0.14) * FREQ)
		son = passe_bande(hasard.standard_normal(n), 1500, 5500) * np.sin(np.pi * np.arange(n) / n) ** 2
		poser(piste, son, hasard.uniform(0.0, d - n / FREQ), hasard.uniform(0.5, 1.0))
	return normaliser_crete(piste, -1)


def souffle():
	"""Son signal : un feulement grave et rauque (souffle filtré, haché vite) sur une note très basse qui gronde."""
	d = 0.7
	t = temps(d)
	forme = np.sin(np.pi * np.minimum(t / d, 1.0)) ** 0.6
	rauque = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 34 * t))   # le « r » du grondement
	feulement = passe_bande(bruit(d), 400, 2600) * rauque
	grave = np.sin(2 * np.pi * np.cumsum(85 + 10 * np.sin(2 * np.pi * 3 * t)) / FREQ) * rauque
	piste = (feulement * 0.8 + grave * 0.6) * forme
	return normaliser_crete(passe_bas(piste, 3500), -1)


def cri():
	"""Le cri du bond : une note qui monte d'un coup puis retombe, rugueuse, avec du souffle."""
	d = 0.55
	t = temps(d)
	monte = np.minimum(t / 0.08, 1.0)
	frequence = 420 + 620 * monte - 400 * np.maximum(t - 0.2, 0.0) / (d - 0.2) + 25 * np.sin(2 * np.pi * 22 * t)
	phase = 2 * np.pi * np.cumsum(frequence) / FREQ
	voix = sum(np.sin(k * phase) / k for k in range(1, 7))   # une note riche (plusieurs harmoniques)
	voix = np.tanh(voix * 2.0)                               # un peu saturée : rugueuse
	piste = (voix + passe_bande(bruit(d), 1500, 6000) * 0.5) * enveloppe(len(t), 0.015, 0.22)
	return normaliser_crete(passe_bas(piste, 7000), -1)


def fuite():
	"""Elle s'enfuit : des froissements rapides qui s'éloignent (de plus en plus faibles et sourds)."""
	d = 1.3
	piste = np.zeros(int(d * FREQ))
	t0 = 0.0
	while t0 < d - 0.15:
		n = int(hasard.uniform(0.04, 0.09) * FREQ)
		loin = t0 / d
		son = passe_bande(hasard.standard_normal(n), 900, 5500 - 3500 * loin) * np.sin(np.pi * np.arange(n) / n) ** 2
		poser(piste, son, t0, (1.0 - loin) ** 1.5)
		t0 += hasard.uniform(0.07, 0.12)
	return normaliser_crete(piste, -1)


def sommeil():
	"""Elle dort : une respiration lente et grave (inspiration soufflée, expiration qui ronronne), en boucle."""
	cycle = 4.6
	d = cycle * 2 + 1.0
	t = temps(d)
	phase = (t % cycle) / cycle
	inspire = np.where(phase < 0.4, np.sin(np.pi * phase / 0.4), 0.0)
	expire = np.where(phase >= 0.45, np.sin(np.pi * (phase - 0.45) / 0.55), 0.0)
	souffle_in = passe_bande(bruit(d), 250, 1200) * inspire ** 1.5 * 0.5
	ronron = np.sin(2 * np.pi * 55 * t) * (0.6 + 0.4 * np.sin(2 * np.pi * 21 * t))
	souffle_out = (passe_bande(bruit(d), 150, 700) * 0.7 + ronron * 0.5) * expire ** 1.2
	piste = passe_bas(souffle_in + souffle_out, 1500)
	return en_boucle(normaliser_crete(piste, -3), cycle * 2, 0.5)


# ---------- écriture ----------

SONS = {
	"ambiance/jour": ambiance_jour, "ambiance/nuit": ambiance_nuit, "ambiance/grotte": ambiance_grotte,
	"feu": feu, "coeur": coeur,
	"pas/pas_eau_000": pas_eau, "pas/pas_eau_001": pas_eau, "pas/pas_eau_002": pas_eau,
	"mitis/frolement_000": frolement, "mitis/frolement_001": frolement, "mitis/frolement_002": frolement,
	"mitis/souffle": souffle, "mitis/cri": cri, "mitis/fuite": fuite, "mitis/sommeil": sommeil,
}
BOUCLES = ["ambiance/jour", "ambiance/nuit", "ambiance/grotte", "feu", "mitis/sommeil"]


def ecrire(nom, signal):
	assert np.max(np.abs(signal)) <= 1.0, nom
	source = os.path.join(SOURCES, nom.replace("/", "_") + ".ogg")
	os.makedirs(os.path.dirname(source), exist_ok=True)
	with tempfile.TemporaryDirectory() as dossier:
		wav = os.path.join(dossier, "son.wav")
		wavfile.write(wav, FREQ, (signal * 32767).astype(np.int16))
		subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "5", source], check=True)
	jeu = os.path.join(JEU, nom + ".ogg")
	os.makedirs(os.path.dirname(jeu), exist_ok=True)
	shutil.copy(source, jeu)
	moyenne = 20 * np.log10(np.sqrt(np.mean(signal ** 2)) + 1e-9)
	crete = 20 * np.log10(np.max(np.abs(signal)) + 1e-9)
	texte = f"{nom:22s} {len(signal) / FREQ:5.2f} s   moyenne {moyenne:6.1f} dB   crête {crete:5.1f} dB"
	if nom in BOUCLES:   # la reprise de la boucle : le saut entre le dernier et le premier échantillon
		saut = abs(signal[-1] - signal[0])
		pas_normal = np.mean(np.abs(np.diff(signal)))
		texte += f"   reprise : saut {saut:.4f} (pas habituel {pas_normal:.4f})"
	print(texte)


def apercu(sons):
	"""Tous les sons à la suite (les boucles : leurs 6 premières secondes), séparés par un silence : pour tout
	écouter d'un coup (audio/sfx/fabriques/apercu_sons.ogg, comme les apercu_*.png des dessins)."""
	morceaux = []
	for nom, signal in sons.items():
		morceaux.append(signal[:6 * FREQ] if nom in BOUCLES else signal)
		morceaux.append(np.zeros(int(0.8 * FREQ)))
	tout = np.concatenate(morceaux)
	with tempfile.TemporaryDirectory() as dossier:
		wav = os.path.join(dossier, "son.wav")
		wavfile.write(wav, FREQ, (tout * 32767).astype(np.int16))
		sortie = os.path.join(SOURCES, "apercu_sons.ogg")
		subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "5", sortie], check=True)
	print("aperçu : " + " · ".join(sons))


if __name__ == "__main__":
	faits = {}
	for nom, fabrique in SONS.items():
		faits[nom] = fabrique()
		ecrire(nom, faits[nom])
	apercu(faits)
