#!/bin/bash
# Runs inside the capture VM: stills of the panel in light mode, in other
# languages, and with Launch at login on. Settings are passed as launch
# arguments, which override the saved ones without writing them.
set -euo pipefail
source "/Volumes/My Shared Files/share/tools/guest-lib.sh"

open_panel() {  # language dark
    quit_hush
    open -n ~/Applications/Hush.app --args -AppleLanguages "($1)" -AppleLocale "$1" \
        -isDarkMode "$2" -selectedNoiseType Brown -savedVolume 0.5
    pause 3.5
    read -r ix iy <<< "$(icon_position)"
    /tmp/mouse move 700 600; /tmp/mouse rclick "$ix" "$iy"; pause 1
    /tmp/mouse click "$ix" "$iy"; pause 1.5
}
panel() {  # name language dark
    open_panel "$2" "$3"
    screencapture -x -o -l "$(popover_id)" "$OUT/panel-$1.png"
}

panel en en YES
panel light en NO
# Spanish is left out: the app truncates "Bloqueador de voces" in the panel.
for lang in fr de it pt-BR ja ko zh-Hans; do panel "$lang" "$lang" YES; done

# Launch at login, switched on in the real app (this VM is thrown away).
open_panel en YES
read -r wx wy <<< "$(popover_origin)"
/tmp/mouse click $((wx + 340)) $((wy + 492)); pause 1.5; /tmp/mouse move 700 600; pause 0.5
screencapture -x -o -l "$(popover_id)" "$OUT/panel-login-on.png"
quit_hush
