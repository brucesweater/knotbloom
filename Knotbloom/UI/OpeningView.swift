import SwiftUI
import UIKit

/// The opening: one ivory thread draws a tangle, gives way in three steps, and blooms into the mark.
/// The first launch plays the whole film (5.05 s); later launches, and Reduce Motion, only fade the mark in.
struct OpeningView: View {
    @Environment(AppModel.self) private var app
    @State private var start = Date()
    @State private var full: Bool
    @State private var cues: Task<Void, Never>?
    @State private var leaving = false
    private let frozen: Double?

    init() {
        let app = AppModel.shared
        var full = !app.openingSeen && !app.save.settings.reduceMotion && !UIAccessibility.isReduceMotionEnabled
        var frozen: Double?
        #if DEBUG
        // -opening full|short picks the version; -openingAt <seconds> holds one moment for screenshots.
        let d = UserDefaults.standard
        if let m = d.string(forKey: "opening") { full = m != "short" }
        if d.object(forKey: "openingAt") != nil { frozen = d.double(forKey: "openingAt") }
        #endif
        _full = State(initialValue: full)
        self.frozen = frozen
    }

    var body: some View {
        let chinese = app.isChinese
        TimelineView(.animation(minimumInterval: nil, paused: frozen != nil)) { ctx in
            Canvas { g, size in
                let t = frozen ?? ctx.date.timeIntervalSince(start)
                OpeningFilm.draw(full ? .full(t) : .short(t), in: g, size: size, chinese: chinese)
            }
        }
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { leave(fade: full ? 0.35 : 0.4) }
        .persistentSystemOverlays(.hidden)
        .accessibilityElement()
        .accessibilityLabel(chinese ? "结花" : "Knotbloom")
        .accessibilityAddTraits(.isButton)
        .onAppear(perform: begin)
        .onDisappear { cues?.cancel() }
    }

    /// One task runs every sound, the haptic and the handoff, each at its moment on the film's clock.
    private func begin() {
        guard cues == nil, frozen == nil else { return }
        let full = full, now = Date()
        start = now
        cues = Task { @MainActor in
            func at(_ s: Double) async -> Bool {
                let wait = s - Date().timeIntervalSince(now)
                if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
                return !Task.isCancelled
            }
            // After a trip to the background, cues already past are skipped rather than fired at once.
            func late(_ s: Double) -> Bool { Date().timeIntervalSince(now) - s > 0.3 }
            if full {
                guard await at(0.30) else { return }
                if !late(0.30) { Sound.shared.openingBreath() }
                for (k, s) in OpeningFilm.gives.enumerated() {
                    guard await at(s) else { return }
                    if !late(s) { Sound.shared.openingGive(k) }
                }
                guard await at(2.20) else { return }
                if !late(2.20) { Haptics.shared.prepareBloom() }
                guard await at(2.50) else { return }
                if !late(2.50) {
                    Sound.shared.openingBloom()
                    Haptics.shared.bloom()
                }
                guard await at(4.55) else { return }
                leave(fade: 0.5)
            } else {
                guard await at(1.25) else { return }
                leave(fade: 0.4)
            }
        }
    }

    private func leave(fade: Double) {
        guard !leaving else { return }
        leaving = true
        cues?.cancel()
        app.finishOpening(fade: fade)
    }
}

/// The film itself: a pure function of time, drawn into one Canvas. Its palette is shared with the guide.
enum OpeningFilm {
    static let ink = Color(.sRGB, red: 12 / 255, green: 11 / 255, blue: 10 / 255)
    static let ivory = Color(.sRGB, red: 238 / 255, green: 231 / 255, blue: 220 / 255)
    static let cinnabar = Color(.sRGB, red: 184 / 255, green: 52 / 255, blue: 42 / 255)
    /// When the knot gives way: 30 → 20, 20 → 10 and 10 → 0 crossings.
    static let gives = [1.632, 1.759, 1.867]

    struct Frame {
        var drawn = 1.0      // share of the thread drawn
        var tip = 0.0        // the drawing tip's opacity
        var twist = 0.0
        var scale = 1.0
        var lift = 0.0       // 0: knot centred at 0.46 H, 1: the mark at 0.40 H
        var casing = false   // dark edges that let later strands cross over earlier ones
        var bloom = 1.0      // seconds since the bloom began
        var dots = 0.0
        var word = 1.0
        var all = 1.0

        static func full(_ t: Double) -> Frame {
            var f = Frame()
            f.drawn = inOut(span(t, 0.30, 1.10))
            f.tip = t < 0.30 ? 0 : 1 - span(t, 1.00, 1.10)
            let u = inOut(span(t, 1.40, 2.40))
            f.twist = OpeningKnot.tangledTwist * (1 - u)
            let q = inOutQuint(span(t, 3.10, 3.70))
            let tension = t < 1.40 ? 1 - 0.035 * pow(span(t, 1.10, 1.40), 3) : 0.965 + 0.035 * u
            f.scale = tension * (1 - 0.58 * q)
            f.lift = q
            f.casing = t < 2.40
            f.bloom = t - 2.50
            f.dots = 1 - span(t, 3.10, 3.40)
            f.word = out(span(t, 3.45, 3.95))   // once the shrinking mark has cleared its line
            return f
        }

