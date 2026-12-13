#!/bin/bash
# Renders both cuts on this machine, with and without music.
# Output: renders/hush-launch[-nocli][-nomusic].mp4
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export FFMPEG="${FFMPEG:-/opt/homebrew/bin/ffmpeg}"

"$ROOT/scripts/setup.sh"
mkdir -p "$ROOT/renders"
# The full cut goes last, so index.html is left as the full cut.
for cut in nocli full; do
    name=hush-launch
    [ "$cut" = nocli ] && name=hush-launch-nocli
    node "$ROOT/scripts/build.mjs" "$cut"
    "$ROOT/scripts/hf.sh" render --quality high --fps 30 -o "$ROOT/renders/$name.mp4"
    "$FFMPEG" -loglevel error -y -i "$ROOT/renders/$name.mp4" -i "$ROOT/assets/generated/soundtrack-$cut-nomusic.wav" \
        -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart "$ROOT/renders/$name-nomusic.mp4"
done
ls -l "$ROOT/renders"/*.mp4
