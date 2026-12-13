import CoreGraphics
import Foundation

// mouse move|click|rclick X Y   (screen points)
let a = CommandLine.arguments
let p = CGPoint(x: Double(a[2])!, y: Double(a[3])!)
func post(_ type: CGEventType, _ button: CGMouseButton = .left) {
    CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: p, mouseButton: button)!
        .post(tap: .cghidEventTap)
    usleep(60_000)
}
switch a[1] {
case "move": post(.mouseMoved)
case "click": post(.mouseMoved); post(.leftMouseDown); post(.leftMouseUp)
case "rclick": post(.mouseMoved); post(.rightMouseDown, .right); post(.rightMouseUp, .right)
default: exit(2)
}
