# Shared by the guest capture scripts.
OUT="/Volumes/My Shared Files/share/out"; mkdir -p "$OUT"
TOOLS="/Volumes/My Shared Files/share/tools"
BUNDLE=com.rahulprabhakar.hush
pause() { perl -e "select(undef,undef,undef,$1)"; }
quit_hush() { pkill -x Hush 2>/dev/null || true; pause 1.5; }
icon_position() { /tmp/iconpos "$BUNDLE"; }
popover_id() { /tmp/winid Hush | awk '$3==25 && $7>200 {print $1; exit}'; }
popover_origin() { /tmp/winid Hush | awk '$3==25 && $7>200 {printf "%d %d", $4, $5; exit}'; }
