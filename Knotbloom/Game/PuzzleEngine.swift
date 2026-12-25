import SwiftUI
import Observation

enum PuzzlePhase { case playing, revealing, done }

/// Runs one knot: node positions, crossings, the drag, hints, undo and the bloom reveal.
/// Per-frame state is `@ObservationIgnored`; only HUD values are observed.
@Observable
final class PuzzleEngine {
    let picture: Picture
    let world: World
    let edges: [PicEdge]
    let n: Int
    private let startUnit: [CGPoint]

    // Observed HUD state
    private(set) var crossings = 0
    private(set) var phase: PuzzlePhase = .playing
    private(set) var moves = 0
    private(set) var canUndo = false
    private(set) var hintsUsed = 0
    /// False until the board has been measured and the first crossing count published.
    private(set) var ready = false

    // Frame state (unit coordinates inside the board)
    @ObservationIgnored private(set) var unit: [CGPoint]
    @ObservationIgnored private(set) var board: CGRect = .zero
    @ObservationIgnored private(set) var tangled: [Bool]
    @ObservationIgnored private(set) var knots: [CGPoint] = []
    @ObservationIgnored private(set) var nodeTangled: [Bool]
    @ObservationIgnored private(set) var drag: Int?
    @ObservationIgnored private var dragOffset: CGPoint = .zero
    @ObservationIgnored private(set) var lift: [CGFloat]
    @ObservationIgnored private(set) var pluckAmp: [CGFloat]
    @ObservationIgnored private(set) var pluckPhase: [CGFloat]
    @ObservationIgnored private(set) var hintNode: Int?
    @ObservationIgnored private(set) var hintAge: Double = 0
    @ObservationIgnored private var glides: [Int: (from: CGPoint, to: CGPoint, t: Double, dur: Double)] = [:]
    @ObservationIgnored private var undoStack: [[CGPoint]] = []
    @ObservationIgnored private(set) var time: Double = 0
    @ObservationIgnored private(set) var revealTime: Double = 0
    @ObservationIgnored private var revealFrom: [CGPoint] = []
    @ObservationIgnored private(set) var revealTo: [CGPoint] = []
    @ObservationIgnored private(set) var revealTransform = PicTransform(center: .zero, picCenter: .zero, scale: 1)
    @ObservationIgnored private var lastNoteTime: Double = -1
    @ObservationIgnored private var publishPending = false
    @ObservationIgnored private var liveCrossings = 0
    @ObservationIgnored private(set) var liveCrossingsAtStart = 0

    // Callbacks for sound / haptics / particles
    @ObservationIgnored var onResolve: ((Int) -> Void)?
    @ObservationIgnored var onTangle: (() -> Void)?
    @ObservationIgnored var onPick: (() -> Void)?
    @ObservationIgnored var onDrop: (() -> Void)?
    @ObservationIgnored var onPluck: ((CGFloat) -> Void)?
    @ObservationIgnored var onWin: (() -> Void)?
    @ObservationIgnored var onBloomed: (() -> Void)?
    /// Room kept free under the bloomed picture for the win card.
    @ObservationIgnored var revealBottomInset: CGFloat = 0

    static let revealDuration: Double = 2.9

    /// `start` (unit coordinates) replaces the scrambled layout, for a knot set up by hand.
    init(picture: Picture, world: World, difficulty: Double, seed: UInt64, start fixed: [CGPoint]? = nil) {
        self.picture = picture
        self.world = world
        self.edges = picture.edges
        self.n = picture.nodeCount
        let start = fixed ?? Scrambler.ring(for: picture, seed: seed, difficulty: difficulty)
        self.startUnit = start
        self.unit = start
        self.tangled = Array(repeating: false, count: picture.edges.count)
        self.nodeTangled = Array(repeating: false, count: picture.nodeCount)
        self.lift = Array(repeating: 0, count: picture.nodeCount)
        self.pluckAmp = Array(repeating: 0, count: picture.edges.count)
        self.pluckPhase = Array(repeating: 0, count: picture.edges.count)
    }

    // MARK: Geometry

    func point(_ i: Int) -> CGPoint {
        CGPoint(x: board.minX + unit[i].x * board.width, y: board.minY + unit[i].y * board.height)
    }

    private func toUnit(_ p: CGPoint) -> CGPoint {
        CGPoint(x: (p.x - board.minX) / max(board.width, 1), y: (p.y - board.minY) / max(board.height, 1))
    }

    var points: [CGPoint] { (0..<n).map(point) }

