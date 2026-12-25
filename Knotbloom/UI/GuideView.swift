import SwiftUI

/// The beginner guide, shown once after the first opening and again from Settings.
/// Three short steps in the opening's ink and ivory: untangle one real knot, watch it bloom,
/// then meet the tools.
struct GuideView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @State private var step = 0
    @State private var engine = GuideKnot.makeEngine()
    @State private var clock = FrameClock()
    @State private var freedAt: [CGPoint] = []
    /// Clears when the drag ends or the system cancels it (onEnded is not called on cancel).
    @GestureState private var touching = false

    private var reduceMotion: Bool { systemReduceMotion || app.save.settings.reduceMotion }
    private let ivory = OpeningFilm.ivory

    var body: some View {
        GeometryReader { geo in
            let width = min(geo.size.width, 520)
            let side = max(170, min(width - 48, geo.size.height - 300, 400))
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 4)
                stage(side: side)
                copy.padding(.top, 22)
                Spacer(minLength: 12)
                actions.padding(.bottom, 18)
            }
            .padding(.horizontal, 24)
            .frame(width: width)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(OpeningFilm.ink.ignoresSafeArea())
        .foregroundStyle(ivory)
        .environment(\.colorScheme, .dark)
        .animation(reduceMotion ? .easeInOut(duration: 0.3) : .spring(response: 0.6, dampingFraction: 0.9), value: step)
        .onAppear(perform: setUp)
    }

    // MARK: Parts

    private var topBar: some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule()
                        .fill(ivory.opacity(i == step ? 0.85 : 0.22))
                        .frame(width: i == step ? 18 : 6, height: 4)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(tr("Step \(step + 1) of 3", "第 \(step + 1) 步，共 3 步"))
            HStack {
                Spacer()
                if step < 2 {
                    Button(tr("Skip", "跳过")) { app.finishGuide() }
                        .font(.system(size: 15))
                        .foregroundStyle(ivory.opacity(0.55))
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityHint(tr("Closes the guide", "关闭玩法说明"))
                        .transition(.opacity)
                }
            }
        }
        .frame(height: 44)
    }

    private func stage(side: CGFloat) -> some View {
        ZStack {
            TimelineView(.animation(paused: engine.phase == .done)) { ctx in
                Canvas { g, size in
                    let dt = clock.tick(ctx.date)
                    engine.setBoard(CGRect(origin: .zero, size: size).insetBy(dx: 14, dy: 14))
                    engine.step(dt)
                    GuideKnot.draw(engine, in: g, time: clock.elapsed, showHand: engine.moves == 0 && !clock.dragging,
                                   freedAt: freedAt, reduceMotion: reduceMotion)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .updating($touching) { _, s, _ in s = true }
                    .onChanged { v in
                        if !clock.dragging {
                            clock.dragging = true
                            engine.touchDown(v.startLocation)
                        }
                        engine.touchMove(v.location)
                    }
                    .onEnded { _ in
                        clock.dragging = false
                        engine.touchUp()
                    }
            )
            .onChange(of: touching) { _, t in
                if !t && clock.dragging {
                    clock.dragging = false
                    engine.touchUp()
                }
            }
            .allowsHitTesting(step == 0)
            .accessibilityElement()
            .accessibilityLabel(tr("Practice knot", "练习用的结"))
            .accessibilityValue(knotValue)
            .accessibilityHint(engine.phase == .playing ? tr("Drag a dot to move it, or double-tap to make the move for you.", "拖动小圆点来移动它，或连按两下替你走这一步。") : "")
            .accessibilityAction { engine.hint() }
            .opacity(step == 2 ? 0 : 1)

            if step == 2 {
                tools.transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 12)))
            }
        }
        .frame(width: side, height: side)
    }

    private var knotValue: String {
        if engine.phase != .playing { return tr("Untangled. It bloomed into a tulip.", "解开了，它开成了一朵郁金香。") }
        let n = engine.crossings
        return tr("\(n) crossing\(n == 1 ? "" : "s") left", "还剩 \(n) 处交叉")
    }

    private var tools: some View {
        HStack(alignment: .top, spacing: 6) {
            tool("arrow.uturn.backward", tr("Undo", "撤销"))
            tool("sparkles", tr("Hint", "提示"))
            tool("arrow.counterclockwise", tr("Start over", "重新开始"))
        }
        .frame(maxWidth: 320)
    }

    private func tool(_ icon: String, _ name: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .regular))
                .frame(width: 56, height: 56)
                .overlay(Circle().stroke(ivory.opacity(0.3), lineWidth: 1))
            Text(name)
                .font(.system(size: 14))
                .foregroundStyle(ivory.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var copy: some View {
        let text: (String, String) = switch step {
        case 0: (tr("Drag a dot", "拖动一个点"),
                 tr("Move the dots until no threads cross.", "移动小圆点，直到没有线交叉。"))
        case 1: (tr("Every knot hides a picture", "每个结里都藏着一幅画"),
                 tr("No timer, and no way to lose. Take your time.", "没有计时，也不会输。慢慢来就好。"))
        default: (tr("Help is always close", "随时都有帮手"),
                  tr("Stuck? A hint makes one good move for you.", "卡住了？提示会替你走好一步。"))
        }
        return VStack(spacing: 10) {
            Text(text.0)
                .font(.display(27, .regular))
                .accessibilityAddTraits(.isHeader)
            Text(text.1)
                .font(.system(size: 16))
                .foregroundStyle(ivory.opacity(0.68))
                .lineSpacing(3)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .id(step)
        .transition(reduceMotion ? .opacity : .asymmetric(insertion: .opacity.combined(with: .offset(y: 10)), removal: .opacity))
        .frame(maxWidth: 380, minHeight: 118, alignment: .top)
    }

    private var actions: some View {
        ZStack {
            if step == 1 {
                GuideButton(title: tr("Next", "下一步"), filled: false) {
                    Sound.shared.tap()
                    Haptics.shared.tap()
                    step = 2
                }
                .transition(.opacity)
            } else if step == 2 {
                GuideButton(title: tr("Begin", "开始"), filled: true) { app.finishGuide() }
                    .transition(.opacity)
            }
        }
        .frame(height: 52)
    }

    // MARK: Knot

    private func setUp() {
        Sound.shared.newPuzzle()
        engine.onPick = { Sound.shared.pick(); Haptics.shared.pick() }
        engine.onDrop = { Sound.shared.drop(); Haptics.shared.drop() }
        engine.onResolve = { left in Sound.shared.resolved(remaining: left); Haptics.shared.resolve() }
        engine.onTangle = { Sound.shared.tangled(); Haptics.shared.tangle() }
        engine.onPluck = { len in Sound.shared.pluck(length: len) }
        let eng = engine
        let wait = reduceMotion ? 0.9 : 1.7
        engine.onWin = { [weak eng] in
            guard let eng else { return }
            Sound.shared.win()
            Haptics.shared.win()
            freedAt = eng.points
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(wait))
                if step == 0 { step = 1 }
            }
        }
    }
}

