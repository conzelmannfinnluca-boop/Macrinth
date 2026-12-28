#!/bin/bash
set -euo pipefail
DEST="${1:-$HOME/Macrinth-source-0.1-Blue}"
[[ "$(uname -s)" == Darwin ]] || { echo "Der Mac-App-Build benötigt macOS."; exit 1; }
[[ "$(uname -m)" == x86_64 ]] || { echo "Für diese Testversion wird ein Intel-Mac-Build-Rechner benötigt."; exit 1; }
[[ -d "$DEST/packages/app-lib/src/launcher/vulkan-legacy" ]] || { echo "Zuerst Vorbereiten-Quellcode.command ausführen."; exit 1; }
for tool in git rustup cargo rustc node pnpm java xcodebuild lipo; do
  command -v "$tool" >/dev/null || { echo "Build-Werkzeug fehlt: $tool."; exit 1; }
done
xcodebuild -version
echo "Build benötigt Node >= 24.15, pnpm 12.11.2, Rust 1.95 und JDK 17."
cd "$DEST"
export SQLX_OFFLINE=true TURBO_TELEMETRY_DISABLED=1 CARGO_INCREMENTAL=0
rustup target add x86_64-apple-darwin
printf '#[path="%s"]\nmod macrinth_vulkan_legacy;\n' "$DEST/packages/app-lib/src/launcher/macrinth_vulkan_legacy.rs" > "$DEST/macrinth-policy-tests.rs"
rustc --test --edition=2024 "$DEST/macrinth-policy-tests.rs" -o "$DEST/macrinth-policy-tests"
"$DEST/macrinth-policy-tests"
pnpm install --frozen-lockfile
pnpm --filter=@modrinth/app run tauri build --target x86_64-apple-darwin --bundles app -- --profile release-with-thin-lto
APP="$DEST/target/x86_64-apple-darwin/release-with-thin-lto/bundle/macos/Macrinth.app"
test -d "$APP"
test "$(lipo -archs "$APP/Contents/MacOS/Macrinth")" = x86_64
echo "Build erfolgreich: $APP"
echo "Unsignierter oder ad-hoc-signierter Entwicklerbuild, nicht notarisiert. Vor einer Veröffentlichung sind Live-Tests und eigene Dienstregistrierung erforderlich."