    /// Called every frame with the drawable board; cheap when unchanged.
    func setBoard(_ r: CGRect) {
        guard r != board, r.width > 10, r.height > 10 else { return }
        let first = board == .zero
        board = r
        if phase != .playing { computeRevealTargets(keepFrom: true) }
        recompute(notify: false)
        if first { liveCrossingsAtStart = liveCrossings }
        publishLater()
    }

    // MARK: Crossings

    private func recompute(notify: Bool) {
        let p = points
        var flags = Array(repeating: false, count: edges.count)
        var nodeFlags = Array(repeating: false, count: n)
        var pts: [CGPoint] = []
        var count = 0
        for i in 0..<edges.count {
            let e = edges[i]
            for j in (i + 1)..<edges.count {
                let f = edges[j]
                if e.a == f.a || e.a == f.b || e.b == f.a || e.b == f.b { continue }
                if Geo.segmentsCross(p[e.a], p[e.b], p[f.a], p[f.b]) {
                    flags[i] = true; flags[j] = true
                    count += 1
                    pts.append(Geo.intersection(p[e.a], p[e.b], p[f.a], p[f.b]) ?? p[e.a].lerp(p[e.b], 0.5))
                }
            }
        }
        // A dot resting on someone else's thread is still a tangle.
        let touch: CGFloat = 7
        for v in 0..<n {
            for (k, e) in edges.enumerated() where e.a != v && e.b != v {
                if Geo.distanceToSegment(p[v], p[e.a], p[e.b]) < touch {
                    flags[k] = true; nodeFlags[v] = true
                    count += 1
                    pts.append(p[v])
                }
            }
            for u in (v + 1)..<n where p[u].distance(to: p[v]) < 9 {
                nodeFlags[u] = true; nodeFlags[v] = true
                count += 1
                pts.append(p[u].lerp(p[v], 0.5))
            }
        }

        if notify {
            for i in 0..<edges.count where tangled[i] && !flags[i] {
                pluckAmp[i] = 7
                pluckPhase[i] = 0
                onPluck?(p[edges[i].a].distance(to: p[edges[i].b]))
            }
            if count < liveCrossings, time - lastNoteTime > 0.07 {
                lastNoteTime = time
                onResolve?(count)
            } else if count > liveCrossings, time - lastNoteTime > 0.12 {
                lastNoteTime = time
                onTangle?()
            }
        }
        tangled = flags
        nodeTangled = nodeFlags
        knots = pts
        liveCrossings = count
    }

