import SwiftUI

struct PlaySetup {
    let picture: Picture
    let world: World
    let difficulty: Double
    let seed: UInt64

    static func make(_ ref: LevelRef) -> PlaySetup {
        switch ref {
        case let .story(w, i):
            let world = WorldList.all[w]
            let pic = world.pictures[i]
            let diff = (w == 0 && i < 2) ? 0 : min(0.62, 0.3 + Double(w) * 0.045)
            return PlaySetup(picture: pic, world: world, difficulty: diff, seed: fnv1a(pic.id))
        case let .daily(key):
            let world = WorldList.all[Int(fnv1a("world-" + key) % UInt64(WorldList.all.count))]
            return PlaySetup(picture: Procedural.daily(dateKey: key), world: world, difficulty: 0.42, seed: fnv1a(key))
        case let .zen(size, seed):
            let world = WorldList.all[Int(seed % UInt64(WorldList.all.count))]
            return PlaySetup(picture: Procedural.zen(nodes: size, seed: seed), world: world, difficulty: 0.65, seed: seed)
        }
    }
}

/// Frame timing and drag bookkeeping that must not trigger SwiftUI updates.
final class FrameClock {
    var last: Date?
    var elapsed = 0.0
    var dragging = false
    func tick(_ d: Date) -> Double {
        defer { last = d }
        guard let l = last else { return 0 }
        let dt = min(0.05, max(0, d.timeIntervalSince(l)))
        elapsed += dt
        return dt
    }
}

struct PlayView: View {
    @Environment(AppModel.self) private var app
    let ref: LevelRef
    private let setup: PlaySetup
    @State private var engine: PuzzleEngine
    @State private var particles = ParticleField()
    @State private var clock = FrameClock()
    @State private var tutorial = false
    /// Keeps room under the board for the first-level reminder for the whole level.
    @State private var tutorialLayout = false
    @State private var wasSolvedBefore = false
    /// Clears when the drag ends or the system cancels it (onEnded is not called on cancel).
    @GestureState private var touching = false

    init(ref: LevelRef) {
        self.ref = ref
        let s = PlaySetup.make(ref)
        setup = s
        _engine = State(initialValue: PuzzleEngine(picture: s.picture, world: s.world, difficulty: s.difficulty, seed: s.seed))
    }

    private var world: World { setup.world }

