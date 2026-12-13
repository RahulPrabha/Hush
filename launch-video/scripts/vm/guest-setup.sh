#!/bin/bash
# Runs inside a fresh capture VM: builds the helper tools, makes a Retina
# virtual display (headless VMs only offer 1x), sets a plain Hush-brown desktop
# in dark mode and installs the Hush build from the shared folder.
set -euo pipefail
SHARE="/Volumes/My Shared Files/share"
TOOLS="$SHARE/tools"
pause() { perl -e "select(undef,undef,undef,$1)"; }

for t in act mouse type profile winid iconpos allow; do swiftc -O -o "/tmp/$t" "$TOOLS/$t.swift"; done
swiftc -O -parse-as-library -o /tmp/record "$TOOLS/record.swift"
swiftc -O -F /System/Library/PrivateFrameworks -framework SkyLight -o /tmp/darkmode "$TOOLS/darkmode.swift"
swiftc -O -import-objc-header "$TOOLS/vd.h" -o /tmp/vdisplay "$TOOLS/vdisplay.swift"

pkill -x vdisplay || true
(nohup /tmp/vdisplay > /tmp/vdisplay.log 2>&1 &); pause 6; cat /tmp/vdisplay.log

# A fixed clock, so the menu bar reads the same on every run.
sudo -n /usr/sbin/systemsetup -setusingnetworktime off >/dev/null 2>&1 || true
sudo -n /bin/date 121309412026 >/dev/null
defaults write com.apple.WindowManager StandardHideWidgets -bool true
defaults write com.apple.WindowManager HideDesktop -bool true
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true
defaults write -g AppleKeyboardUIMode -int 0       # no focus rings in captures
defaults -currentHost write com.apple.controlcenter ScreenMirroring -int 8
/tmp/darkmode
mkdir -p ~/Pictures ~/Applications
cp "$SHARE/wall.png" ~/Pictures/wall.png
cat > /tmp/wall.swift <<'SW'
import AppKit
let url = URL(fileURLWithPath: NSHomeDirectory() + "/Pictures/wall.png")
for screen in NSScreen.screens { try! NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:]) }
SW
swiftc -o /tmp/wall /tmp/wall.swift && /tmp/wall
killall Dock WindowManager SystemUIServer ControlCenter 2>/dev/null || true; pause 6
osascript -e "set volume output volume 0" || true
rm -rf ~/Applications/Hush.app
ditto "$SHARE/Hush.app" ~/Applications/Hush.app
xattr -cr ~/Applications/Hush.app
# macOS asks before the guest agent may record the screen. Provoke that prompt
# now and allow it, so it can't appear in a shot. (This VM only.)
for _ in 1 2; do
    /tmp/record /tmp/warmup.mov 0 0 100 100 1 >/dev/null 2>&1 & rec=$!
    pause 5; /tmp/allow || true; pause 2
    kill "$rec" 2>/dev/null || true; wait "$rec" 2>/dev/null || true
done
echo "guest ready"
