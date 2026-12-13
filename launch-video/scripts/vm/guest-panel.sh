#!/bin/bash
# Runs inside the capture VM. Fresh settings, then: menu bar stills (stopped,
# playing, panel open) and one recorded take of the controls panel.
set -euo pipefail
source "/Volumes/My Shared Files/share/tools/guest-lib.sh"

quit_hush
rm -rf ~/Library/Containers/$BUNDLE/Data/Library/Preferences/* 2>/dev/null || true
killall cfprefsd 2>/dev/null || true; pause 2
open ~/Applications/Hush.app; pause 4
killall NotificationCenter 2>/dev/null || true; pause 2    # clear any banners
read -r ix iy <<< "$(icon_position)"
/tmp/mouse move 700 600; pause 1
screencapture -x -R 0,0,1600,26 "$OUT/menubar-stopped.png"
/tmp/mouse rclick "$ix" "$iy"; pause 1.5; /tmp/mouse move 700 600; pause 1
screencapture -x -R 0,0,1600,26 "$OUT/menubar-playing.png"

# Open once to learn where the panel sits, then close it again.
/tmp/mouse click "$ix" "$iy"; pause 1.5
read -r wx wy <<< "$(popover_origin)"
/tmp/mouse click "$ix" "$iy"; pause 1; /tmp/mouse move 700 600; pause 0.5
awk -v wx="$wx" -v wy="$wy" -v ix="$ix" -v iy="$iy" '
    /^#/ || NF == 0 { next }
    $3 == "@icon" { print $1, $2, ix, iy; next }
    $2 == "drag"  { print $1, $2, $3 + wx, $4 + wy, $5 + wx, $6 + wy, $7; next }
    { print $1, $2, $3 + wx, $4 + wy }' "$TOOLS/take-panel.txt" > /tmp/take.txt

rm -f /tmp/panel.mov
/tmp/record /tmp/panel.mov "$wx" "$wy" 386 583 12.5 > /tmp/record.log 2>&1 & rec=$!
for _ in $(seq 100); do grep -q recording /tmp/record.log 2>/dev/null && break; pause 0.05; done
/tmp/act /tmp/take.txt > "$OUT/panel-actions.log"
wait $rec
cp /tmp/panel.mov "$OUT/panel.mov"
screencapture -x -R 0,0,1600,26 "$OUT/menubar-open.png"
screencapture -x -o -l "$(popover_id)" "$OUT/panel-speech.png"
printf '{"window":[%s,%s],"icon":[%s,%s]}\n' "$wx" "$wy" "$ix" "$iy" > "$OUT/geometry.json"
