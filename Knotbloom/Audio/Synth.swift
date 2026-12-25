import AVFoundation
import os

enum VoiceKind: UInt8 {
    case bell, musicBox, ep, soft, flute, pluck, pad, bass, kick, snare, hat, chime
}

struct NoteEvent {
    var kind: VoiceKind
    var freq: Double
    var amp: Float
    var pan: Float = 0
    var dur: Double = 0
    var delay: Double = 0
    var music = false
}

/// Generative music for one world. Kept in a static table so the audio thread only ever reads it.
struct MusicStyle {
    let bpm: Double
    let root: Int
    let scale: [Int]
    let chords: [[Int]]
    let barsPerChord: Int
    let melody: VoiceKind
    let melodyOctave: Int
    let density: Double
    let padLevel: Float
    let melodyLevel: Float
    let bassLevel: Float
    let comp: Bool       // chords played as electric piano stabs instead of pads
    let drums: Bool
    let swing: Double

    static let all: [MusicStyle] = [
        // 0 Dawn Meadow — music box over warm pads
        MusicStyle(bpm: 76, root: 62, scale: [0, 2, 4, 7, 9], chords: [[0, 4, 7, 11], [7, 11, 14, 18], [9, 12, 16, 19], [5, 9, 12, 16]],
                   barsPerChord: 2, melody: .bell, melodyOctave: 1, density: 0.42, padLevel: 0.15, melodyLevel: 0.2, bassLevel: 0.16,
                   comp: false, drums: false, swing: 0),
        // 1 Lantern Town — plucked strings, open fifths
        MusicStyle(bpm: 68, root: 62, scale: [0, 2, 4, 7, 9], chords: [[0, 7, 14], [9, 16, 21], [5, 12, 19], [7, 14, 19]],
                   barsPerChord: 2, melody: .pluck, melodyOctave: 1, density: 0.4, padLevel: 0.12, melodyLevel: 0.44, bassLevel: 0.16,
                   comp: false, drums: false, swing: 0),
        // 2 Coral Deep — slow, wide, Lydian
        MusicStyle(bpm: 58, root: 63, scale: [0, 2, 4, 6, 7, 11], chords: [[0, 4, 7, 11, 14], [2, 6, 9, 13]],
                   barsPerChord: 4, melody: .soft, melodyOctave: 1, density: 0.26, padLevel: 0.19, melodyLevel: 0.17, bassLevel: 0.14,
                   comp: false, drums: false, swing: 0),
        // 3 Ink Mountains — a lone flute over a drone
        MusicStyle(bpm: 54, root: 57, scale: [0, 3, 5, 7, 10], chords: [[0, 7, 12], [0, 7, 10], [5, 12, 15], [3, 10, 15]],
                   barsPerChord: 4, melody: .flute, melodyOctave: 1, density: 0.22, padLevel: 0.13, melodyLevel: 0.2, bassLevel: 0.12,
                   comp: false, drums: false, swing: 0),
        // 4 Starlight — high bells, lush maj9 pads
        MusicStyle(bpm: 52, root: 60, scale: [0, 2, 4, 7, 9], chords: [[0, 4, 7, 11, 14], [9, 12, 16, 19], [5, 9, 12, 16, 19], [7, 11, 14, 18]],
                   barsPerChord: 4, melody: .bell, melodyOctave: 2, density: 0.32, padLevel: 0.18, melodyLevel: 0.16, bassLevel: 0.13,
                   comp: false, drums: false, swing: 0),
        // 5 Autumn Wood — warm guitar-ish plucks, Dorian
        MusicStyle(bpm: 70, root: 53, scale: [0, 2, 3, 7, 9], chords: [[0, 3, 7, 10], [5, 9, 12, 15], [3, 7, 10, 14], [7, 10, 14, 17]],
                   barsPerChord: 2, melody: .pluck, melodyOctave: 2, density: 0.4, padLevel: 0.15, melodyLevel: 0.42, bassLevel: 0.18,
                   comp: false, drums: false, swing: 0),
        // 6 Neon Rain — lo-fi: electric piano, soft drums, swing
        MusicStyle(bpm: 78, root: 56, scale: [0, 2, 3, 5, 7, 10], chords: [[2, 5, 9, 12], [7, 11, 14, 17], [0, 4, 7, 11], [9, 12, 16, 19]],
                   barsPerChord: 1, melody: .ep, melodyOctave: 1, density: 0.24, padLevel: 0.07, melodyLevel: 0.2, bassLevel: 0.2,
                   comp: true, drums: true, swing: 0.14),
        // 7 Snow Cabin — music box by the fire
        MusicStyle(bpm: 62, root: 64, scale: [0, 2, 4, 7, 9], chords: [[0, 4, 7, 11], [9, 12, 16], [5, 9, 12, 16], [7, 11, 14]],
                   barsPerChord: 2, melody: .musicBox, melodyOctave: 1, density: 0.45, padLevel: 0.15, melodyLevel: 0.2, bassLevel: 0.14,
                   comp: false, drums: false, swing: 0),
        // 8 Title / home
        MusicStyle(bpm: 64, root: 60, scale: [0, 2, 4, 7, 9], chords: [[0, 4, 7, 11, 14], [5, 9, 12, 16], [9, 12, 16, 19], [7, 11, 14, 17]],
                   barsPerChord: 2, melody: .bell, melodyOctave: 1, density: 0.3, padLevel: 0.15, melodyLevel: 0.17, bassLevel: 0.13,
                   comp: false, drums: false, swing: 0),
    ]

