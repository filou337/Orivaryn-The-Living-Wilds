#!/usr/bin/env bash
# Lance un script de beta-test sur une partie neuve, en protégeant la vraie partie (comme lancer_tests.sh).
#   lancer.sh nom [secondes_max] [resolution]
set -u
B="$(cd "$(dirname "$0")" && pwd)"
U="$HOME/.local/share/godot/app_userdata/Clairsève"
COPIE="$B/sauve"; mkdir -p "$COPIE"; rm -f "$COPIE"/*
for f in sauvegarde.json reprise.json parametres.json; do [ -f "$U/$f" ] && cp "$U/$f" "$COPIE/"; done
rm -f "$U/sauvegarde.json" "$U/reprise.json" "$U/parametres.json"
cd /home/philippe/Documents/Projets_perso/Jeux/Aventure/Orivaryn-The-Living-Wilds/game
timeout "${2:-200}" godot --path . --resolution "${3:-320x180}" --fixed-fps 60 --disable-vsync -s "$B/$1.gd" -- ${4:-} > "$B/${5:-$1}.txt" 2>&1
echo "code $?"
for f in sauvegarde.json reprise.json parametres.json; do
	if [ -f "$COPIE/$f" ]; then cp "$COPIE/$f" "$U/"; else rm -f "$U/$f"; fi
done
cmp -s "$COPIE/sauvegarde.json" "$U/sauvegarde.json" && echo "Sauvegarde intacte."
