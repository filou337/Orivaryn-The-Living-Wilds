# Beta-test : chaque réglage lu dans le code existe-t-il dans game/data ? (val() renvoie 0 en silence sinon)
import json, re, glob, os
R = json.load(open('data/reglages.json')); D = json.load(open('data/difficulte.json')); O = json.load(open('data/objets.json'))
Rec = json.load(open('data/recettes.json'))
manque = []
def note(f, n, quoi): manque.append(f"{f}:{n}  {quoi}")
for f in sorted(glob.glob('scripts/**/*.gd', recursive=True)):
    src = open(f).read(); lignes = src.split('\n')
    # section des petits raccourcis _r(cle) / r(cle) de ce fichier
    sec = re.search(r'func _?r\(cle[^)]*\)[^\n]*\n\s*return [^\n]*Reglages\.val\("([a-z_]+)", cle\)', src)
    sec = sec.group(1) if sec else None
    for n, l in enumerate(lignes, 1):
        if l.strip().startswith('#'): continue
        for s, k in re.findall(r'Reglages\.val\("([a-z_0-9]+)",\s*"([a-z_0-9]+)"', l):
            if s not in R: note(f, n, f'section absente reglages.json : "{s}"')
            elif k not in R[s]: note(f, n, f'clé absente : reglages["{s}"]["{k}"]')
        if sec:
            for k in re.findall(r'\b_?r\("([a-z_0-9]+)"\)', l):
                if k not in R.get(sec, {}): note(f, n, f'clé absente : reglages["{sec}"]["{k}"] (via _r)')
        for k in re.findall(r'difficulte\("([a-z_0-9]+)"\)', l):
            for niv, v in D.items():
                if isinstance(v, dict) and k not in v: note(f, n, f'clé absente : difficulte["{niv}"]["{k}"]')
        for k in re.findall(r'Reglages\.objet\("([a-z_0-9]+)"\)', l):
            if k not in O.get('objets', {}): note(f, n, f'objet absent : "{k}"')
        for k in re.findall(r'Reglages\.source\("([a-z_0-9]+)"\)', l):
            if k not in O.get('sources', {}): note(f, n, f'source absente : "{k}"')
# objets cités dans les recettes et sources
ids = set(O.get('objets', {}))
for r in Rec.get('recettes', []) + Rec.get('au_feu', []):
    for champ in ('donne', 'cru'):
        v = r.get(champ)
        if isinstance(v, str) and v not in ids: manque.append(f"recettes.json  « {champ} » inconnu : {v}")
    for k in (r.get('demande') or r.get('ingredients') or {}):
        if k not in ids: manque.append(f"recettes.json  ingrédient inconnu : {k}")
for s, v in O.get('sources', {}).items():
    d = v.get('donne')
    if isinstance(d, str) and d not in ids: manque.append(f"objets.json  source {s} donne un objet inconnu : {d}")
# réglages jamais lus (dans aucun .gd ni test)
tout = ''.join(open(f).read() for f in glob.glob('scripts/**/*.gd', recursive=True) + glob.glob('../outils/tests/*.gd'))
inutiles = [f'{s}.{k}' for s, v in R.items() if isinstance(v, dict) for k in v if not k.startswith('_') and f'"{k}"' not in tout]
print("== réglages lus mais absents ==", *manque, sep='\n')
print("== réglages jamais lus (", len(inutiles), ") ==", *inutiles, sep='\n')
print("recette exemple :", Rec['recettes'][0])
