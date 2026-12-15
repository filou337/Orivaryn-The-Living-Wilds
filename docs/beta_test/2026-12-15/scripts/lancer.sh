#!/usr/bin/env bash
# Lance un script de beta-test sur une partie neuve, en protégeant la vraie partie (comme lancer_tests.sh).
#   lancer.sh nom [secondes_max] [resolution] ["arguments du script"] [nom_de_sortie]
# Ta partie est copiée dans un dossier temporaire (jamais dans docs/), remise à la fin.
# Sorties (textes, images) : $BETA_SORTIE, sinon /tmp/clairseve_beta.
set -u
B="$(cd "$(dirname "$0")" && pwd)"
export BETA_SORTIE="${BETA_SORTIE:-/tmp/clairseve_beta}"; mkdir -p "$BETA_SORTIE"
U="$HOME/.local/share/godot/app_userdata/Clairsève"
COPIE="$(mktemp -d)"
for f in sauvegarde.json reprise.json parametres.json; do [ -f "$U/$f" ] && cp "$U/$f" "$COPIE/"; done
rm -f "$U/sauvegarde.json" "$U/reprise.json" "$U/parametres.json"
cd "$B/../../../../game"
timeout "${2:-200}" godot --path . --resolution "${3:-320x180}" --fixed-fps 60 --disable-vsync -s "$B/$1.gd" -- ${4:-} > "$BETA_SORTIE/${5:-$1}.txt" 2>&1
echo "code $?"
for f in sauvegarde.json reprise.json parametres.json; do
	if [ -f "$COPIE/$f" ]; then cp "$COPIE/$f" "$U/"; else rm -f "$U/$f"; fi
done
cmp -s "$COPIE/sauvegarde.json" "$U/sauvegarde.json" && echo "Sauvegarde intacte."
rm -rf "$COPIE"
