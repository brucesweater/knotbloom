import Foundation
import CoreGraphics

/// Endless puzzles: the Daily Bloom mandala and Zen mosaics.
enum Procedural {
    static let lines: [(String, String)] = [
        ("Today, you did enough.", "今天，你已经做得够好了。"),
        ("Slow is also a speed.", "慢，也是一种速度。"),
        ("Breathe in. Breathe out. That's the whole job.", "吸气，呼气，这就是全部的任务。"),
        ("Small things, gently done, add up.", "小事，温柔地做，也会积少成多。"),
        ("You are allowed to rest.", "你可以休息一下。"),
        ("Every knot comes loose with patience.", "再紧的结，有耐心就能解开。"),
        ("The sky never hurries, and it's always on time.", "天空从不着急，却总是准时。"),
        ("Be as kind to yourself as you are to a friend.", "像对待朋友一样，对自己温柔一点。"),
        ("Something good is growing, even if you can't see it yet.", "有好的东西正在生长，即使你还看不见。"),
        ("It's okay to start again.", "重新开始，也没关系。"),
        ("Let the thoughts drift by like clouds.", "让念头像云一样飘过去。"),
        ("You made it to today. That counts.", "你走到了今天，这很了不起。"),
        ("A little light is still light.", "一点点光，也是光。"),
        ("Unclench your shoulders. There.", "放松肩膀。对，就这样。"),
        ("Not everything needs an answer today.", "不是所有事，今天都需要答案。"),
        ("Your pace is the right pace.", "你的节奏，就是对的节奏。"),
        ("Notice one beautiful thing today.", "今天，留意一件美好的小事。"),
        ("Tangles are just stories waiting to be told.", "纠结，只是还没讲完的故事。"),
        ("Water the small flowers.", "给小小的花浇点水。"),
        ("Quiet is a kind of music too.", "安静，也是一种音乐。"),
        ("Good things can be simple.", "美好的事，可以很简单。"),
    ]

    // MARK: Daily Bloom

