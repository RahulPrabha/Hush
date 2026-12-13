import CoreGraphics
import Foundation

// type "<text>"   Types the text into the front app, then presses Return.
func key(_ code: CGKeyCode, _ text: String? = nil) {
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)!
        if let text {
            let u = Array(text.utf16)
            e.keyboardSetUnicodeString(stringLength: u.count, unicodeString: u)
        }
        e.post(tap: .cghidEventTap)
        usleep(8_000)
    }
}
for (i, c) in CommandLine.arguments[1].enumerated() {
    key(0, String(c))
    usleep(useconds_t([38_000, 52_000, 30_000, 46_000][i % 4]))
}
usleep(220_000)
key(36)
