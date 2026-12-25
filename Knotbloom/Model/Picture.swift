import Foundation
import CoreGraphics

/// How a finished picture keeps moving once it has bloomed.
enum PicAnim: String {
    case still, sway, swim, flap, bob, breathe, pulse, spin, twinkle, hop, pendulum, scuttle, waddle
}

struct PicEdge: Hashable {
    let a: Int
    let b: Int
    init(_ x: Int, _ y: Int) { a = min(x, y); b = max(x, y) }
}

struct PicFace {
    var idx: [Int]
    var color: RGB
}

enum DecorKind {
    case dot(CGPoint, CGFloat)
    case ring(CGPoint, CGFloat, CGFloat)
    case line(CGPoint, CGPoint, CGFloat)
    case curve(CGPoint, CGPoint, CGPoint, CGFloat)
    case shape([CGPoint])
}

struct Decor {
    var kind: DecorKind
    var color: RGB
    var behind: Bool

    var points: [CGPoint] {
        switch kind {
        case .dot(let c, let r), .ring(let c, let r, _):
            return [CGPoint(x: c.x - r, y: c.y - r), CGPoint(x: c.x + r, y: c.y + r)]
        case .line(let a, let b, _): return [a, b]
        case .curve(let a, let c, let b, _): return [a, c, b]
        case .shape(let p): return p
        }
    }
}

/// One knot. While tangled it is just dots and threads; untangled, its nodes glide to `points`
/// and the faces fill in to make the picture.
struct Picture: Identifiable {
    let id: String
    let nameEN: String
    let nameZH: String
    let lineEN: String
    let lineZH: String
    let anim: PicAnim
    let points: [CGPoint]
    let pointNames: [String]
    let faces: [PicFace]
    let edges: [PicEdge]
    let decor: [Decor]
    let bounds: CGRect

    init(id: String, nameEN: String, nameZH: String, lineEN: String, lineZH: String, anim: PicAnim,
         points: [CGPoint], pointNames: [String] = [], faces: [PicFace], extraEdges: [PicEdge] = [],
         decor: [Decor] = []) {
        self.id = id
        self.nameEN = nameEN
        self.nameZH = nameZH
        self.lineEN = lineEN
        self.lineZH = lineZH
        self.anim = anim
        self.points = points
        self.pointNames = pointNames
        self.faces = faces
        self.decor = decor
        var set = Set<PicEdge>()
        var list: [PicEdge] = []
        for f in faces {
            for i in 0..<f.idx.count {
                let e = PicEdge(f.idx[i], f.idx[(i + 1) % f.idx.count])
                if e.a != e.b && set.insert(e).inserted { list.append(e) }
            }
        }
        for e in extraEdges where e.a != e.b && set.insert(e).inserted { list.append(e) }
        self.edges = list
        var all = points
        for d in decor { all.append(contentsOf: d.points) }
        self.bounds = Geo.bounds(all)
    }

    var nodeCount: Int { points.count }

    func faceCentroid(_ f: PicFace) -> CGPoint { Geo.centroid(f.idx.map { points[$0] }) }

    /// Crossings in the picture's own layout — must be zero for every authored picture.
    func targetCrossings() -> Int {
        var c = 0
        for i in 0..<edges.count {
            for j in (i + 1)..<edges.count {
                let e = edges[i], f = edges[j]
                if e.a == f.a || e.a == f.b || e.b == f.a || e.b == f.b { continue }
                if Geo.segmentsCross(points[e.a], points[e.b], points[f.a], points[f.b]) { c += 1 }
            }
        }
        return c
    }
}

// MARK: - Text format

