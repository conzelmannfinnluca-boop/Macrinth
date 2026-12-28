#!/bin/bash
set -euo pipefail
DEST="${1:-$HOME/Macrinth-source-0.2-Blue}"
[[ "$(uname -s)" == Darwin && "$(uname -m)" == x86_64 ]] || { echo "Der Intel-Mac-Build benötigt macOS x86_64."; exit 1; }
[[ -d "$DEST/packages/app-lib/src/launcher/vulkan-legacy" ]] || { echo "Zuerst Vorbereiten-Quellcode.command ausführen."; exit 1; }
for tool in git cargo rustc node pnpm java xcrun lipo; do
  command -v "$tool" >/dev/null || { echo "Build-Werkzeug fehlt: $tool."; exit 1; }
done
xcrun --find clang
xcrun --sdk macosx --show-sdk-path
[[ "$(rustc --version)" == "rustc 1.95.0 "* ]] || { echo "Rust 1.95.0 erforderlich."; exit 1; }
[[ "$(pnpm --version)" == "12.11.2" ]] || { echo "pnpm 12.11.2 erforderlich."; exit 1; }
node -e 'if (+process.versions.node.split(".")[0] < 24 || (process.versions.node.startsWith("24.") && +process.versions.node.split(".")[1] < 15)) process.exit(1)'
java -version
cd "$DEST"
export SQLX_OFFLINE=true TURBO_TELEMETRY_DISABLED=1 CARGO_INCREMENTAL=0
# Native Intel Rust supplies the required target. Rustup-based CI can add it if necessary.
if command -v rustup >/dev/null && [[ "$(command -v rustc)" == */.cargo/bin/rustc ]]; then
  rustup target add x86_64-apple-darwin
fi
printf '#[path="%s"]\nmod macrinth_vulkan_legacy;\n' "$DEST/packages/app-lib/src/launcher/macrinth_vulkan_legacy.rs" > "$DEST/macrinth-policy-tests.rs"
rustc --test --edition=2024 "$DEST/macrinth-policy-tests.rs" -o "$DEST/macrinth-policy-tests"
"$DEST/macrinth-policy-tests"
node --test apps/app-frontend/src/features/java/vulkan-legacy.test.mjs
pnpm install --frozen-lockfile
pnpm -w i18n:coverage
# Complete native Tauri build, not a web preview.
pnpm --filter=@modrinth/app run tauri build --target x86_64-apple-darwin --bundles app -- --profile release-with-thin-lto
APP="$DEST/target/x86_64-apple-darwin/release-with-thin-lto/bundle/macos/Macrinth.app"
test -d "$APP"
test "$(lipo -archs "$APP/Contents/MacOS/Macrinth")" = x86_64
echo "Build erfolgreich: $APP"
echo "Unsignierter oder ad-hoc-signierter Entwicklerbuild, nicht notarisiert. Vor einer Veröffentlichung sind Live-Tests und eigene Dienstregistrierung erforderlich."