    /// Defers observed writes made during a Canvas render pass.
    private func publishLater() {
        guard !publishPending else { return }
        publishPending = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.publishPending = false
            self.publish()
        }
    }

    private func publish() {
        if crossings != liveCrossings { crossings = liveCrossings }
        if !ready && board != .zero { ready = true }
        let u = !undoStack.isEmpty && phase == .playing
        if canUndo != u { canUndo = u }
    }

    // MARK: Touch

    func touchDown(_ p: CGPoint) {
        guard phase == .playing, drag == nil else { return }
        var best: Int?
        var bestD: CGFloat = 38
        for i in 0..<n {
            let d = point(i).distance(to: p)
            if d < bestD { bestD = d; best = i }
        }
        guard let b = best else { return }
        undoStack.append(unit)
        if undoStack.count > 60 { undoStack.removeFirst() }
        glides[b] = nil
        drag = b
        dragOffset = point(b) - p
        hintNode = nil
        for (k, e) in edges.enumerated() where e.a == b || e.b == b {
            pluckAmp[k] = max(pluckAmp[k], 2.5)
        }
        onPick?()
        publish()
    }

    func touchMove(_ p: CGPoint) {
        guard let d = drag else { return }
        var q = p + dragOffset
        let m: CGFloat = 6
        q.x = min(max(q.x, board.minX + m), board.maxX - m)
        q.y = min(max(q.y, board.minY + m), board.maxY - m)
        unit[d] = toUnit(q)
        recompute(notify: true)
        publish()
    }

    func touchUp() {
        guard let d = drag else { return }
        drag = nil
        nudgeApart(d)
        moves += 1
        recompute(notify: true)
        onDrop?()
        checkWin()
        publish()
    }

    /// Keeps a dropped dot from landing exactly on top of another one.
    private func nudgeApart(_ d: Int) {
        var p = point(d)
        for _ in 0..<4 {
            var moved = false
            for i in 0..<n where i != d {
                let q = point(i)
                let dist = p.distance(to: q)
                if dist < 16 {
                    let dir = dist > 0.01 ? (p - q).normalized : CGPoint(x: 1, y: 0)
                    p = q + dir * 18
                    moved = true
                }
            }
            if !moved { break }
        }
        p.x = min(max(p.x, board.minX + 6), board.maxX - 6)
        p.y = min(max(p.y, board.minY + 6), board.maxY - 6)
        unit[d] = toUnit(p)
    }

    private func checkWin() {
        guard phase == .playing, liveCrossings == 0, drag == nil, glides.isEmpty else { return }
        startReveal()
    }

    // MARK: Tools

    func undo() {
        guard phase == .playing, drag == nil, let last = undoStack.popLast() else { return }
        for i in 0..<n where last[i] != unit[i] {
            glides[i] = (unit[i], last[i], 0, 0.28)
        }
        hintNode = nil
        publish()
    }

    func reset() {
        guard phase == .playing, drag == nil, unit != startUnit else { return }
        undoStack.append(unit)
        for i in 0..<n where startUnit[i] != unit[i] {
            glides[i] = (unit[i], startUnit[i], 0, 0.45 + Double(i) * 0.01)
        }
        hintNode = nil
        publish()
    }

    /// Finds the single move that removes the most crossings and glides that dot there;
    /// if no single move helps, the ring pulses on a tangled dot instead.
    func hint() {
        guard phase == .playing, drag == nil, glides.isEmpty, liveCrossings > 0 else { return }
        let p = points
        let area = board.insetBy(dx: 6, dy: 6)
        func clamp(_ c: CGPoint) -> CGPoint {
            CGPoint(x: min(max(c.x, area.minX), area.maxX), y: min(max(c.y, area.minY), area.maxY))
        }
        var grid: [CGPoint] = []
        let cols = 21, rows = 27
        for cx in 0..<cols {
            for cy in 0..<rows {
                grid.append(CGPoint(x: area.minX + area.width * (CGFloat(cx) + 0.5) / CGFloat(cols),
                                    y: area.minY + area.height * (CGFloat(cy) + 0.5) / CGFloat(rows)))
            }
        }
        // Real tangles first (the count the player sees), crowding only breaks ties.
        var best: (node: Int, pos: CGPoint, real: Int, crowd: Double)? = nil
        for v in 0..<n {
            let realNow = realTangles(v, at: p[v], p)
            let crowdNow = cost(v, at: p[v], p)
            var cand = grid
            let nb = neighbours(v)
            if !nb.isEmpty {
                let cen = nb.reduce(CGPoint.zero) { $0 + p[$1] } * (1 / CGFloat(nb.count))
                cand.append(cen)
                for k in 0..<8 {
                    let a = Double(k) * .pi / 4
                    cand.append(cen + CGPoint(x: cos(a), y: sin(a)) * 28)
                }
            }
            for c0 in cand {
                let c = clamp(c0)
                let real = realTangles(v, at: c, p) - realNow
                guard real <= 0 else { continue }
                let crowd = cost(v, at: c, p) - crowdNow + Double(c.distance(to: p[v])) * 0.0004
                // A move must lower the real count, or keep it and clearly ease the crowding.
                guard real < 0 || crowd < -0.5 else { continue }
                if best == nil || real < best!.real || (real == best!.real && crowd < best!.crowd) {
                    best = (v, c, real, crowd)
                }
            }
        }
        if let b = best {
            undoStack.append(unit)
            glides[b.node] = (unit[b.node], toUnit(b.pos), 0, 0.6)
            hintNode = b.node
            hintsUsed += 1
        } else if let t = (0..<n).first(where: { nodeTangled[$0] }) ?? edges.indices.first(where: { tangled[$0] }).map({ edges[$0].a }) {
            // No single move helps: point at a tangled dot instead of doing nothing.
            hintNode = t
        }
        hintAge = 0
        publish()
    }

    /// The tangles recompute() would count that involve dot v if it sat at `q`.
    private func realTangles(_ v: Int, at q: CGPoint, _ p: [CGPoint]) -> Int {
        var c = 0
        for e in edges where e.a == v || e.b == v {
            let o = e.a == v ? e.b : e.a
            for f in edges where f.a != v && f.b != v && f.a != o && f.b != o {
                if Geo.segmentsCross(q, p[o], p[f.a], p[f.b]) { c += 1 }
            }
            for u in 0..<n where u != v && u != o {
                if Geo.distanceToSegment(p[u], q, p[o]) < 7 { c += 1 }
            }
        }
        for f in edges where f.a != v && f.b != v {
            if Geo.distanceToSegment(q, p[f.a], p[f.b]) < 7 { c += 1 }
        }
        for u in 0..<n where u != v && p[u].distance(to: q) < 9 { c += 1 }
        return c
    }

    private func neighbours(_ v: Int) -> [Int] {
        edges.compactMap { $0.a == v ? $0.b : ($0.b == v ? $0.a : nil) }
    }

    /// Crossings that involve node v if it sat at `q`, plus penalties for crowding.
    private func cost(_ v: Int, at q: CGPoint, _ p: [CGPoint]) -> Double {
        var c = 0.0
        let mine = edges.enumerated().filter { $0.element.a == v || $0.element.b == v }
        for (_, e) in mine {
            let o = e.a == v ? e.b : e.a
            for f in edges where f.a != v && f.b != v && f.a != o && f.b != o {
                if Geo.segmentsCross(q, p[o], p[f.a], p[f.b]) { c += 1 }
            }
            for u in 0..<n where u != v && u != o {
                if Geo.distanceToSegment(p[u], q, p[o]) < 12 { c += 1 }
            }
        }
        for f in edges where f.a != v && f.b != v {
            if Geo.distanceToSegment(q, p[f.a], p[f.b]) < 14 { c += 1 }
        }
        for u in 0..<n where u != v && p[u].distance(to: q) < 26 { c += 1 }
        return c
    }

    // MARK: Frame step

    func step(_ dt: Double) {
        time += dt
        for k in 0..<pluckAmp.count where pluckAmp[k] > 0.05 {
            pluckAmp[k] *= CGFloat(exp(-dt * 4.5))
            pluckPhase[k] += CGFloat(dt * 34)
        }
        for i in 0..<n {
            let target: CGFloat = drag == i ? 1 : 0
            lift[i] += (target - lift[i]) * CGFloat(min(1, dt * 14))
        }
        if hintNode != nil { hintAge += dt }

        if !glides.isEmpty {
            var finished: [Int] = []
            for (i, g) in glides {
                let t = g.t + dt
                let k = CGFloat(ease(min(1, t / g.dur)))
                unit[i] = g.from.lerp(g.to, k)
                glides[i]!.t = t
                if t >= g.dur { finished.append(i) }
            }
            for i in finished { glides[i] = nil }
            recompute(notify: true)
            if glides.isEmpty {
                DispatchQueue.main.async { [weak self] in
                    self?.checkWin()
                    self?.publish()
                }
            }
            publishLater()
        }

        if phase != .playing {
            revealTime += dt
            for i in 0..<n {
                let k = CGFloat(ease(min(1, max(0, (revealTime - Double(i) * 0.018) / 1.05))))
                unit[i] = toUnit(revealFrom[i].lerp(revealTo[i], k))
            }
            if phase == .revealing && revealTime > Self.revealDuration {
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.phase == .revealing else { return }
                    self.phase = .done
                    self.onBloomed?()
                }
            }
        }
    }

    private func ease(_ x: Double) -> Double { x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2 }

    // MARK: Reveal

    private func startReveal() {
        computeRevealTargets(keepFrom: false)
        phase = .revealing
        revealTime = 0
        hintNode = nil
        for k in 0..<pluckAmp.count { pluckAmp[k] = 5; pluckPhase[k] = CGFloat(k) }
        canUndo = false
        onWin?()
    }

    private func computeRevealTargets(keepFrom: Bool) {
        let b = picture.bounds
        var inset = board.insetBy(dx: 10, dy: 10)
        inset.size.height = max(inset.height * 0.55, inset.height - revealBottomInset)
        let s = min(inset.width / max(b.width, 1) * 0.92, inset.height / max(b.height, 1), min(inset.width, inset.height) / 112)
        revealTransform = PicTransform(center: inset.center, picCenter: b.center, scale: s)
        if !keepFrom { revealFrom = points }
        revealTo = picture.points.map { revealTransform.map($0) }
    }

    /// Debug: jump straight to the reveal.
    func autoSolve() {
        guard phase == .playing else { return }
        computeRevealTargets(keepFrom: false)
        for i in 0..<n { unit[i] = toUnit(revealTo[i]) }
        recompute(notify: false)
        startReveal()
    }
}

/// Maps picture space (0…100) into canvas points.
struct PicTransform: Equatable {
    var center: CGPoint
    var picCenter: CGPoint
    var scale: CGFloat
    func map(_ p: CGPoint) -> CGPoint {
        CGPoint(x: center.x + (p.x - picCenter.x) * scale, y: center.y + (p.y - picCenter.y) * scale)
    }
}