    /// A symmetrical flower that is the same for everyone on a given day.
    static func daily(dateKey: String) -> Picture {
        var rng = SeededRNG(seed: fnv1a("daily-" + dateKey))
        let configs = [(6, 2), (5, 3), (7, 2), (4, 3), (8, 2), (5, 2)]
        let (k, rings) = configs[rng.int(configs.count)]
        let c = CGPoint(x: 50, y: 50)
        var pts = [c]
        var ring: [[Int]] = []
        let radii: [CGFloat] = rings == 2 ? [19, 46] : [14, 30, 47]
        let twist = rng.range(-0.1, 0.1)
        for (j, r) in radii.enumerated() {
            var ids: [Int] = []
            let off = j % 2 == 1 ? Double.pi / Double(k) : 0
            for i in 0..<k {
                let a = -Double.pi / 2 + 2 * Double.pi * Double(i) / Double(k) + off + twist * Double(j)
                ids.append(pts.count)
                pts.append(CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a))))
            }
            ring.append(ids)
        }
        var edges: [PicEdge] = []
        for i in 0..<k {
            edges.append(PicEdge(0, ring[0][i]))
            edges.append(PicEdge(ring[0][i], ring[0][(i + 1) % k]))
        }
        for j in 1..<rings {
            let inner = ring[j - 1], outer = ring[j]
            for i in 0..<k {
                if j % 2 == 1 {
                    edges.append(PicEdge(outer[i], inner[i]))
                    edges.append(PicEdge(outer[i], inner[(i + 1) % k]))
                } else {
                    edges.append(PicEdge(outer[i], inner[(i - 1 + k) % k]))
                    edges.append(PicEdge(outer[i], inner[i]))
                }
                // The outermost ring stays open so its triangles read as petals.
                if j < rings - 1 { edges.append(PicEdge(outer[i], outer[(i + 1) % k])) }
            }
        }
        let hue = rng.unit()
        let faces = PlanarFaces.faces(points: pts, edges: edges).map { idx -> PicFace in
            let cen = Geo.centroid(idx.map { pts[$0] })
            let d = Double(cen.distance(to: c)) / 50
            let ang = atan2(Double(cen.y - c.y), Double(cen.x - c.x))
            let alt = (Int(((ang + .pi) / (2 * .pi) * Double(k * 2)).rounded()) % 2 == 0) ? 0.0 : 0.06
            let col = RGB(h: hue + d * 0.18, s: 0.30 + d * 0.38, v: 0.98 - d * 0.10 - alt)
            return PicFace(idx: idx, color: col)
        }
        let line = lines[Int(fnv1a(dateKey) % UInt64(lines.count))]
        let decor = [
            Decor(kind: .dot(c, 4.2), color: RGB(h: hue + 0.5, s: 0.45, v: 1), behind: false),
            Decor(kind: .ring(c, 7, 0.8), color: RGB(1, 1, 1, 0.7), behind: false),
        ]
        return Picture(id: "daily-" + dateKey, nameEN: "Daily Bloom", nameZH: "每日一花",
                       lineEN: line.0, lineZH: line.1, anim: .spin,
                       points: pts, faces: faces, extraEdges: edges, decor: decor)
    }

    // MARK: Zen mosaics

    static func zen(nodes n: Int, seed: UInt64) -> Picture {
        var rng = SeededRNG(seed: seed &* 2654435761 &+ 17)
        let W: CGFloat = 100, H: CGFloat = 124
        var minD = (W * H / CGFloat(n)).squareRoot() * 0.6
        var pts: [CGPoint] = []
        var tries = 0
        while pts.count < n {
            tries += 1
            if tries % 3000 == 0 { minD *= 0.85 }
            let p = CGPoint(x: rng.range(2, Double(W) - 2), y: rng.range(2, Double(H) - 2))
            let dx = (p.x - W / 2) / (W / 2 - 2), dy = (p.y - H / 2) / (H / 2 - 2)
            if dx * dx + dy * dy > 1 { continue }
            if pts.allSatisfy({ $0.distance(to: p) >= minD }) { pts.append(p) }
        }
        let tris = delaunay(pts)
        var count: [PicEdge: Int] = [:]
        for t in tris {
            for e in [PicEdge(t.0, t.1), PicEdge(t.1, t.2), PicEdge(t.2, t.0)] { count[e, default: 0] += 1 }
        }
        var edges = count.keys.sorted { ($0.a, $0.b) < ($1.a, $1.b) }
        var interior = edges.filter { count[$0] == 2 }
        interior.shuffle(using: &rng)
        var deg = Array(repeating: 0, count: n)
        for e in edges { deg[e.a] += 1; deg[e.b] += 1 }
        let target = Int(Double(n) * 1.75 + 2)
        var removed = Set<PicEdge>()
        for e in interior where edges.count - removed.count > target {
            if deg[e.a] > 2 && deg[e.b] > 2 {
                removed.insert(e)
                deg[e.a] -= 1; deg[e.b] -= 1
            }
        }
        edges.removeAll { removed.contains($0) }

        let hue = rng.unit()
        let spread = rng.range(0.12, 0.3)
        let faces = PlanarFaces.faces(points: pts, edges: edges).map { idx -> PicFace in
            let cen = Geo.centroid(idx.map { pts[$0] })
            let t = Double((cen.x / W) * 0.6 + (cen.y / H) * 0.4)
            let col = RGB(h: hue + t * spread + rng.range(-0.02, 0.02),
                          s: rng.range(0.42, 0.62), v: rng.range(0.82, 0.97))
            return PicFace(idx: idx, color: col)
        }
        let line = lines[Int(seed % UInt64(lines.count))]
        return Picture(id: "zen-\(seed)", nameEN: "Mosaic", nameZH: "马赛克",
                       lineEN: line.0, lineZH: line.1, anim: .breathe,
                       points: pts, faces: faces, extraEdges: edges)
    }

    /// Bowyer–Watson triangulation; small inputs only.
    static func delaunay(_ pts: [CGPoint]) -> [(Int, Int, Int)] {
        let n = pts.count
        guard n >= 3 else { return [] }
        let b = Geo.bounds(pts)
        let d = max(b.width, b.height) * 20
        let c = b.center
        let all = pts + [CGPoint(x: c.x - d, y: c.y - d), CGPoint(x: c.x + d, y: c.y - d), CGPoint(x: c.x, y: c.y + d)]
        var tris: [(Int, Int, Int)] = [(n, n + 1, n + 2)]
        for i in 0..<n {
            let p = all[i]
            var keep: [(Int, Int, Int)] = []
            var boundary: [PicEdge: Int] = [:]
            for t in tris {
                if inCircumcircle(p, all[t.0], all[t.1], all[t.2]) {
                    for e in [PicEdge(t.0, t.1), PicEdge(t.1, t.2), PicEdge(t.2, t.0)] { boundary[e, default: 0] += 1 }
                } else {
                    keep.append(t)
                }
            }
            for (e, k) in boundary.sorted(by: { ($0.key.a, $0.key.b) < ($1.key.a, $1.key.b) }) where k == 1 {
                keep.append((e.a, e.b, i))
            }
            tris = keep
        }
        return tris.filter { $0.0 < n && $0.1 < n && $0.2 < n }
    }

    private static func inCircumcircle(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        let ax = a.x - p.x, ay = a.y - p.y
        let bx = b.x - p.x, by = b.y - p.y
        let cx = c.x - p.x, cy = c.y - p.y
        let det = (ax * ax + ay * ay) * (bx * cy - cx * by)
            - (bx * bx + by * by) * (ax * cy - cx * ay)
            + (cx * cx + cy * cy) * (ax * by - bx * ay)
        return Geo.orient(a, b, c) > 0 ? det > 0 : det < 0
    }
}