    var body: some View {
        FullScreenReader { size, safe in
            let top = safe.top + 84
            let bottom = safe.bottom + 100 + (tutorialLayout ? 50 : 0)
            let board = CGRect(x: 16, y: top, width: size.width - 32, height: max(100, size.height - top - bottom))
            ZStack {
                TimelineView(.animation) { ctx in
                    Canvas { g, size in
                        let dt = clock.tick(ctx.date)
                        engine.setBoard(board)
                        engine.step(dt)
                        particles.step(dt, world: world)
                        Backdrop.draw(world.id, in: g, size: size, time: app.reduceMotion ? 40 : clock.elapsed + 40)
                        let veil = world.darkBackdrop ? Color.black.opacity(0.22) : Color.white.opacity(0.34)
                        g.fill(Path(CGRect(origin: .zero, size: size)), with: .radialGradient(
                            Gradient(colors: [veil, veil.opacity(0)]), center: board.center,
                            startRadius: min(board.width, board.height) * 0.2, endRadius: max(board.width, board.height) * 0.75))
                        PuzzleRenderer.draw(engine, in: g, reduceMotion: app.reduceMotion)
                        particles.draw(g, world: world)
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
                .accessibilityLabel(tr("Puzzle board", "拼图区域"))
                .accessibilityValue(tr("\(engine.crossings) crossing\(engine.crossings == 1 ? "" : "s") left", "还剩 \(engine.crossings) 处交叉"))
                .accessibilityHint(tr("Double-tap to make the hint move.", "连按两下，替你走提示的一步。"))
                .accessibilityAction { engine.hint() }

                hud(safe: safe)

                if tutorial && engine.phase == .playing {
                    VStack {
                        Spacer()
                        FirstKnotReminder()
                            .padding(.horizontal, 22)
                            .padding(.bottom, safe.bottom + 92)
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .allowsHitTesting(false)
                }

                if engine.phase == .done {
                    VStack {
                        Spacer()
                        winCard
                            .padding(.horizontal, 18)
                            .padding(.bottom, safe.bottom + 16)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.85), value: engine.phase)
        }
        .onAppear(perform: setUp)
        .onChange(of: engine.moves) { _, m in
            if m > 0 && tutorial {
                withAnimation { tutorial = false }
                app.save.seenTutorial = true
                app.persist()
            }
        }
        .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
    }

    // MARK: HUD

    private func hud(safe: EdgeInsets) -> some View {
        VStack {
            HStack(alignment: .center, spacing: 12) {
                RoundIconButton(icon: "chevron.left", label: tr("Back", "返回")) { back() }
                VStack(alignment: .leading, spacing: 1) {
                    Text(kicker).font(.ui(12, .bold)).opacity(0.7)
                    Text(title).font(.display(22)).lineLimit(1).minimumScaleFactor(0.7)
                        .accessibilityLabel(titleHidden ? tr("Hidden picture", "未揭晓的画") : title)
                }
                .foregroundStyle(world.textColor)
                Spacer()
                crossingsPill
            }
            Spacer()
            if engine.phase == .playing {
                HStack(spacing: 22) {
                    RoundIconButton(icon: "arrow.uturn.backward", label: tr("Undo", "撤销"), size: 52, enabled: engine.canUndo) { engine.undo() }
                    RoundIconButton(icon: "sparkles", label: tr("Hint", "提示"), size: 60) {
                        Haptics.shared.tap()
                        engine.hint()
                    }
                    RoundIconButton(icon: "arrow.counterclockwise", label: tr("Start over", "重新开始"), size: 52) { engine.reset() }
                }
                .transition(.opacity)
            }
        }
        .padding(.top, safe.top + 8)
        .padding(.bottom, safe.bottom + 22)
        .padding(.horizontal, 18)
    }

    private var crossingsPill: some View {
        let n = engine.crossings
        return HStack(spacing: 6) {
            Image(systemName: n == 0 ? "checkmark.circle.fill" : "point.3.filled.connected.trianglepath.dotted")
            Text(n == 0 ? tr("Free", "解开了") : "\(n)")
                .contentTransition(.numericText())
                .monospacedDigit()
        }
        .font(.ui(16, .bold))
        .foregroundStyle(n == 0 ? world.accent.color : .primary)
        .padding(.horizontal, 14).frame(height: 40)
        .glassPanel(radius: 20)
        .animation(.snappy, value: n)
        .opacity(engine.phase == .playing && engine.ready ? 1 : 0)
        .accessibilityLabel(tr("\(n) crossing\(n == 1 ? "" : "s") left", "还剩 \(n) 处交叉"))
    }

    private var kicker: String {
        switch ref {
        case let .story(_, i): return tr("\(world.nameEN) · \(i + 1) of \(world.pictures.count)", "\(world.nameZH) · 第 \(i + 1) / \(world.pictures.count) 个")
        case .daily: return tr("Daily Bloom", "每日一花")
        case let .zen(size, _): return tr("Zen · \(size) dots", "禅意 · \(size) 个点")
        }
    }

    /// A story picture's name stays hidden until it blooms (unless it bloomed before).
    private var titleHidden: Bool {
        if case .story = ref { return engine.phase == .playing && !wasSolvedBefore }
        return false
    }

    private var title: String {
        let p = setup.picture
        switch ref {
        case .story:
            return titleHidden ? "? ? ?" : tr(p.nameEN, p.nameZH)
        case let .daily(key): return prettyDate(key)
        case .zen: return tr("Knot no. \(app.save.zenCount + (engine.phase == .playing ? 1 : 0))", "第 \(app.save.zenCount + (engine.phase == .playing ? 1 : 0)) 个结")
        }
    }

    // MARK: Win

    @ViewBuilder private var winCard: some View {
        let p = setup.picture
        switch ref {
        case let .story(w, _):
            let done = app.solvedCount(world: w)
            let complete = done == world.pictures.count
            let opened = !wasSolvedBefore && done == AppModel.unlockNeed && w + 1 < WorldList.all.count && !app.unlockAll
            let next = app.nextLevel(after: ref)
            WinCard(world: world, title: tr(p.nameEN, p.nameZH), subtitle: app.isChinese ? p.nameEN : p.nameZH,
                    line: tr(p.lineEN, p.lineZH),
                    extra: complete ? tr("Every knot in \(world.nameEN) has bloomed.", "\(world.nameZH)的每一个结都开花了。")
                        : (opened ? tr("Chapter \(w + 2) is now open.", "第 \(w + 2) 章已开启。") : nil),
                    primary: next != nil ? (tr("Next knot", "下一个结"), "arrow.right", { if let n = next { app.go(.play(n)) } })
                        : (tr("Back to the map", "回到地图"), "map", { app.go(.world(w)) }),
                    secondary: next != nil ? (tr("Map", "地图"), { app.go(.world(w)) }) : nil)
        case let .daily(key):
            WinCard(world: world, title: tr("Daily Bloom", "每日一花"), subtitle: prettyDate(key),
                    line: tr(p.lineEN, p.lineZH),
                    extra: app.dailyStreak > 1 ? tr("\(app.dailyStreak) days in a row", "连续 \(app.dailyStreak) 天") : tr("See you tomorrow", "明天见"),
                    primary: (tr("Done", "完成"), "checkmark", { app.go(.daily) }), secondary: nil)
        case let .zen(size, _):
            WinCard(world: world, title: tr("Untangled", "解开了"), subtitle: tr("Knot no. \(app.save.zenCount)", "第 \(app.save.zenCount) 个结"),
                    line: tr(p.lineEN, p.lineZH), extra: nil,
                    primary: (tr("Next knot", "下一个结"), "arrow.right", { app.go(.play(.zen(size: size, seed: UInt64.random(in: 1...UInt64(1 << 40))))) }),
                    secondary: (tr("Done", "完成"), { app.go(.zen) }))
        }
    }

    // MARK: Lifecycle

    private func setUp() {
        let pic = setup.picture
        wasSolvedBefore = app.isSolved(pic.id)
        Sound.shared.newPuzzle()
        Sound.shared.music(world.id)
        if case .story(0, 0) = ref, !app.save.seenTutorial {
            tutorial = true
            tutorialLayout = true
        }

        engine.onPick = { Sound.shared.pick(); Haptics.shared.pick() }
        engine.onDrop = { Sound.shared.drop(); Haptics.shared.drop() }
        engine.onResolve = { left in Sound.shared.resolved(remaining: left); Haptics.shared.resolve() }
        engine.onTangle = { Sound.shared.tangled(); Haptics.shared.tangle() }
        engine.onPluck = { len in Sound.shared.pluck(length: len) }
        let field = particles
        let w = world
        let eng = engine
        let ref = self.ref
        let app = self.app
        engine.onWin = { [weak eng, weak field] in
            guard let eng, let field else { return }
            Sound.shared.win()
            Haptics.shared.win()
            if !app.reduceMotion { field.burst(at: eng.revealTransform.center, count: 70, world: w) }
            switch ref {
            case .story: app.markSolved(pic, hints: eng.hintsUsed)
            case let .daily(key): app.markDaily(key, moves: eng.moves)
            case .zen:
                app.save.zenCount += 1
                app.persist()
            }
        }
        engine.onBloomed = { [weak eng, weak field] in
            guard let eng, let field else { return }
            if !app.reduceMotion { field.burst(at: eng.revealTransform.center, count: 40, world: w, speed: 260) }
        }
        engine.revealBottomInset = 150
        if app.autosolve {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak eng] in eng?.autoSolve() }
        }
    }

    private func back() {
        switch ref {
        case let .story(w, _): app.go(.world(w))
        case .daily: app.go(.daily)
        case .zen: app.go(.zen)
        }
    }

    private func prettyDate(_ key: String) -> String {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return key }
        if app.isChinese { return "\(parts[1])月\(parts[2])日" }
        let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        return "\(months[max(0, min(11, parts[1] - 1))]) \(parts[2])"
    }
}

struct WinCard: View {
    let world: World
    let title: String
    let subtitle: String
    let line: String
    let extra: String?
    let primary: (String, String, () -> Void)
    let secondary: (String, () -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Text(title).font(.display(32))
            Text(subtitle).font(.display(16, .regular)).opacity(0.65)
            Text(line)
                .font(.display(17, .regular)).italic()
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
            if let extra {
                Label(extra, systemImage: "sparkles")
                    .font(.ui(14, .bold))
                    .foregroundStyle(world.accent.color)
                    .padding(.top, 2)
            }
            HStack(spacing: 12) {
                if let s = secondary {
                    PillButton(title: s.0) { s.1() }
                }
                let fill = world.accent.darker(world.darkBackdrop ? 0 : 0.15)
                PillButton(title: primary.0, icon: primary.1, prominent: true,
                           tint: fill.color, label: fill.luminance > 0.5 ? Color.black.opacity(0.82) : .white) { primary.2() }
            }
            .padding(.top, 8)
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 22).padding(.vertical, 22)
        .frame(maxWidth: 520)
        .glassPanel(radius: 30)
    }
}

/// The guide already taught the rule, so the first real knot only gets a one-line reminder.
private struct FirstKnotReminder: View {
    var body: some View {
        Label(tr("Your first knot. Drag the dots until no threads cross.", "第一个结。拖动小圆点，直到没有线交叉。"),
              systemImage: "hand.point.up.left.fill")
            .font(.ui(14, .semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .glassPanel(radius: 20)
    }
}
