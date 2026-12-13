#!/bin/bash
# Runs inside the capture VM: records a real Terminal window running the `hush`
# command, linked onto PATH the way the README describes.
set -euo pipefail
source "/Volumes/My Shared Files/share/tools/guest-lib.sh"

mkdir -p ~/.local/bin
ln -sf ~/Applications/Hush.app/Contents/MacOS/Hush ~/.local/bin/hush
touch ~/.hushlogin
echo 'export SHELL_SESSIONS_DISABLE=1' > ~/.zshenv
cat > ~/.zshrc <<'RC'
export PATH="$HOME/.local/bin:$PATH"
PROMPT='$ '
precmd_functions=()
chpwd_functions=()
printf '\e]7;\a\e]0;Terminal\a'
clear
RC
/tmp/profile /tmp/Capture.terminal
# No permanent scrollbar, no prompt marks.
defaults write -g AppleShowScrollBars -string WhenScrolling
defaults write com.apple.Terminal AutoMarkPromptLines -int 0

pkill -x Terminal 2>/dev/null || true
pkill -x Hush || true; pause 1.5
open ~/Applications/Hush.app; pause 3
~/.local/bin/hush stop >/dev/null; ~/.local/bin/hush volume 50 >/dev/null
open -a Terminal; pause 3
open -a Terminal /tmp/Capture.terminal; pause 3
/tmp/winid Terminal > /tmp/term.win; cat /tmp/term.win
# The frontmost ordinary window is the one the profile just opened.
read -r id _ _ x y w h < <(awk '$3==0 && $6>300 {print; exit}' /tmp/term.win)
w=${w%.*}; h=${h%.*}; x=${x%.*}; y=${y%.*}
echo "$x $y $w $h" > "$OUT/terminal-bounds.txt"
rm -f /tmp/term.mov
/tmp/record /tmp/term.mov "$x" "$y" "$w" "$h" 14 > /tmp/record.log 2>&1 & rec=$!
for _ in $(seq 100); do grep -q recording /tmp/record.log 2>/dev/null && break; pause 0.05; done
pause 0.4
/tmp/type 'hush play speech-blocker'; pause 0.9
/tmp/type 'hush volume 40'; pause 0.9
/tmp/type 'hush status'; pause 1
wait $rec
cp /tmp/term.mov "$OUT/terminal.mov"
screencapture -x -o -l "$id" "$OUT/terminal.png"
~/.local/bin/hush status
~/.local/bin/hush stop
pkill -x Terminal || true; pkill -x Hush || true