private struct GuideButton: View {
    let title: String
    let filled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(filled ? OpeningFilm.ink : OpeningFilm.ivory)
                .frame(minWidth: 180, minHeight: 50)
                .padding(.horizontal, 8)
                .background {
                    if filled {
                        Capsule().fill(OpeningFilm.ivory)
                    } else {
                        Capsule().stroke(OpeningFilm.ivory.opacity(0.45), lineWidth: 1)
                    }
                }
                .contentShape(Capsule())
        }
        .pressable()
    }
}

/// The guide's knot: five dots, one of them pulled below the rest so its two long threads cross
/// the bottom one. Dragging it back up into the middle frees it, and it blooms into a tulip.
enum GuideKnot {
    static let picture = Picture(
        id: "guide-tulip", nameEN: "Tulip", nameZH: "郁金香", lineEN: "", lineZH: "", anim: .still,
        points: [CGPoint(x: 28, y: 22), CGPoint(x: 39, y: 62), CGPoint(x: 72, y: 22), CGPoint(x: 61, y: 62), CGPoint(x: 50, y: 35)],
        faces: [PicFace(idx: [0, 4, 1], color: .h("B8342A")), PicFace(idx: [4, 3, 1], color: .h("B8342A")),
                PicFace(idx: [4, 2, 3], color: .h("B8342A"))],
        decor: [Decor(kind: .line(CGPoint(x: 50, y: 62), CGPoint(x: 50, y: 92), 1), color: .h("EEE7DC"), behind: true)])
    /// Lit from the upper left, like the opening's flower.
    static let facetAlpha: [Double] = [1, 0.8, 0.62]
    /// The dot the hint hand moves: the tulip's notch.
    static let mover = 4
    static let start = [CGPoint(x: 0.2, y: 0.22), CGPoint(x: 0.27, y: 0.56), CGPoint(x: 0.8, y: 0.22), CGPoint(x: 0.73, y: 0.56), CGPoint(x: 0.5, y: 0.82)]

