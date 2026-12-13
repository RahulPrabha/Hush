// Switches the capture VM to dark appearance, live, without a permission prompt.
// Build: swiftc -F /System/Library/PrivateFrameworks -framework SkyLight
@_silgen_name("SLSSetAppearanceThemeLegacy") func SLSSetAppearanceThemeLegacy(_ dark: Bool)
SLSSetAppearanceThemeLegacy(true)