/// Pictures are written in a tiny line format so they are easy to author and diff:
///
///     @ id | English name | 中文名 | anim | English line | 中文句子
///     p name x y                     point (0…100 box, y down)
///     f RRGGBB a b c …               face (its sides become threads)
///     e a b                          extra thread that is not a face side
///     c x y r COLOR                  dot        (C = drawn behind the faces)
///     o x y r width COLOR            ring       (O = behind)
///     l x1 y1 x2 y2 width COLOR      line       (L = behind)
///     q x1 y1 cx cy x2 y2 width COLOR curve     (Q = behind)
///     g COLOR x1 y1 x2 y2 …          filled shape (G = behind)
enum PictureParser {
    static func parse(_ text: String) -> (pictures: [Picture], issues: [String]) {
        var pictures: [Picture] = []
        var issues: [String] = []

        var header: [String] = []
        var names: [String] = []
        var index: [String: Int] = [:]
        var pts: [CGPoint] = []
        var faces: [PicFace] = []
        var extra: [PicEdge] = []
        var decor: [Decor] = []

        func flush() {
            guard header.count >= 6 else {
                if !header.isEmpty { issues.append("bad header: \(header)") }
                return
            }
            let anim = PicAnim(rawValue: header[3]) ?? {
                issues.append("\(header[0]): unknown anim \(header[3])")
                return .breathe
            }()
            pictures.append(Picture(id: header[0], nameEN: header[1], nameZH: header[2],
                                    lineEN: header[4], lineZH: header[5], anim: anim,
                                    points: pts, pointNames: names, faces: faces,
                                    extraEdges: extra, decor: decor))
        }

        for raw in text.components(separatedBy: "\n") {
            var line = raw
            if let r = line.range(of: "//") { line = String(line[..<r.lowerBound]) }
            line = line.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }

            if line.hasPrefix("@") {
                flush()
                header = line.dropFirst().split(separator: "|", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                names = []; index = [:]; pts = []; faces = []; extra = []; decor = []
                continue
            }

            let tok = line.split(whitespaces: true)
            guard let cmd = tok.first else { continue }
            let id = header.first ?? "?"
            func num(_ i: Int) -> CGFloat {
                guard i < tok.count, let v = Double(tok[i]) else {
                    issues.append("\(id): bad number in '\(line)'")
                    return 0
                }
                return CGFloat(v)
            }
            func col(_ i: Int) -> RGB {
                guard i < tok.count, let c = RGB(hex: tok[i]) else {
                    issues.append("\(id): bad colour in '\(line)'")
                    return RGB(1, 0, 1)
                }
                return c
            }
            func ref(_ s: String) -> Int? {
                if let v = index[s] { return v }
                issues.append("\(id): unknown point '\(s)'")
                return nil
            }
            let behind = cmd.uppercased() == cmd && cmd.lowercased() != cmd

            switch cmd {
            case "p":
                guard tok.count >= 4 else { issues.append("\(id): bad point '\(line)'"); continue }
                if index[tok[1]] != nil { issues.append("\(id): duplicate point \(tok[1])") }
                index[tok[1]] = pts.count
                names.append(tok[1])
                pts.append(CGPoint(x: num(2), y: num(3)))
            case "f":
                let c = col(1)
                let ids = tok.dropFirst(2).compactMap { ref($0) }
                if ids.count < 3 { issues.append("\(id): face needs 3+ points '\(line)'") }
                faces.append(PicFace(idx: ids, color: c))
            case "e":
                if tok.count >= 3, let a = ref(tok[1]), let b = ref(tok[2]) { extra.append(PicEdge(a, b)) }
            case "c", "C":
                decor.append(Decor(kind: .dot(CGPoint(x: num(1), y: num(2)), num(3)), color: col(4), behind: behind))
            case "o", "O":
                decor.append(Decor(kind: .ring(CGPoint(x: num(1), y: num(2)), num(3), num(4)), color: col(5), behind: behind))
            case "l", "L":
                decor.append(Decor(kind: .line(CGPoint(x: num(1), y: num(2)), CGPoint(x: num(3), y: num(4)), num(5)),
                                   color: col(6), behind: behind))
            case "q", "Q":
                decor.append(Decor(kind: .curve(CGPoint(x: num(1), y: num(2)), CGPoint(x: num(3), y: num(4)),
                                                CGPoint(x: num(5), y: num(6)), num(7)),
                                   color: col(8), behind: behind))
            case "g", "G":
                let c = col(1)
                var shape: [CGPoint] = []
                var i = 2
                while i + 1 < tok.count {
                    shape.append(CGPoint(x: num(i), y: num(i + 1)))
                    i += 2
                }
                decor.append(Decor(kind: .shape(shape), color: c, behind: behind))
            default:
                issues.append("\(id): unknown command '\(cmd)'")
            }
        }
        flush()
        return (pictures, issues)
    }
}

