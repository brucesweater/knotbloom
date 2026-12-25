// Renders every world's music (and a burst of effects) offline and reports levels.
// Run with Tools/check-audio.sh. WAVs land in Tools/out/audio/ for anyone who wants to listen.

import Foundation
import AVFoundation

let outDir = "Tools/out/audio"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
let names = ["meadow", "lantern", "coral", "ink", "stars", "autumn", "neon", "snow", "title"]
let rate = 48000.0

func stats(_ x: [Float]) -> (peak: Float, rms: Float, nan: Int, clip: Int) {
    var peak: Float = 0, sum: Double = 0, nan = 0, clip = 0
    for v in x {
        if v.isNaN || v.isInfinite { nan += 1; continue }
        peak = max(peak, abs(v)); sum += Double(v * v)
        if abs(v) > 0.98 { clip += 1 }
    }
    return (peak, Float((sum / Double(max(1, x.count))).squareRoot()), nan, clip)
}

func write(_ l: [Float], _ r: [Float], _ name: String) {
    let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2)!
    guard let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(l.count)) else { return }
    buf.frameLength = AVAudioFrameCount(l.count)
    for i in 0..<l.count { buf.floatChannelData![0][i] = l[i]; buf.floatChannelData![1][i] = r[i] }
    if let f = try? AVAudioFile(forWriting: URL(fileURLWithPath: "\(outDir)/\(name).wav"), settings: fmt.settings) {
        try? f.write(from: buf)
    }
}

let synth = Synth.shared
for (i, n) in names.enumerated() {
    let (l, r) = synth.debugRender(seconds: 24, music: i, rate: rate)
    let s = stats(l + r)
    print(String(format: "%-8@ peak %.2f  rms %.3f  nan %d  clipped %d", n as NSString, s.peak, s.rms, s.nan, s.clip))
    write(l, r, "music-\(n)")
}

// Effects at full volume on top of the meadow music: pick, drop, a resolve ladder, plucks and a win.
var evs: [(Double, NoteEvent)] = []
let st = MusicStyle.all[0]
func f(_ d: Int) -> Double { mtof(Double(st.midi(degree: d))) }
for k in 0..<10 {
    let t = 1.0 + Double(k) * 0.25
    evs.append((t, NoteEvent(kind: .chime, freq: f(14), amp: 0.09)))
    evs.append((t + 0.05, NoteEvent(kind: .bell, freq: f(9 + k), amp: 0.2)))
    evs.append((t + 0.07, NoteEvent(kind: .pluck, freq: f(7 + k % 5), amp: 0.12)))
}
for (k, n) in [0, 4, 7, 11, 12, 16].enumerated() {
    evs.append((4.5 + Double(k) * 0.11, NoteEvent(kind: .bell, freq: mtof(Double(st.root + n + 12)), amp: 0.16)))
    evs.append((4.5 + Double(k) * 0.11, NoteEvent(kind: .pluck, freq: mtof(Double(st.root + n)), amp: 0.1)))
}
let (l, r) = synth.debugRender(seconds: 9, music: 0, rate: rate, events: evs)
let s = stats(l + r)
print(String(format: "effects  peak %.2f  rms %.3f  nan %d  clipped %d", s.peak, s.rms, s.nan, s.clip))
write(l, r, "effects-over-meadow")
