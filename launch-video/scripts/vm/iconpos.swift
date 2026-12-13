import AppKit
import ApplicationServices

// iconpos <bundle id>   Prints the centre (screen points) of the app's menu bar item.
func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    AXUIElementCopyAttributeValue(element, name as CFString, &value)
    return value
}
guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: CommandLine.arguments[1]).first,
      let bar = attribute(AXUIElementCreateApplication(app.processIdentifier), "AXExtrasMenuBar"),
      let item = (attribute(bar as! AXUIElement, "AXChildren") as? [AXUIElement])?.first
else { exit(1) }
var origin = CGPoint.zero, size = CGSize.zero
AXValueGetValue(attribute(item, "AXPosition") as! AXValue, .cgPoint, &origin)
AXValueGetValue(attribute(item, "AXSize") as! AXValue, .cgSize, &size)
print(Int(origin.x + size.width / 2), Int(origin.y + size.height / 2))
