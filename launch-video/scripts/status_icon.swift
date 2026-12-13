import AppKit

// status_icon <out dir>
// Draws the menu bar icon at 16x the way AppDelegate.updateIcon does (same
// symbols, point size and canvas), so close-ups stay sharp. Offscreen only.
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let scale: CGFloat = 16
for (name, symbolName) in [("icon-playing", "waveform"), ("icon-stopped", "waveform.slash")] {
    let canvas: CGFloat = 18
    let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
        .applying(.init(paletteColors: [.white]))
    let symbol = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)!
        .withSymbolConfiguration(config)!
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(canvas * scale),
                               pixelsHigh: Int(canvas * scale), bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: canvas, height: canvas)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = symbol.size
    symbol.draw(in: NSRect(x: (canvas - s.width) / 2, y: (canvas - s.height) / 2, width: s.width, height: s.height))
    NSGraphicsContext.restoreGraphicsState()
    try rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent("\(name).png"))
}