        static func short(_ t: Double) -> Frame {
            var f = Frame()
            f.scale = 0.42
            f.lift = 1
            f.all = out(span(t, 0.15, 0.65))
            return f
        }
    }

    static func draw(_ f: Frame, in g: GraphicsContext, size: CGSize, chinese: Bool) {
        g.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ink))
        guard f.all > 0, f.drawn > 0 else { return }
        var g = g
        g.opacity = f.all
        let w = size.width, h = size.height
        let s = min(w, h, 560), r = 0.23 * s
        let lw = min(2, max(1.25, s / 280))
        let c = CGPoint(x: w / 2, y: h * (0.46 - 0.06 * f.lift))
        let k = r * f.scale
        let pts = OpeningKnot.nodes(twist: f.twist).map { c + $0 * k }
        let n = pts.count

        if f.bloom > 0 {
            let petal = (0..<5).map { out(span(f.bloom, 0.06 * Double($0), 0.06 * Double($0) + 0.30)) }
            for i in 0..<n where petal[i / 4] > 0 {
                var tri = Path()
                tri.move(to: c)
                tri.addLine(to: pts[i])
                tri.addLine(to: pts[(i + 1) % n])
                tri.closeSubpath()
                g.fill(tri, with: .color(cinnabar.opacity(petal[i / 4] * OpeningKnot.facetAlpha[i])))
            }
            // The facet lines are for the big flower; they would only clutter the small mark.
            for i in 0..<n where petal[i / 4] > 0 && f.lift < 1 {
                var spoke = Path()
                spoke.move(to: c + (pts[i] - c) * 0.1)
                spoke.addLine(to: pts[i])
                g.stroke(spoke, with: .color(ivory.opacity(0.35 * petal[i / 4] * (1 - f.lift))), lineWidth: 0.5)
            }
        }

        // The thread, segment by segment in order, so later strands pass over earlier ones.
        let lengths = (0..<n).map { pts[$0].distance(to: pts[($0 + 1) % n]) }
        var left = CGFloat(f.drawn) * lengths.reduce(0, +)
        var lead = pts[0], reached = 1
        let casing = StrokeStyle(lineWidth: 4.5 * lw, lineCap: .butt)
        let thread = StrokeStyle(lineWidth: lw * (0.6 + 0.4 * (1 - f.lift)), lineCap: .round)
        for i in 0..<n where left > 0 {
            let a = pts[i], b = pts[(i + 1) % n], len = lengths[i]
            let part = min(1, left / len)
            lead = a.lerp(b, part)
            left -= len
            if part >= 1 { reached += 1 }
            if f.casing {
                // Trimmed at the dots so a strand never nicks the one it follows on from.
                let trim = min(0.45, 6.5 * lw / len)
                let end = part < 1 ? part : (i == n - 1 ? 1 - trim : 1)
                if end > trim {
                    var p = Path()
                    p.move(to: a.lerp(b, trim))
                    p.addLine(to: a.lerp(b, end))
                    g.stroke(p, with: .color(ink), style: casing)
                }
            }
            var p = Path()
            p.move(to: a)
            p.addLine(to: lead)
            g.stroke(p, with: .color(ivory), style: thread)
        }

        if f.dots > 0 {
            let d = 2.4 * lw
            var dots = Path()
            for i in 0..<min(reached, n) {
                dots.addEllipse(in: CGRect(x: pts[i].x - d / 2, y: pts[i].y - d / 2, width: d, height: d))
            }
            g.fill(dots, with: .color(ivory.opacity(f.dots)))
        }
        if f.tip > 0 && f.drawn > 0 {
            let d = 3.2 * lw
            g.fill(Path(ellipseIn: CGRect(x: lead.x - d / 2, y: lead.y - d / 2, width: d, height: d)),
                   with: .color(ivory.opacity(f.tip)))
        }

        if f.word > 0 {
            let fs = (chinese ? 0.09 : 0.07) * s
            let em = chinese ? 0.60 - 0.20 * f.word : 0.36 - 0.24 * f.word
            let font = chinese
                ? Font((UIFont(name: "PingFangSC-Light", size: fs) ?? .systemFont(ofSize: fs, weight: .light)) as CTFont)
                : .display(fs, .regular)
            let text = g.resolve(Text(chinese ? "结花" : "Knotbloom").font(font).tracking(em * fs).foregroundStyle(ivory))
            var tg = g
            tg.opacity = f.all * f.word
            // Tracking also pads the last glyph, so the ink sits left of the anchor by half of it.
            tg.draw(text, at: CGPoint(x: w / 2 + em * fs / 2, y: h * 0.40 + 0.42 * r + 0.07 * s + 0.55 * fs), anchor: .center)
        }
    }

    private static func span(_ t: Double, _ a: Double, _ b: Double) -> Double { max(0, min(1, (t - a) / (b - a))) }
    private static func out(_ x: Double) -> Double { 1 - pow(1 - x, 3) }
    private static func inOut(_ x: Double) -> Double { x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2 }
    private static func inOutQuint(_ x: Double) -> Double { x < 0.5 ? 16 * pow(x, 5) : 1 - pow(-2 * x + 2, 5) / 2 }
}
