import AVFoundation
import CoreGraphics
import ScreenCaptureKit

// record <out.mov> <x> <y> <w> <h> <seconds>
// Records one region of the main display at 2x, without the cursor.
final class Delegate: NSObject, SCRecordingOutputDelegate {}

@main
struct Record {
    static func main() async throws {
        let a = CommandLine.arguments
        let url = URL(fileURLWithPath: a[1])
        let rect = CGRect(x: Double(a[2])!, y: Double(a[3])!, width: Double(a[4])!, height: Double(a[5])!)
        let seconds = Double(a[6])!

        let content = try await SCShareableContent.current
        let display = content.displays.first { $0.displayID == CGMainDisplayID() } ?? content.displays[0]
        let config = SCStreamConfiguration()
        config.sourceRect = rect
        config.width = Int(rect.width) * 2
        config.height = Int(rect.height) * 2
        config.showsCursor = false
        config.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        config.colorSpaceName = CGColorSpace.sRGB
        let stream = SCStream(filter: SCContentFilter(display: display, excludingWindows: []),
                              configuration: config, delegate: nil)
        let recording = SCRecordingOutputConfiguration()
        recording.outputURL = url
        recording.outputFileType = .mov
        recording.videoCodecType = .h264
        let delegate = Delegate()
        try stream.addRecordingOutput(SCRecordingOutput(configuration: recording, delegate: delegate))
        try await stream.startCapture()
        print("recording")
        fflush(stdout)
        try await Task.sleep(nanoseconds: UInt64(seconds * 1e9))
        try await stream.stopCapture()
        try await Task.sleep(nanoseconds: 1_000_000_000)
    }
}
