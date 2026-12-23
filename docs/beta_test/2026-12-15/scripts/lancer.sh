#!/usr/bin/env bash
# Lance un script de beta-test sur une partie neuve, dans un dossier de données temporaire (comme lancer_tests.sh).
#   lancer.sh nom [secondes_max] [resolution] ["arguments du script"] [nom_de_sortie]
# Ta partie n'est jamais touchée.
# Sorties (textes, images) : $BETA_SORTIE, sinon /tmp/clairseve_beta.
set -u
B="$(cd "$(dirname "$0")" && pwd)"
export BETA_SORTIE="${BETA_SORTIE:-/tmp/clairseve_beta}"; mkdir -p "$BETA_SORTIE"
DONNEES="$(mktemp -d)"
cd "$B/../../../../game"
XDG_DATA_HOME="$DONNEES" timeout "${2:-200}" godot --path . --resolution "${3:-320x180}" --fixed-fps 60 --disable-vsync -s "$B/$1.gd" -- ${4:-} > "$BETA_SORTIE/${5:-$1}.txt" 2>&1
echo "code $?"
rm -rf "$DONNEES"
