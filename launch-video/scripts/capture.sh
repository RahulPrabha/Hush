#!/bin/bash
# Re-captures every product shot from a fresh build of Hush, inside a throwaway
# Tart VM that is deleted afterwards. Nothing on this Mac is launched or granted
# any permission. Needs Xcode, tart and ffmpeg.
#
# Usage: scripts/capture.sh            (writes assets/captures/)
#        KEEP_VM=1 scripts/capture.sh  (leave the VM running for debugging)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$ROOT/.." && pwd)"
VM=hush-video-vm
IMAGE=ghcr.io/cirruslabs/macos-golden-gate-base:latest
FFMPEG="${FFMPEG:-/opt/homebrew/bin/ffmpeg}"
WORK="$(mktemp -d)"
SHARE="$WORK/share"

if tart list --quiet --source local | grep -qx "$VM"; then
    echo "A VM called $VM already exists; delete it first (tart delete $VM)." >&2
    exit 1
fi

( cd "$REPO" && ./build.sh > "$WORK/build.log" 2>&1 ) || { tail -30 "$WORK/build.log"; exit 1; }
mkdir -p "$SHARE/tools"
cp -R "$REPO/dist/Hush.app" "$SHARE/Hush.app"
# Ad-hoc signature with the app's own entitlements, so it runs sandboxed like a release.
codesign --force --sign - --entitlements "$REPO/Hush/Hush/Hush.entitlements" "$SHARE/Hush.app"
cp "$ROOT"/scripts/vm/* "$SHARE/tools/"
"$FFMPEG" -loglevel error -y -f lavfi -i "gradients=s=3200x2000:c0=0x261a13:c1=0x704224:x0=0:y0=0:x1=0:y1=1999:d=1" \
    -frames:v 1 "$SHARE/wall.png"

tart clone "$IMAGE" "$VM"
cleanup() { tart stop "$VM" >/dev/null 2>&1 || true; tart delete "$VM" >/dev/null 2>&1 || true; rm -rf "$WORK"; }
[ -n "${KEEP_VM:-}" ] && echo "keeping $VM; shared folder: $SHARE" || trap cleanup EXIT
tart set "$VM" --cpu 6 --memory 8192 --display 3840x2400px
tart run --no-graphics --no-audio --no-clipboard --dir=share:"$SHARE" "$VM" > "$WORK/vm.log" 2>&1 &

# tart exec can hang while the guest is still starting, so every call is timed.
vm() { local t=$1; shift; perl -e 'alarm shift; exec @ARGV' "$t" tart exec "$VM" sh -c "$*"; }
tart ip "$VM" --wait 180 >/dev/null
for _ in $(seq 40); do vm 15 'pgrep -x Dock >/dev/null' 2>/dev/null && break; perl -e 'select(undef,undef,undef,3)'; done
for step in setup panel extras terminal; do
    echo "== $step"
    vm 400 "bash '/Volumes/My Shared Files/share/tools/guest-$step.sh'"
done

DEST="$ROOT/assets/captures"
mkdir -p "$DEST"
cp "$SHARE"/out/*.png "$SHARE"/out/panel-actions.log "$SHARE"/out/geometry.json "$DEST/"
rm -f "$DEST/terminal.png"
for name in panel terminal; do
    "$FFMPEG" -loglevel error -y -i "$SHARE/out/$name.mov" -vf "fps=30,format=yuv420p" \
        -c:v libx264 -preset slow -crf 14 -g 15 -an -movflags +faststart "$DEST/$name.mp4"
done
echo "Captures written to $DEST"
