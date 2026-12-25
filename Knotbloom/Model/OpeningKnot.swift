import Foundation
import CoreGraphics

/// The opening film's knot: one closed thread of 20 dots. Twisting the petal ring against the
/// valley ring ties it (144° gives 30 crossings); untwisting to 0° frees it into a five-petal blossom.
enum OpeningKnot {
    static let count = 20
    static let tangledTwist = 144.0

    /// Per node of a petal: angle offset, radius, and which way it turns with the twist.
    private static let petal: [(da: Double, r: Double, turn: Double)] = [
        (0, 1.0, -1), (20, 0.82, -1), (36, 0.42, 1), (52, 0.82, -1),
    ]

    /// Unit-radius nodes around zero, y down. `twist` is in degrees.
    static func nodes(twist: Double) -> [CGPoint] {
        var pts: [CGPoint] = []
        pts.reserveCapacity(count)
        for j in 0..<5 {
            let th = -90 + 72 * Double(j)
            for p in petal {
                let a = (th + p.da + p.turn * twist / 2) * .pi / 180
                pts.append(CGPoint(x: p.r * cos(a), y: p.r * sin(a)))
            }
        }
        return pts
    }

    /// Crossings of the closed thread through `pts`.
    static func crossings(_ pts: [CGPoint]) -> Int {
        let n = pts.count
        var c = 0
        for i in 0..<n {
            for j in (i + 2)..<max(i + 2, n) where !(i == 0 && j == n - 1) {
                if Geo.segmentsCross(pts[i], pts[(i + 1) % n], pts[j], pts[(j + 1) % n]) { c += 1 }
            }
        }
        return c
    }

    /// Facet i is the triangle (centre, node i, node i+1) of the blossom, lit from the upper left
    /// with the centre lifted 0.35 R toward the viewer. Opacities run 0.55…1.
    static let facetAlpha: [Double] = {
        let pts = nodes(twist: 0), h = 0.35
        let lm = (0.45 * 0.45 + 0.6 * 0.6 + 0.66 * 0.66).squareRoot()
        let l = (-0.45 / lm, -0.6 / lm, 0.66 / lm)
        let d: [Double] = (0..<count).map { i in
            let a = pts[i], b = pts[(i + 1) % count]
            let u = (Double(a.x), Double(a.y), -h), v = (Double(b.x), Double(b.y), -h)
            var n = (u.1 * v.2 - u.2 * v.1, u.2 * v.0 - u.0 * v.2, u.0 * v.1 - u.1 * v.0)
            let m = (n.0 * n.0 + n.1 * n.1 + n.2 * n.2).squareRoot()
            n = (n.0 / m, n.1 / m, n.2 / m)
            if n.2 < 0 { n = (-n.0, -n.1, -n.2) }
            return n.0 * l.0 + n.1 * l.1 + n.2 * l.2
        }
        let lo = d.min() ?? 0, hi = d.max() ?? 1
        return d.map { 0.55 + 0.45 * ($0 - lo) / max(1e-9, hi - lo) }
    }()
}