private extension String {
    func split(whitespaces: Bool) -> [String] {
        split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
    }
}

// MARK: - Planar faces

enum PlanarFaces {
    /// Walks the planar embedding and returns every bounded face as a list of node indices.
    static func faces(points: [CGPoint], edges: [PicEdge]) -> [[Int]] {
        let n = points.count
        var adj = Array(repeating: [Int](), count: n)
        for e in edges {
            adj[e.a].append(e.b)
            adj[e.b].append(e.a)
        }
        for v in 0..<n {
            let p = points[v]
            adj[v].sort {
                atan2(points[$0].y - p.y, points[$0].x - p.x) < atan2(points[$1].y - p.y, points[$1].x - p.x)
            }
        }
        var used = Set<Int>()   // half-edge key u * n + v
        var cycles: [[Int]] = []
        for u in 0..<n {
            for v in adj[u] where !used.contains(u * n + v) {
                var cycle: [Int] = []
                var a = u, b = v
                var guardCount = 0
                while !used.contains(a * n + b) && guardCount < 4 * edges.count + 8 {
                    used.insert(a * n + b)
                    cycle.append(a)
                    let nb = adj[b]
                    guard let k = nb.firstIndex(of: a) else { break }
                    let next = nb[(k - 1 + nb.count) % nb.count]
                    a = b; b = next
                    guardCount += 1
                }
                if cycle.count >= 3 { cycles.append(cycle) }
            }
        }
        guard !cycles.isEmpty else { return [] }
        let areas = cycles.map { Geo.signedArea($0.map { points[$0] }) }
        var outer = 0
        for i in 1..<areas.count where abs(areas[i]) > abs(areas[outer]) { outer = i }
        let sign = areas[outer] > 0 ? 1.0 : -1.0
        var out: [[Int]] = []
        for (i, c) in cycles.enumerated() where i != outer {
            if Double(areas[i]) * sign < 0 && abs(areas[i]) > 1e-3 { out.append(c) }
        }
        return out
    }
}

// MARK: - Scrambling

enum Scrambler {
    /// Unit-square start positions on a ring, with the ring order chosen to tangle the threads.
    /// `difficulty` 0 picks the gentlest tangle found, 1 the hardest.
    static func ring(for pic: Picture, seed: UInt64, difficulty: Double) -> [CGPoint] {
        let n = pic.nodeCount
        var rng = SeededRNG(seed: seed)
        var found: [([Int], Int)] = []
        for _ in 0..<220 {
            var perm = Array(0..<n)
            perm.shuffle(using: &rng)
            let c = ringCrossings(perm, edges: pic.edges)
            if c > 0 { found.append((perm, c)) }
        }
        var order = Array(0..<n)
        if !found.isEmpty {
            found.sort { $0.1 < $1.1 }
            let k = Int((Double(found.count - 1) * max(0, min(1, difficulty))).rounded())
            order = found[k].0
        }
        let turn = rng.range(0, 2 * .pi)
        var out = Array(repeating: CGPoint.zero, count: n)
        for (slot, node) in order.enumerated() {
            let a = turn + 2 * .pi * Double(slot) / Double(n)
            out[node] = CGPoint(x: 0.5 + 0.42 * cos(a), y: 0.5 + 0.42 * sin(a))
        }
        return out
    }

    /// Crossings when nodes sit on a circle in `perm` order: two chords cross iff their ends interleave.
    static func ringCrossings(_ perm: [Int], edges: [PicEdge]) -> Int {
        var slot = Array(repeating: 0, count: perm.count)
        for (i, v) in perm.enumerated() { slot[v] = i }
        var c = 0
        for i in 0..<edges.count {
            let e = edges[i]
            let s1 = min(slot[e.a], slot[e.b]), s2 = max(slot[e.a], slot[e.b])
            for j in (i + 1)..<edges.count {
                let f = edges[j]
                if e.a == f.a || e.a == f.b || e.b == f.a || e.b == f.b { continue }
                let in3 = slot[f.a] > s1 && slot[f.a] < s2
                let in4 = slot[f.b] > s1 && slot[f.b] < s2
                if in3 != in4 { c += 1 }
            }
        }
        return c
    }
}