    func midi(degree d: Int) -> Int {
        let n = scale.count
        let oct = Int(floor(Double(d) / Double(n)))
        let idx = ((d % n) + n) % n
        return root + 12 * oct + scale[idx]
    }
}

@inline(__always) func mtof(_ m: Double) -> Double { 440 * pow(2, (m - 69) / 12) }

/// A tiny real-time synthesizer. All audio-thread state lives in pre-allocated buffers.
final class Synth {
    static let shared = Synth()

    private struct Voice {
        var active = false
        var kind: VoiceKind = .bell
        var freq = 440.0
        var amp: Float = 0
        var pan: Float = 0
        var t = 0.0
        var dur = 0.0
        var p1 = 0.0, p2 = 0.0, p3 = 0.0, p4 = 0.0
        var lp: Float = 0
        var music = false
        var ksLen = 0
        var ksPos = 0
    }

    private let engine = AVAudioEngine()
    private var source: AVAudioSourceNode?
    private let reverb = AVAudioUnitReverb()
    private var sampleRate = 44100.0

    private static let maxVoices = 40
    private static let ksSize = 4096
    private static let queueSize = 128
    private let voices = UnsafeMutablePointer<Voice>.allocate(capacity: maxVoices)
    private let ks = UnsafeMutablePointer<Float>.allocate(capacity: maxVoices * ksSize)
    private let queue = UnsafeMutablePointer<NoteEvent>.allocate(capacity: queueSize)
    private var qHead = 0, qTail = 0
    private let lock = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
    private var noise: UInt32 = 0x12345678

    // Sequencer state (audio thread)
    private var styleIndex = -1
    private var requestedStyle = -1
    private var stepSamples = 0.0
    private var counter = 0.0
    private var step = 0
    private var bar = 0
    private var chord = 0
    private var degree = 7
    private var seqRand: UInt32 = 0x9E3779B9

    var musicGain: Float = 0.7
    var sfxGain: Float = 0.8
    private(set) var running = false
    /// Sound is switched on; the engine is restarted after the system stops it.
    private var wanted = false