    static func makeEngine() -> PuzzleEngine {
        PuzzleEngine(picture: picture, world: WorldList.all[0], difficulty: 0, seed: 1, start: start)
    }

    static func draw(_ e: PuzzleEngine, in g: GraphicsContext, time: Double, showHand: Bool, freedAt: [CGPoint], reduceMotion: Bool) {
        let ivory = OpeningFilm.ivory, cinnabar = OpeningFilm.cinnabar
        if e.phase == .playing {
            threads(e, e.points, g: g, alpha: 1, wobble: !reduceMotion)
            let pulse = reduceMotion ? 1 : CGFloat(1 + 0.25 * sin(time * 5))
            for p in e.knots {
                g.fill(Paint.circle(p, 10 * pulse), with: .color(cinnabar.opacity(0.28)))
                g.fill(Paint.circle(p, 3.2), with: .color(cinnabar))
            }
            for i in 0..<e.n { dot(e, i, at: e.point(i), g: g, alpha: 1) }
            if showHand { hand(e, g: g, time: time, reduceMotion: reduceMotion) }
            return
        }

        // Blooming: the dots glide into the tulip and its facets fill in, unless motion is reduced,
        // in which case the knot simply fades into the finished picture.
        let rt = e.revealTime
        let span: (Double, Double) -> Double = { a, b in Paint.clamp01((rt - a) / (b - a)) }
        let still = reduceMotion && freedAt.count == e.n
        let from = still ? freedAt : e.points
        let shape = still ? e.revealTo : e.points
        let threadAlpha = still ? 1 - span(0, 0.5) : 1 - span(0.9, 1.5)
        if threadAlpha > 0.01 { threads(e, from, g: g, alpha: threadAlpha, wobble: false) }

        let pic = picture
        let detail = still ? span(0.3, 0.9) : span(1.3, 1.9)
        for d in pic.decor {
            switch d.kind {
            case let .line(a, b, _):
                var p = Path()
                p.move(to: e.revealTransform.map(a))
                p.addLine(to: e.revealTransform.map(b))
                g.stroke(p, with: .color(ivory.opacity(0.5 * detail)), lineWidth: 1)
            case let .shape(pts):
                let path = Paint.polygon(pts.map(e.revealTransform.map))
                g.fill(path, with: .color(ivory.opacity(0.16 * detail)))
                g.stroke(path, with: .color(ivory.opacity(0.4 * detail)), lineWidth: 0.75)
            default: break
            }
        }
        for (i, f) in pic.faces.enumerated() {
            let k = still ? span(0.3, 0.9) : 1 - pow(1 - span(0.85 + 0.12 * Double(i), 1.3 + 0.12 * Double(i)), 3)
            guard k > 0 else { continue }
            let path = Paint.polygon(f.idx.map { shape[$0] })
            g.fill(path, with: .color(cinnabar.opacity(k * facetAlpha[i])))
            g.stroke(path, with: .color(ivory.opacity(0.3 * k)), lineWidth: 0.6)
        }
        let dotAlpha = still ? 1 - span(0, 0.5) : 1 - span(1.1, 1.6)
        if dotAlpha > 0.01 {
            for i in 0..<e.n { dot(e, i, at: from[i], g: g, alpha: dotAlpha) }
        }
    }

