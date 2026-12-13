import CoreGraphics
import Foundation
import QuartzCore

// act <script.txt>   Plays mouse actions on a clock. Times are seconds, positions are points.
//   <t> click|rclick x y
//   <t> drag x1 y1 x2 y2 duration
//   <t> move x y
// Prints "<actual t> <line>" for each action so audio can be lined up.
func post(_ type: CGEventType, _ p: CGPoint, _ button: CGMouseButton = .left) {
    CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: p, mouseButton: button)!
        .post(tap: .cghidEventTap)
}

let lines = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
    .split(separator: "\n").map(String.init).filter { !$0.hasPrefix("#") && !$0.isEmpty }
let start = CACurrentMediaTime()
for line in lines {
    let f = line.split(separator: " ").map(String.init)
    let t = Double(f[0])!
    while CACurrentMediaTime() - start < t { usleep(2000) }
    let n = f.dropFirst(2).map { Double($0)! }
    let p = CGPoint(x: n[0], y: n[1])
    print(String(format: "%.3f", CACurrentMediaTime() - start), line)
    switch f[1] {
    case "move":
        post(.mouseMoved, p)
    case "click":
        post(.mouseMoved, p); usleep(30_000); post(.leftMouseDown, p); usleep(60_000); post(.leftMouseUp, p)
    case "rclick":
        post(.mouseMoved, p); usleep(30_000); post(.rightMouseDown, p, .right); usleep(60_000); post(.rightMouseUp, p, .right)
    case "drag":
        let q = CGPoint(x: n[2], y: n[3]), duration = n[4]
        post(.mouseMoved, p); usleep(30_000); post(.leftMouseDown, p)
        let began = CACurrentMediaTime()
        var u = 0.0
        while u < 1 {
            u = min(1, (CACurrentMediaTime() - began) / duration)
            let e = u < 0.5 ? 4 * u * u * u : 1 - pow(-2 * u + 2, 3) / 2
            post(.leftMouseDragged, CGPoint(x: p.x + (q.x - p.x) * e, y: p.y + (q.y - p.y) * e))
            usleep(8_000)
        }
        post(.leftMouseUp, q)
    default:
        fatalError("unknown action \(f[1])")
    }
    fflush(stdout)
}
usleep(500_000)
