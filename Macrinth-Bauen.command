#!/bin/bash
# Local, isolated development build. No Homebrew, no sudo, no EFI changes.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd -P)"
ROOT="$HOME/Library/Application Support/MacrinthBuildTools/0.2"
DEST="$HOME/Macrinth-source-0.2-Blue"
[[ "$(uname -s)" == Darwin && "$(uname -m)" == x86_64 ]] || { echo "Nur für Intel-macOS."; exit 1; }
echo "MACRINTH 0.2 BLUE – lokaler Intel-Mac-Build"
echo "Der Build benötigt Internet, mehrere GB Downloads, 30 GB freien Speicher und Zeit."
echo "Es werden keine bestehenden Minecraft-Profile, Systemdateien, Treiber oder EFI geändert."
echo "Kompilierwerkzeuge werden privat in deinem Benutzerordner eingerichtet."
echo "Nur Apples eigene Command Line Tools werden bei Bedarf über Apples Installer installiert."
read -r -p "Fortfahren? JA eingeben: " answer
[[ "$answer" == JA ]] || exit 0
if ! xcode-select -p >/dev/null 2>&1 || ! xcrun --find clang >/dev/null 2>&1; then
  xcode-select --install || true
  echo "Installiere die Apple Command Line Tools im angezeigten Fenster. Danach diese Datei erneut öffnen."
  exit 0
fi
SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
[[ -d "$SDKROOT" ]] || { echo "macOS-SDK fehlt. Apple Command Line Tools aktualisieren."; exit 1; }
export SDKROOT
free_kb="$(df -Pk "$HOME" | awk 'END {print $4}')"
[[ "$free_kb" -ge 31457280 ]] || { echo "Mindestens 30 GB freier Speicher benötigt."; exit 1; }
umask 077
mkdir -p "$ROOT/downloads" "$ROOT/bin" "$ROOT/cache"
LOG="$ROOT/build-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG") 2>&1
trap 'rc=$?; echo "Build beendet (Code $rc). Protokoll: $LOG"; if [[ $rc -ne 0 ]]; then echo "Kein erfolgreicher App-Build bestätigt. Bestehende Modrinth-Installation unverändert."; fi' EXIT
fetch() {
  local url="$1" sha="$2" name="$3" f="$ROOT/downloads/$3"
  if [[ -f "$f" ]]; then
    if printf '%s  %s\n' "$sha" "$f" | shasum -a 256 -c; then return; fi
    echo "Lokaler Download stimmt nicht mit der Prüfsumme überein: $f. Bitte nur diese Datei entfernen und erneut versuchen."
    exit 1
  fi
  local partial
  partial="$(mktemp "$ROOT/downloads/.download.XXXXXX")"
  if ! curl --proto '=https' --tlsv1.2 --fail --location --connect-timeout 20 --max-time 1800 --retry 2 "$url" -o "$partial"; then rm -f "$partial"; exit 1; fi
  if ! printf '%s  %s\n' "$sha" "$partial" | shasum -a 256 -c; then rm -f "$partial"; exit 1; fi
  mv "$partial" "$f"
}
NODE="$ROOT/node"
if [[ ! -x "$NODE/bin/node" ]]; then
  [[ ! -e "$NODE" ]] || { echo "Unvollständiger Node-Ordner: $NODE"; exit 1; }
  fetch https://nodejs.org/dist/v24.15.0/node-v24.15.0-darwin-x64.tar.gz ffd5ee293467927f3ee731a553eb88fd1f48cf74eebc2d74a6babe4af228673b node.tar.gz
  tmp="$(mktemp -d "$ROOT/.node.XXXXXX")"
  tar -xzf "$ROOT/downloads/node.tar.gz" -C "$tmp" --strip-components 1
  test -x "$tmp/bin/node"
  mv "$tmp" "$NODE"
fi
export PATH="$NODE/bin:$PATH"
test "$(node -v)" = v24.15.0
PNPM="$ROOT/pnpm"
if [[ ! -x "$PNPM/pnpm" ]]; then
  [[ ! -e "$PNPM" ]] || { echo "Unvollständiger pnpm-Ordner: $PNPM"; exit 1; }
  fetch https://registry.npmjs.org/pnpm/-/pnpm-12.11.2.tgz eb57341b8b54fddaeededb15dbb77cc30a11750cecca301bfda02478fdff3a00 pnpm.tgz
  tmp="$(mktemp -d "$ROOT/.pnpm.XXXXXX")"
  tar -xzf "$ROOT/downloads/pnpm.tgz" -C "$tmp" --strip-components 1
  # pnpm 12 ships a native executable; replace its shell placeholder so
  # Rust/Tauri can spawn it directly on macOS, where ENOEXEC is not retried.
  fetch 'https://registry.npmjs.org/@pnpm/exe.darwin-x64/-/exe.darwin-x64-12.11.2.tgz' d70eb9999e447933b77fdd5e18b0aa933f091ea5e687011f36281209a180cc7f pnpm-native.tgz
  tar -xOf "$ROOT/downloads/pnpm-native.tgz" package/pnpm > "$tmp/pnpm"
  chmod 755 "$tmp/pnpm"
  test "$(lipo -archs "$tmp/pnpm")" = x86_64
  mv "$tmp" "$PNPM"
