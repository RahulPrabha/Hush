#!/bin/bash
# Prepares everything the compositions load but the repository doesn't hold:
# the vendored library and font, the icons, the takes and the soundtrack, then
# writes both cuts. Needs macOS with Xcode tools, Node 22+ and ffmpeg.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/../Hush/Hush"
export FFMPEG="${FFMPEG:-/opt/homebrew/bin/ffmpeg}"

[ -d "$ROOT/node_modules" ] || (cd "$ROOT" && npm ci --no-fund --no-audit)
[ -f "$ROOT/assets/captures/panel.mp4" ] || { echo "No captures yet: run scripts/capture.sh first." >&2; exit 1; }
mkdir -p "$ROOT/assets/vendor" "$ROOT/assets/fonts" "$ROOT/assets/generated" "$ROOT/.cache/bin"

cp "$ROOT/node_modules/gsap/dist/gsap.min.js" "$ROOT/assets/vendor/"
cp "$ROOT/node_modules/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2" "$ROOT/assets/fonts/"
cp "$APP/Assets.xcassets/AppIcon.appiconset/icon_1024.png" "$ROOT/assets/generated/app-icon.png"

swiftc -O -o "$ROOT/.cache/bin/status_icon" "$ROOT/scripts/status_icon.swift"
"$ROOT/.cache/bin/status_icon" "$ROOT/assets/generated"
swiftc -O -parse-as-library -o "$ROOT/.cache/bin/product_sound" \
    "$ROOT/scripts/product_sound.swift" "$APP/NoiseGenerator.swift"

node "$ROOT/scripts/track_panel.mjs"
node "$ROOT/scripts/build.mjs"
