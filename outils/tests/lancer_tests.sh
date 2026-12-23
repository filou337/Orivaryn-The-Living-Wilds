#!/usr/bin/env bash
# Lance les tests du jeu (scripts Godot de ce dossier). Chaque test a son propre dossier de données, vide et
# temporaire (XDG_DATA_HOME) : ta partie et tes paramètres ne sont jamais touchés, même si on coupe avec Ctrl+C.
#   outils/tests/lancer_tests.sh                 tous les tests, 3 à la fois
#   outils/tests/lancer_tests.sh test_arc        un seul (ou plusieurs, séparés par des espaces)
#   EN_MEME_TEMPS=1 outils/tests/lancer_tests.sh un par un (ordinateur chargé)
# Sorties des tests : /tmp/clairseve_tests/ ; leurs captures d'écran : /tmp/clairseve_tests/captures/.
# Un test échoue s'il plante, s'il dépasse 110 s ou s'il écrit « ÉCHEC ».
set -u
export ICI="$(cd "$(dirname "$0")" && pwd)"
export SORTIES=/tmp/clairseve_tests
mkdir -p "$SORTIES/captures"
un_test() {
	local t="$1" donnees code erreurs
	donnees="$(mktemp -d)"
	mkdir -p "$donnees/godot/app_userdata/Clairsève/captures"
	XDG_DATA_HOME="$donnees" timeout 110 godot --path "$ICI/../../game" --resolution 960x540 --fixed-fps 60 --disable-vsync -s "$ICI/$t.gd" > "$SORTIES/$t.txt" 2>&1
	code=$?
	erreurs=$(grep -cE "SCRIPT ERROR|ÉCHEC" "$SORTIES/$t.txt")
	cp "$donnees/godot/app_userdata/Clairsève/captures/"*.png "$SORTIES/captures/" 2>/dev/null
	rm -rf "$donnees"
	if [ $code -eq 0 ] && [ "$erreurs" -eq 0 ]; then echo "ok      $t"; return 0; fi
	echo "ÉCHEC   $t (code $code, $erreurs erreurs : $SORTIES/$t.txt)"
	return 1
}
export -f un_test
if [ $# -gt 0 ]; then TESTS=("$@"); else TESTS=($(cd "$ICI" && ls test_*.gd | sed 's/\.gd$//')); fi
# xargs rend un code différent de 0 si au moins un test a échoué.
printf '%s\n' "${TESTS[@]}" | xargs -P "${EN_MEME_TEMPS:-3}" -I{} bash -c 'un_test "$1"' _ {}
