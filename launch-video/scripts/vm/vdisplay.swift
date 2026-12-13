import Foundation
import CoreGraphics

// Creates a 1600x1000 point @2x virtual display, makes it the main display and
// mirrors the VM's own 1x display to it, so captures come out at Retina
// resolution. Stays running.
let desc = CGVirtualDisplayDescriptor()
desc.queue = DispatchQueue.main
desc.name = "Capture"
desc.maxPixelsWide = 3200
desc.maxPixelsHigh = 2000
desc.sizeInMillimeters = CGSize(width: 369, height: 231)
desc.productID = 0x1234
desc.vendorID = 0x3456
desc.serialNum = 1
let display = CGVirtualDisplay(descriptor: desc)!
let settings = CGVirtualDisplaySettings()
settings.hiDPI = 1
settings.modes = [CGVirtualDisplayMode(width: 1600, height: 1000, refreshRate: 60)!]
guard display.apply(settings) else { print("apply failed"); exit(1) }
print("virtual display", display.displayID)
fflush(stdout)

sleep(2)
var ids = [CGDirectDisplayID](repeating: 0, count: 8)
var count: UInt32 = 0
CGGetOnlineDisplayList(8, &ids, &count)
var config: CGDisplayConfigRef?
CGBeginDisplayConfiguration(&config)
CGConfigureDisplayOrigin(config, display.displayID, 0, 0)
for id in ids.prefix(Int(count)) where id != display.displayID {
    CGConfigureDisplayMirrorOfDisplay(config, id, display.displayID)
}
print("configure:", CGCompleteDisplayConfiguration(config, .forSession).rawValue)
fflush(stdout)
dispatchMain()
