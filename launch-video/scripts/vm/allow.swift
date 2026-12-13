import AppKit
import ApplicationServices

// allow   Presses "Allow" on the screen-recording consent prompt that macOS shows
// the VM's guest agent. Only ever run inside the throwaway capture VM.
func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    AXUIElementCopyAttributeValue(element, name as CFString, &value)
    return value
}
func find(_ element: AXUIElement, depth: Int) -> AXUIElement? {
    if attribute(element, "AXRole") as? String == "AXButton",
       attribute(element, "AXTitle") as? String == "Allow" { return element }
    guard depth < 8, let children = attribute(element, "AXChildren") as? [AXUIElement] else { return nil }
    return children.lazy.compactMap { find($0, depth: depth + 1) }.first
}
for app in NSWorkspace.shared.runningApplications {
    let root = AXUIElementCreateApplication(app.processIdentifier)
    AXUIElementSetMessagingTimeout(root, 1)
    for window in attribute(root, "AXWindows") as? [AXUIElement] ?? [] {
        if let button = find(window, depth: 0) {
            AXUIElementPerformAction(button, "AXPress" as CFString)
            print("allowed (\(app.localizedName ?? "?"))")
            exit(0)
        }
    }
}
print("no prompt")
