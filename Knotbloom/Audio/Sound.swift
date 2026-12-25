import UIKit
import AVFoundation

/// Game-facing sound effects, tuned to the current world's scale so they harmonise with the music.
final class Sound {
    static let shared = Sound()

    private let synth = Synth.shared
    private var style = MusicStyle.all[8]
    private var styleIndex = -1         // no music until the first screen after the opening
    private var ladder = 0
    var enabled = false

    private init() {
        // Another app's audio (a podcast, the player's own music) starts or stops: the soundtrack
        // steps aside while it plays, as Apple asks of games; the effects stay.
        NotificationCenter.default.addObserver(forName: AVAudioSession.silenceSecondaryAudioHintNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            guard let self, self.enabled else { return }
            self.synth.setMusic(self.musicIndex)
        }
    }

    /// The style to play now: none while the music slider is at zero or another app is playing audio.
    private var musicIndex: Int {
        if synth.musicGain < 0.01 { return -1 }
        #if os(iOS)
        if AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint { return -1 }
        #endif
        return styleIndex
    }

    func apply(enabled on: Bool, music: Double, effects: Double) {
        enabled = on
        synth.musicGain = Float(music)
        synth.sfxGain = Float(effects)
        if on {
            synth.start()
            synth.setMusic(musicIndex)
        } else {
            synth.setMusic(-1)
            synth.stop()
        }
    }

    /// 0…7 for worlds, 8 for the menus.
    func music(_ index: Int) {
        styleIndex = index
        style = MusicStyle.all[max(0, min(MusicStyle.all.count - 1, index))]
        if enabled { synth.setMusic(musicIndex) }
    }

    func resumeIfNeeded() {
        guard enabled else { return }
        synth.start()
        synth.setMusic(musicIndex)
    }

    private func note(_ degree: Int, octave: Int = 1) -> Double {
        mtof(Double(style.midi(degree: degree + style.scale.count * octave)))
    }

    func newPuzzle() { ladder = 0 }

    func pick() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .chime, freq: note(9, octave: 1), amp: 0.09))
    }

    func drop() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .pluck, freq: note(2, octave: 0), amp: 0.16, pan: -0.1))
    }

    func resolved(remaining: Int) {
        guard enabled else { return }
        ladder += 1
        let d = 4 + (ladder % 10)
        synth.play(NoteEvent(kind: .bell, freq: note(d), amp: 0.2, pan: Float(ladder % 3) * 0.3 - 0.3))
    }

    func tangled() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .pluck, freq: note(0, octave: -1), amp: 0.08))
    }

    /// A released thread rings at a pitch that depends on its length.
    func pluck(length: CGFloat) {
        guard enabled else { return }
        let k = max(0, min(1, (length - 40) / 360))
        let d = Int((1 - k) * 9) + 2
        synth.play(NoteEvent(kind: .pluck, freq: note(d), amp: 0.12, pan: Float.random(in: -0.4...0.4)))
    }

    func win() {
        guard enabled else { return }
        let chord = style.chords[0]
        for (k, n) in (chord + [chord[0] + 12, chord[1] + 12]).enumerated() {
            let f = mtof(Double(style.root + n + 12))
            synth.play(NoteEvent(kind: .bell, freq: f, amp: 0.16, pan: Float(k % 3) * 0.35 - 0.35, delay: Double(k) * 0.11))
            synth.play(NoteEvent(kind: .pluck, freq: f / 2, amp: 0.1, delay: Double(k) * 0.11 + 0.02))
        }
        for k in 0..<6 {
            synth.play(NoteEvent(kind: .chime, freq: note(10 + k, octave: 1), amp: 0.05,
                                 pan: Float.random(in: -0.7...0.7), delay: 1.0 + Double(k) * 0.16))
        }
    }

    func tap() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .chime, freq: note(7, octave: 1), amp: 0.06))
    }

    // The opening film, in the menu key: a breath under the drawing, the knot giving way in three
    // rising notes, then the bloom.
    func openingBreath() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .soft, freq: note(0, octave: -1), amp: 0.035, dur: 1.1))
    }

    func openingGive(_ step: Int) {
        guard enabled, (0..<3).contains(step) else { return }
        synth.play(NoteEvent(kind: .pluck, freq: note([4, 6, 9][step]), amp: [0.10, 0.11, 0.12][step],
                             pan: [-0.25, 0, 0.25][step]))
    }

    func openingBloom() {
        guard enabled else { return }
        let root = Double(MusicStyle.all[8].root)
        synth.play(NoteEvent(kind: .bell, freq: mtof(root + 24), amp: 0.13))
        synth.play(NoteEvent(kind: .bell, freq: mtof(root + 31), amp: 0.08, delay: 0.04))
    }

    func whoosh() {
        guard enabled else { return }
        synth.play(NoteEvent(kind: .soft, freq: note(0, octave: 0), amp: 0.06, dur: 0.3))
    }
}

/// Soft haptics. Off when the player turns them off.
final class Haptics {
    static let shared = Haptics()
    var enabled = true
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private let note = UINotificationFeedbackGenerator()
    private let select = UISelectionFeedbackGenerator()

    func pick() { guard enabled else { return }; soft.impactOccurred(intensity: 0.7); soft.prepare() }
    func drop() { guard enabled else { return }; soft.impactOccurred(intensity: 0.45) }
    func resolve() { guard enabled else { return }; light.impactOccurred(intensity: 0.6); light.prepare() }
    func tangle() { guard enabled else { return }; rigid.impactOccurred(intensity: 0.25) }
    func win() { guard enabled else { return }; note.notificationOccurred(.success) }
    func tap() { guard enabled else { return }; select.selectionChanged() }
    func prepareBloom() { guard enabled else { return }; soft.prepare() }
    func bloom() { guard enabled else { return }; soft.impactOccurred(intensity: 0.5) }
}