    private static func threads(_ e: PuzzleEngine, _ pts: [CGPoint], g: GraphicsContext, alpha: Double, wobble: Bool) {
        for (k, ed) in e.edges.enumerated() {
            let a = pts[ed.a], b = pts[ed.b]
            let tangled = e.phase == .playing && e.tangled[k]
            let amp = wobble ? e.pluckAmp[k] * CGFloat(sin(Double(e.pluckPhase[k]))) : 0
            let ctrl = a.lerp(b, 0.5) + (b - a).normalized.perpendicular * (amp * 2)
            let color = tangled ? OpeningFilm.cinnabar : OpeningFilm.ivory
            g.stroke(Paint.quad(a, ctrl, b), with: .color(color.opacity(alpha)), style: Paint.round(1.6))
        }
    }

    private static func dot(_ e: PuzzleEngine, _ i: Int, at p: CGPoint, g: GraphicsContext, alpha: Double) {
        let lift = e.lift[i]
        let r: CGFloat = 7 * (1 + 0.35 * lift)
        var s = g
        s.opacity = alpha
        if lift > 0.02 { s.fill(Paint.circle(p, r * 2.4), with: .color(OpeningFilm.ivory.opacity(0.12 * Double(lift)))) }
        if e.hintNode == i {
            let k = CGFloat(e.hintAge.truncatingRemainder(dividingBy: 1.2) / 1.2)
            s.stroke(Paint.circle(p, r + 6 + 16 * k), with: .color(OpeningFilm.ivory.opacity(Double(1 - k))), style: Paint.round(1.5))
        }
        if e.phase == .playing && e.nodeTangled[i] {
            s.stroke(Paint.circle(p, r + 4), with: .color(OpeningFilm.cinnabar), style: Paint.round(1.5))
        }
        s.fill(Paint.circle(p, r + 3), with: .color(OpeningFilm.ink))
        s.fill(Paint.circle(p, r), with: .color(OpeningFilm.ivory))
    }

    /// A fingertip that drags the loose dot into the middle of the others, over and over, until the
    /// first touch. With reduced motion it rests on the dot beside a still arrow.
    private static func hand(_ e: PuzzleEngine, g: GraphicsContext, time: Double, reduceMotion: Bool) {
        let ivory = OpeningFilm.ivory
        let from = e.point(mover)
        let to = Geo.centroid((0..<e.n).filter { $0 != mover }.map(e.point))
        var p = from, alpha = 1.0, press = 1.0
        if reduceMotion {
            // Set beside the thread it follows, so the two never merge.
            let dir = (to - from).normalized, side = dir.perpendicular * 14
            var arrow = Path()
            arrow.move(to: from.lerp(to, 0.2) + side)
            arrow.addLine(to: from.lerp(to, 0.82) + side)
            g.stroke(arrow, with: .color(ivory.opacity(0.55)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [3, 5]))
            let tip = from.lerp(to, 0.86) + side
            var head = Path()
            head.move(to: tip - dir * 9 + dir.perpendicular * 5)
            head.addLine(to: tip)
            head.addLine(to: tip - dir * 9 - dir.perpendicular * 5)
            g.stroke(head, with: .color(ivory.opacity(0.7)), style: Paint.round(1.2))
            g.stroke(Paint.circle(to, 9), with: .color(ivory.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
        } else {
            let t = time - 0.8
            guard t > 0 else { return }
            let c = t.truncatingRemainder(dividingBy: 3.0)
            let span: (Double, Double) -> Double = { a, b in Paint.clamp01((c - a) / (b - a)) }
            let m = span(0.55, 1.75)
            let k = m < 0.5 ? 4 * m * m * m : 1 - pow(-2 * m + 2, 3) / 2
            p = from.lerp(to, CGFloat(k))
            alpha = span(0, 0.35) * (1 - span(1.95, 2.35))
            press = 1.08 - 0.08 * span(0.3, 0.55) + 0.08 * span(1.75, 1.95)
            let ghost = span(0.45, 0.6) * (1 - span(1.75, 1.95))
            guard alpha > 0 else { return }
            if ghost > 0 {
                var trail = Path()
                trail.move(to: from)
                trail.addLine(to: p)
                g.stroke(trail, with: .color(ivory.opacity(0.3 * ghost)), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [2, 4]))
            }
        }
        let r = 20 * press
        g.fill(Paint.circle(p, r), with: .color(ivory.opacity(0.14 * alpha)))
        g.stroke(Paint.circle(p, r), with: .color(ivory.opacity(0.6 * alpha)), lineWidth: 1)
    }
}
