#!/bin/bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-$HOME/Macrinth-source-0.1-Blue}"
COMMIT=40db6f53103793ff08b8b725e09094a7091bba91
[[ ! -e "$DEST" ]] || { echo "Ziel existiert bereits: $DEST. Nichts überschrieben."; exit 1; }
command -v git >/dev/null || { echo "Git fehlt."; exit 1; }
command -v shasum >/dev/null || { echo "shasum fehlt."; exit 1; }
echo "Macrinth 0.1: lädt den offiziellen Modrinth-Quellcode und wendet den lokalen Patch an."
echo "Es werden keine existierenden Launcher-Daten, Treiber, Passwörter oder Spiele verändert."
git clone --branch v0.25.1 --depth 1 https://github.com/modrinth/code.git "$DEST"
cd "$DEST"
[[ "$(git rev-parse HEAD)" == "$COMMIT" ]] || { echo "Unerwarteter Upstream-Stand. Abbruch."; exit 1; }
git apply --check "$HERE/macrinth-0.1.patch"
git apply "$HERE/macrinth-0.1.patch"
printf 'a8f31d3a52ce1225a543caa72758ba0d938aee6a3cf675dc0b659fd379b34336  %s\n' "$HERE/payload/libMoltenVK.dylib" | shasum -a 256 -c
mkdir -p packages/app-lib/src/launcher/vulkan-legacy
cp "$HERE/payload/libMoltenVK.dylib" "$HERE/payload/LICENSE-MoltenVK.txt" packages/app-lib/src/launcher/vulkan-legacy/
cp "$HERE"/payload/icons/* apps/app/icons/
# Public upstream production service endpoints, no private keys.
cp packages/app-lib/.env.prod packages/app-lib/.env
printf '\nQuellcode vorbereitet: %s\n' "$DEST"
echo "Der unveränderte Modrinth Launcher bleibt installiert."
echo "Zum Build auf macOS anschließend Build-Mac.command öffnen."
