#!/usr/bin/env bash
# Lance les tests du jeu (scripts Godot de ce dossier), en protégeant ta partie : la sauvegarde et les
# paramètres sont copiés au début, retirés avant chaque test (il part d'une partie neuve, pas de la tienne)
# et remis après.
#   outils/tests/lancer_tests.sh                 tous les tests
#   outils/tests/lancer_tests.sh test_arc        un seul (ou plusieurs, séparés par des espaces)
# Les captures d'écran des tests vont dans le dossier de données du jeu, sous-dossier « captures » ;
# les sorties des tests dans /tmp/orivaryn_tests/.
set -u
ICI="$(cd "$(dirname "$0")" && pwd)"
JEU="$ICI/../../game"
U="$HOME/.local/share/godot/app_userdata/Orivaryn — Hushwild"
COPIE="$(mktemp -d)"
SORTIES=/tmp/orivaryn_tests
mkdir -p "$SORTIES" "$U/captures"
for f in sauvegarde.json reprise.json parametres.json; do
	[ -f "$U/$f" ] && cp "$U/$f" "$COPIE/"
done
remettre() {
	for f in sauvegarde.json reprise.json parametres.json; do
		if [ -f "$COPIE/$f" ]; then cp "$COPIE/$f" "$U/"; else rm -f "$U/$f"; fi
	done
}
if [ $# -gt 0 ]; then TESTS=("$@"); else TESTS=($(cd "$ICI" && ls test_*.gd | sed 's/\.gd$//')); fi
echoues=0
cd "$JEU"
for t in "${TESTS[@]}"; do
	rm -f "$U/sauvegarde.json" "$U/reprise.json" "$U/parametres.json"
	timeout 110 godot --path . --resolution 960x540 --fixed-fps 60 --disable-vsync -s "$ICI/$t.gd" > "$SORTIES/$t.txt" 2>&1
	code=$?
	erreurs=$(grep -c "SCRIPT ERROR" "$SORTIES/$t.txt")
	remettre
	if [ $code -eq 0 ] && [ "$erreurs" -eq 0 ]; then echo "ok      $t"; else echo "ÉCHEC   $t (code $code, $erreurs erreurs : $SORTIES/$t.txt)"; echoues=$((echoues + 1)); fi
done
if [ -f "$COPIE/sauvegarde.json" ] && cmp -s "$COPIE/sauvegarde.json" "$U/sauvegarde.json"; then echo "Sauvegarde intacte."; fi
rm -rf "$COPIE"
exit $echoues
