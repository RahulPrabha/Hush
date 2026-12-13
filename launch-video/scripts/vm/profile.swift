import AppKit

// profile <out.terminal>   A dark Terminal profile with large type and a bare title.
func pack(_ o: Any) -> Data {
    try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: false)
}
func rgb(_ r: Int, _ g: Int, _ b: Int) -> Data {
    pack(NSColor(srgbRed: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: 1))
}
var p: [String: Any] = [
    "name": "Capture", "type": "Window Settings", "ProfileCurrentVersion": 2.07,
    "Font": pack(NSFont.monospacedSystemFont(ofSize: 20, weight: .regular)),
    "BackgroundColor": rgb(29, 28, 34),
    "TextColor": rgb(250, 244, 236), "TextBoldColor": rgb(250, 244, 236),
    "CursorColor": rgb(224, 165, 118),
    "columnCount": 56, "rowCount": 11,
    "WindowTitle": "Terminal", "shellExitAction": 1,
]
for k in ["ShowRepresentedURLInTitle", "ShowRepresentedURLPathInTitle", "ShowActiveProcessInTitle",
          "ShowActiveProcessArgumentsInTitle", "ShowShellCommandInTitle", "ShowTTYNameInTitle",
          "ShowDimensionsInTitle", "ShowWindowSettingsNameInTitle", "ShowCommandKeyInTitle"] {
    p[k] = false
}
let data = try PropertyListSerialization.data(fromPropertyList: p, format: .xml, options: 0)
try data.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