fi
export PATH="$PNPM:$PATH"
test "$(pnpm --version)" = 12.11.2
JDK="$ROOT/jdk"
if [[ ! -x "$JDK/Contents/Home/bin/java" ]]; then
  [[ ! -e "$JDK" ]] || { echo "Unvollständiges JDK: $JDK"; exit 1; }
  fetch 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_mac_hotspot_17.0.21.1_2.tar.gz' 63a1469b52a8063a9f70e539f815093f3a33ef71e6f901b5f43545dbe4e72858 jdk.tar.gz
  tmp="$(mktemp -d "$ROOT/.jdk.XXXXXX")"
  tar -xzf "$ROOT/downloads/jdk.tar.gz" -C "$tmp" --strip-components 1
  test -x "$tmp/Contents/Home/bin/java"
  mv "$tmp" "$JDK"
fi
export JAVA_HOME="$JDK/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"
"$JAVA_HOME/bin/java" -version
RUST="$ROOT/rust"
if [[ ! -x "$RUST/bin/rustc" || ! -x "$RUST/bin/cargo" ]]; then
  [[ ! -e "$RUST" ]] || { echo "Unvollständiger Rust-Ordner: $RUST"; exit 1; }
  stage="$(mktemp -d "$ROOT/.rust.XXXXXX")"
  mkdir -p "$stage/install"
  for c in rustc cargo rust-std; do
    case "$c" in
      rustc) sha=33db457715446a69ed6f69f78f5fbb9ca8e17a16585d1d7a0060479bfe4c7afc ;;
      cargo) sha=e2e1131ade2dddc0d779e0ab3a6a990085c7a654951235742823c3a1ce0f190f ;;
      rust-std) sha=2be13c14122b8d4d09b7f7c434fca9ae7215ec72049944189c88c4d9128ce504 ;;
    esac
    name="$c-1.95.0-x86_64-apple-darwin"
    fetch "https://static.rust-lang.org/dist/$name.tar.xz" "$sha" "$name.tar.xz"
    tar -xf "$ROOT/downloads/$name.tar.xz" -C "$stage"
    bash "$stage/$name/install.sh" --prefix="$stage/install" --disable-ldconfig
  done
  test -x "$stage/install/bin/rustc"
  test -x "$stage/install/bin/cargo"
  mv "$stage/install" "$RUST"
  rm -rf "$stage"
fi
export PATH="$RUST/bin:$PATH"
export CARGO_HOME="$ROOT/cache/cargo" GRADLE_USER_HOME="$ROOT/cache/gradle"
export npm_config_store_dir="$ROOT/cache/pnpm" CARGO_BUILD_JOBS=2
rustc --version
cargo --version
if [[ ! -e "$DEST" ]]; then
  bash "$HERE/Vorbereiten-Quellcode.command" "$DEST"
else
  [[ -d "$DEST/.git" ]] || { echo "Zielordner ist kein verifizierbarer Checkout."; exit 1; }
  (cd "$DEST"; test "$(git rev-parse HEAD)" = 40db6f53103793ff08b8b725e09094a7091bba91; git apply --reverse --check "$HERE/macrinth-0.2.patch")
  printf 'a8f31d3a52ce1225a543caa72758ba0d938aee6a3cf675dc0b659fd379b34336  %s\n' "$DEST/packages/app-lib/src/launcher/vulkan-legacy/libMoltenVK.dylib" | shasum -a 256 -c
fi
bash "$HERE/Build-Mac.command" "$DEST"
APP="$DEST/target/x86_64-apple-darwin/release-with-thin-lto/bundle/macos/Macrinth.app"
mkdir -p "$HOME/Applications"
if [[ ! -e "$HOME/Applications/Macrinth.app" ]]; then
  ditto "$APP" "$HOME/Applications/Macrinth.app"
  open -R "$HOME/Applications/Macrinth.app"
  echo "Fertig: Macrinth.app in deinem Benutzer-Programme-Ordner."
else
  echo "Macrinth.app existiert bereits. Neue App nicht darüberkopiert."
  open -R "$APP"
fi