    private init() {
        voices.initialize(repeating: Voice(), count: Self.maxVoices)
        ks.initialize(repeating: 0, count: Self.maxVoices * Self.ksSize)
        queue.initialize(repeating: NoteEvent(kind: .bell, freq: 440, amp: 0), count: Self.queueSize)
        lock.initialize(to: os_unfair_lock())
        _ = MusicStyle.all.count
        // The system stops the engine on a route or hardware change and on an interruption
        // (a call, Siri, an alarm); start it again once that is over.
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            guard let self, self.wanted else { return }
            self.running = false
            self.start()
        }
        #if os(iOS)
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            guard let self, self.wanted,
                  let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: raw) == .ended else { return }
            self.running = false
            self.start()
        }
        #endif
    }

    func start() {
        wanted = true
        if running && engine.isRunning { return }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif
        if source == nil {
            // The node keeps this rate for good; the mixer resamples if the hardware rate changes.
            let hw = engine.outputNode.outputFormat(forBus: 0)
            sampleRate = hw.sampleRate > 0 ? hw.sampleRate : 44100
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }
            let src = AVAudioSourceNode(format: format) { [unowned self] _, _, frames, abl -> OSStatus in
                self.render(Int(frames), abl)
                return noErr
            }
            source = src
            engine.attach(src)
            engine.attach(reverb)
            reverb.loadFactoryPreset(.largeHall2)
            reverb.wetDryMix = 32
            engine.connect(src, to: reverb, format: format)
            engine.connect(reverb, to: engine.mainMixerNode, format: format)
        }
        engine.prepare()
        do {
            try engine.start()
            running = true
        } catch {
            running = false
        }
    }

    func stop() {
        wanted = false
        guard running else { return }
        engine.pause()
        running = false
    }

    func play(_ e: NoteEvent) {
        guard running else { return }
        os_unfair_lock_lock(lock)
        let next = (qTail + 1) % Self.queueSize
        if next != qHead {
            queue[qTail] = e
            qTail = next
        }
        os_unfair_lock_unlock(lock)
    }

    /// -1 silences the generative music.
    func setMusic(_ index: Int) {
        os_unfair_lock_lock(lock)
        requestedStyle = index
        os_unfair_lock_unlock(lock)
    }

    #if DEBUG
    /// Renders offline, without audio hardware, so Tools/audio can check levels.
    func debugRender(seconds: Double, music: Int, rate: Double = 48000,
                     events: [(Double, NoteEvent)] = []) -> (left: [Float], right: [Float]) {
        sampleRate = rate
        requestedStyle = music
        styleIndex = -2
        running = true
        let frames = 512
        let fmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2)!
        let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(frames))!
        buf.frameLength = AVAudioFrameCount(frames)
        var L: [Float] = [], R: [Float] = []
        var t = 0.0
        var next = 0
        let evs = events.sorted { $0.0 < $1.0 }
        while t < seconds {
            while next < evs.count && evs[next].0 <= t { play(evs[next].1); next += 1 }
            render(frames, buf.mutableAudioBufferList)
            L += UnsafeBufferPointer(start: buf.floatChannelData![0], count: frames)
            R += UnsafeBufferPointer(start: buf.floatChannelData![1], count: frames)
            t += Double(frames) / rate
        }
        running = false
        for i in 0..<Self.maxVoices { voices[i].active = false }
        return (L, R)
    }
    #endif

    // MARK: Audio thread

    @inline(__always) private func rand() -> Float {
        noise ^= noise << 13; noise ^= noise >> 17; noise ^= noise << 5
        return Float(noise) / Float(UInt32.max) * 2 - 1
    }

    @inline(__always) private func seqUnit() -> Double {
        seqRand ^= seqRand << 13; seqRand ^= seqRand >> 17; seqRand ^= seqRand << 5
        return Double(seqRand) / Double(UInt32.max)
    }

    private func startVoice(_ e: NoteEvent) {
        var slot = -1
        var oldest = -1.0
        for i in 0..<Self.maxVoices {
            if !voices[i].active { slot = i; break }
            if voices[i].t > oldest && voices[i].kind != .pad { oldest = voices[i].t; slot = i }
        }
        guard slot >= 0 else { return }
        var v = Voice()
        v.active = true
        v.kind = e.kind
        v.freq = e.freq
        v.amp = e.amp
        v.pan = e.pan
        v.dur = e.dur
        v.t = -e.delay
        v.music = e.music
        if e.kind == .pluck {
            let len = max(8, min(Self.ksSize - 1, Int(sampleRate / e.freq)))
            v.ksLen = len
            let base = slot * Self.ksSize
            var prev: Float = 0
            for k in 0..<len {
                let x = rand()
                prev = prev + 0.55 * (x - prev)
                ks[base + k] = prev
            }
        }
        voices[slot] = v
    }

    private func render(_ frames: Int, _ abl: UnsafeMutablePointer<AudioBufferList>) {
        let buffers = UnsafeMutableAudioBufferListPointer(abl)
        guard buffers.count >= 2,
              let L = buffers[0].mData?.assumingMemoryBound(to: Float.self),
              let R = buffers[1].mData?.assumingMemoryBound(to: Float.self) else { return }

        if os_unfair_lock_trylock(lock) {
            while qHead != qTail {
                startVoice(queue[qHead])
                qHead = (qHead + 1) % Self.queueSize
            }
            if requestedStyle != styleIndex {
                if styleIndex < 0 || requestedStyle < 0 || step % 8 == 0 {
                    styleIndex = requestedStyle
                    step = 0; bar = 0; counter = 0; chord = -1
                }
            }
            os_unfair_lock_unlock(lock)
        }

        let dt = 1 / sampleRate
        let mg = musicGain, sg = sfxGain
        for f in 0..<frames {
            if styleIndex >= 0 { sequencerTick() }
            var l: Float = 0, r: Float = 0
            for i in 0..<Self.maxVoices where voices[i].active {
                let s = voiceSample(i, dt) * (voices[i].music ? mg : sg)
                let pan = voices[i].pan
                l += s * (1 - max(0, pan))
                r += s * (1 + min(0, pan))
            }
            L[f] = tanhf(l * 1.5)
            R[f] = tanhf(r * 1.5)
        }
    }

    private func sequencerTick() {
        if counter <= 0 {
            let st = MusicStyle.all[styleIndex]
            let eighth = 60 / st.bpm / 2 * sampleRate
            let sw = st.swing
            counter += (step % 2 == 0 ? eighth * (1 + sw) : eighth * (1 - sw))
            onStep(st)
            step += 1
            if step % 8 == 0 { bar += 1 }
        }
        counter -= 1
    }

    private func onStep(_ st: MusicStyle) {
        let s = step % 8
        let beat = 60 / st.bpm
        if s == 0 {
            if bar % st.barsPerChord == 0 || chord < 0 {
                chord = (chord + 1) % st.chords.count
                let notes = st.chords[chord]
                let hold = beat * 4 * Double(st.barsPerChord)
                if !st.comp {
                    for (k, n) in notes.enumerated() {
                        startVoice(NoteEvent(kind: .pad, freq: mtof(Double(st.root + n - 12)), amp: st.padLevel / Float(notes.count) * 2.2,
                                             pan: Float(k % 2 == 0 ? -0.3 : 0.3), dur: max(0.5, hold - 1.4), music: true))
                    }
                }
                startVoice(NoteEvent(kind: .bass, freq: mtof(Double(st.root + notes[0] - 24)), amp: st.bassLevel, music: true))
            }
            if st.comp {
                let notes = st.chords[max(0, chord)]
                for (k, n) in notes.enumerated() {
                    startVoice(NoteEvent(kind: .ep, freq: mtof(Double(st.root + n)), amp: 0.07, pan: Float(k) * 0.15 - 0.2,
                                         delay: Double(k) * 0.012, music: true))
                }
            }
        }
        if st.comp && s == 5 {
            let notes = st.chords[max(0, chord)]
            for n in notes.prefix(3) {
                startVoice(NoteEvent(kind: .ep, freq: mtof(Double(st.root + n)), amp: 0.05, music: true))
            }
        }
        if st.drums {
            if s == 0 || s == 3 { startVoice(NoteEvent(kind: .kick, freq: 50, amp: 0.32, music: true)) }
            if s == 2 || s == 6 { startVoice(NoteEvent(kind: .snare, freq: 190, amp: 0.13, music: true)) }
            startVoice(NoteEvent(kind: .hat, freq: 0, amp: s % 2 == 0 ? 0.05 : 0.035, pan: 0.2, music: true))
        }
        // Melody: a gentle random walk on the scale, with phrases that breathe.
        let onBeat = s % 2 == 0
        let p = st.density * (onBeat ? 1.25 : 0.65) * (bar % 4 == 3 && s > 3 ? 0.3 : 1)
        if seqUnit() < p {
            let moves = [-2, -1, -1, 0, 1, 1, 2, 3, -3]
            degree += moves[Int(seqUnit() * Double(moves.count)) % moves.count]
            let lo = st.scale.count * st.melodyOctave, hi = lo + st.scale.count * 2
            if degree < lo { degree = lo + 1 }
            if degree > hi { degree = hi - 2 }
            let m = st.midi(degree: degree)
            let flute = st.melody == .flute || st.melody == .soft
            startVoice(NoteEvent(kind: st.melody, freq: mtof(Double(m)), amp: st.melodyLevel * Float(0.7 + 0.3 * seqUnit()),
                                 pan: Float(seqUnit() * 0.8 - 0.4), dur: flute ? beat * (onBeat ? 1.5 : 0.8) : 0, music: true))
        }
        if seqUnit() < 0.035 {
            let m = st.midi(degree: st.scale.count * (st.melodyOctave + 2) + Int(seqUnit() * 4))
            startVoice(NoteEvent(kind: .chime, freq: mtof(Double(m)), amp: 0.05, pan: Float(seqUnit() * 1.2 - 0.6), music: true))
        }
    }

    @inline(__always) private func voiceSample(_ i: Int, _ dt: Double) -> Float {
        var v = voices[i]
        defer { voices[i] = v }
        if v.t < 0 { v.t += dt; return 0 }
        let t = v.t
        v.t += dt
        let twoPi = 2 * Double.pi
        var out: Float = 0
        switch v.kind {
        case .bell, .musicBox, .chime:
            let ratio = v.kind == .musicBox ? 4.0 : 3.5
            let decay = v.kind == .chime ? 0.5 : (v.kind == .musicBox ? 0.9 : 1.4)
            let index = (v.kind == .musicBox ? 1.2 : 1.8) * exp(-t * 4)
            v.p2 += v.freq * ratio * dt
            v.p1 += v.freq * dt
            let env = min(1, t / 0.003) * exp(-t / decay)
            out = Float(sin(twoPi * v.p1 + index * sin(twoPi * v.p2)) * env)
            if t > decay * 6 { v.active = false }
        case .ep:
            let index = 1.6 * exp(-t * 3)
            v.p2 += v.freq * dt
            v.p1 += v.freq * dt
            let env = min(1, t / 0.004) * exp(-t / 1.1)
            out = Float(sin(twoPi * v.p1 + index * sin(twoPi * v.p2)) * env)
            if t > 5 { v.active = false }
        case .soft, .flute:
            let vib = v.kind == .flute ? 1 + 0.004 * sin(twoPi * 5.2 * t) * min(1, t * 2) : 1
            v.p1 += v.freq * vib * dt
            v.p2 += v.freq * 2 * vib * dt
            let att = v.kind == .flute ? 0.09 : 0.04
            var env = min(1, t / att)
            if t > att + v.dur { env *= max(0, 1 - (t - att - v.dur) / 0.6) }
            env *= exp(-t / (v.kind == .flute ? 6 : 2.5))
            let breath = v.kind == .flute ? Double(rand()) * 0.04 * env : 0
            out = Float((sin(twoPi * v.p1) + 0.22 * sin(twoPi * v.p2)) * env + breath)
            if t > att + v.dur + 0.6 { v.active = false }
        case .pluck:
            let base = i * Self.ksSize
            let a = ks[base + v.ksPos]
            let nextPos = (v.ksPos + 1) % v.ksLen
            let b = ks[base + nextPos]
            let damp: Float = v.freq < 200 ? 0.4985 : 0.4975
            ks[base + v.ksPos] = (a + b) * damp
            v.ksPos = nextPos
            out = a * 1.4
            if t > 3.5 { v.active = false }
        case .pad:
            v.p1 += v.freq * dt
            v.p2 += v.freq * 1.004 * dt
            v.p3 += v.freq * 0.996 * dt
            v.p4 += v.freq * 2.002 * dt
            let att = 1.6, rel = 2.6
            var env = min(1, t / att)
            if t > att + v.dur { env *= max(0, 1 - (t - att - v.dur) / rel) }
            let s = sin(twoPi * v.p1) + sin(twoPi * v.p2) * 0.8 + sin(twoPi * v.p3) * 0.8 + sin(twoPi * v.p4) * 0.18
            out = Float(s * 0.33 * env)
            if t > att + v.dur + rel { v.active = false }
        case .bass:
            v.p1 += v.freq * dt
            let env = min(1, t / 0.015) * exp(-t / 1.6)
            out = Float((sin(twoPi * v.p1) + 0.18 * sin(2 * twoPi * v.p1)) * env)
            if t > 5 { v.active = false }
        case .kick:
            let f = 45 + 75 * exp(-t * 30)
            v.p1 += f * dt
            out = Float(sin(twoPi * v.p1) * exp(-t / 0.16))
            if t > 0.6 { v.active = false }
        case .snare:
            let n = rand()
            v.lp += 0.25 * (n - v.lp)
            let hp = n - v.lp
            v.p1 += 190 * dt
            out = hp * Float(exp(-t / 0.08)) * 0.8 + Float(sin(twoPi * v.p1) * exp(-t / 0.04)) * 0.3
            if t > 0.4 { v.active = false }
        case .hat:
            let n = rand()
            v.lp += 0.6 * (n - v.lp)
            out = (n - v.lp) * Float(exp(-t / 0.022))
            if t > 0.15 { v.active = false }
        }
        return out * v.amp
    }
}
