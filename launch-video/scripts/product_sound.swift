import AVFoundation

// product_sound <keyframes.json> <out.wav>
// Plays Hush's own NoiseGenerator offline, following a timeline of what the app
// is doing at each moment in the video. Compiled together with
// Hush/Hush/NoiseGenerator.swift, so this is the sound the app makes. The gain
// and fade arithmetic mirrors the render callback in AudioEngine.swift.

struct Key: Decodable {
    var t: Double
    var playing: Bool
    var sound: String   // "Brown" or "Speech Blocker"
    var cutoff: Float
    var volume: Float
}
struct Timeline: Decodable { var duration: Double; var keys: [Key] }

@main
struct ProductSound {
    static func main() throws {
        let args = CommandLine.arguments
        let timeline = try JSONDecoder().decode(Timeline.self, from: Data(contentsOf: URL(fileURLWithPath: args[1])))
        let rate = 48_000.0
        let generators = [NoiseGenerator(), NoiseGenerator()]   // left, right
        generators.forEach { $0.sampleRate = Float(rate) }

        let format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2)!
        let frames = AVAudioFrameCount(timeline.duration * rate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames

        var index = 0
        var type = NoiseType.brown
        var cutoff: Float = 500
        var volume: Float = 0.5
        var playing = false
        var fade: Float = 0
        let fadeSpeed: Float = 0.0005
        for frame in 0..<Int(frames) {
            let t = Double(frame) / rate
            while index < timeline.keys.count && timeline.keys[index].t <= t {
                let key = timeline.keys[index]
                let next = NoiseType(rawValue: key.sound)!
                if next != type { type = next; generators.forEach { $0.reset() } }
                if key.cutoff != cutoff { cutoff = key.cutoff; generators.forEach { $0.brownCutoff = cutoff } }
                if key.playing && !playing && fade == 0 { generators.forEach { $0.reset() } }
                playing = key.playing
                volume = key.volume
                index += 1
            }
            fade = playing ? min(1, fade + fadeSpeed) : max(0, fade - fadeSpeed)
            for channel in 0..<2 {
                // Generators always run while audible, so a fade-out has something to fade.
                let sample = fade > 0 ? generators[channel].generateSample(type: type) : 0
                buffer.floatChannelData![channel][frame] = sample * volume * fade
            }
        }
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: rate, AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 24, AVLinearPCMIsFloatKey: false,
        ]
        let file = try AVAudioFile(forWriting: URL(fileURLWithPath: args[2]), settings: settings)
        try file.write(from: buffer)
    }
}
