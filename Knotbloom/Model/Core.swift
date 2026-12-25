import Foundation
import CoreGraphics

// MARK: - Colour

/// A plain sRGB colour that the model layer can carry without SwiftUI.
struct RGB: Equatable, Hashable {
    var r: Double, g: Double, b: Double, a: Double

    init(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) {
        self.r = r; self.g = g; self.b = b; self.a = a
    }

    /// Accepts RRGGBB or RRGGBBAA, with or without a leading #.
    init?(hex: String) {
        var s = hex
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6 || s.count == 8, let v = UInt64(s, radix: 16) else { return nil }
        if s.count == 6 {
            self.init(Double((v >> 16) & 0xFF) / 255, Double((v >> 8) & 0xFF) / 255, Double(v & 0xFF) / 255)
        } else {
            self.init(Double((v >> 24) & 0xFF) / 255, Double((v >> 16) & 0xFF) / 255,
                      Double((v >> 8) & 0xFF) / 255, Double(v & 0xFF) / 255)
        }
    }

    static func h(_ hex: String) -> RGB { RGB(hex: hex) ?? RGB(1, 0, 1) }

    func mix(_ o: RGB, _ t: Double) -> RGB {
        RGB(r + (o.r - r) * t, g + (o.g - g) * t, b + (o.b - b) * t, a + (o.a - a) * t)
    }
    func lighter(_ t: Double) -> RGB { mix(RGB(1, 1, 1, a), t) }
    func darker(_ t: Double) -> RGB { mix(RGB(0, 0, 0, a), t) }
    func alpha(_ v: Double) -> RGB { RGB(r, g, b, v) }
    func scaledAlpha(_ v: Double) -> RGB { RGB(r, g, b, a * v) }

    var luminance: Double { 0.2126 * r + 0.7152 * g + 0.0722 * b }

    /// Hue 0..1, saturation 0..1, value 0..1.
    var hsv: (h: Double, s: Double, v: Double) {
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        var h = 0.0
        if d > 1e-9 {
            if mx == r { h = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
            else if mx == g { h = (b - r) / d + 2 }
            else { h = (r - g) / d + 4 }
            h /= 6
            if h < 0 { h += 1 }
        }
        return (h, mx > 0 ? d / mx : 0, mx)
    }

    init(h: Double, s: Double, v: Double, a: Double = 1) {
        let hh = (h - floor(h)) * 6
        let i = Int(hh) % 6
        let f = hh - floor(hh)
        let p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f))
        switch i {
        case 0: self.init(v, t, p, a)
        case 1: self.init(q, v, p, a)
        case 2: self.init(p, v, t, a)
        case 3: self.init(p, q, v, a)
        case 4: self.init(t, p, v, a)
        default: self.init(v, p, q, a)
        }
    }

    func saturated(_ k: Double, brighter: Double = 1) -> RGB {
        let c = hsv
        return RGB(h: c.h, s: min(1, c.s * k), v: min(1, c.v * brighter), a: a)
    }
}

// MARK: - Points

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: CGPoint, s: CGFloat) -> CGPoint { CGPoint(x: a.x * s, y: a.y * s) }
    var length: CGFloat { (x * x + y * y).squareRoot() }
    var lengthSquared: CGFloat { x * x + y * y }
    func distance(to p: CGPoint) -> CGFloat { (self - p).length }
    func lerp(_ to: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: x + (to.x - x) * t, y: y + (to.y - y) * t)
    }
    var normalized: CGPoint {
        let l = length
        return l > 1e-9 ? CGPoint(x: x / l, y: y / l) : .zero
    }
    var perpendicular: CGPoint { CGPoint(x: -y, y: x) }
}

extension CGRect {
    var center: CGPoint { CGPoint(x: midX, y: midY) }
}

// MARK: - Geometry

enum Geo {
    @inline(__always)
    static func orient(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> CGFloat {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
    }

    /// True when segment ab crosses or overlaps cd. Callers skip pairs that share an endpoint.
    static func segmentsCross(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> Bool {
        let d1 = orient(c, d, a), d2 = orient(c, d, b)
        let d3 = orient(a, b, c), d4 = orient(a, b, d)
        if ((d1 > 0 && d2 < 0) || (d1 < 0 && d2 > 0)) && ((d3 > 0 && d4 < 0) || (d3 < 0 && d4 > 0)) {
            return true
        }
        let tol = 1e-7 * max(1, (b - a).lengthSquared + (d - c).lengthSquared)
        if abs(d1) <= tol && within(c, d, a) { return true }
        if abs(d2) <= tol && within(c, d, b) { return true }
        if abs(d3) <= tol && within(a, b, c) { return true }
        if abs(d4) <= tol && within(a, b, d) { return true }
        return false
    }

    @inline(__always)
    private static func within(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> Bool {
        r.x <= max(p.x, q.x) + 1e-9 && r.x >= min(p.x, q.x) - 1e-9 &&
        r.y <= max(p.y, q.y) + 1e-9 && r.y >= min(p.y, q.y) - 1e-9
    }

    static func intersection(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> CGPoint? {
        let r = b - a, s = d - c
        let den = r.x * s.y - r.y * s.x
        if abs(den) < 1e-9 { return nil }
        let t = ((c.x - a.x) * s.y - (c.y - a.y) * s.x) / den
        return CGPoint(x: a.x + r.x * t, y: a.y + r.y * t)
    }

    static func distanceToSegment(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let ab = b - a
        let l2 = ab.lengthSquared
        if l2 < 1e-12 { return p.distance(to: a) }
        var t = ((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / l2
        t = max(0, min(1, t))
        return p.distance(to: CGPoint(x: a.x + ab.x * t, y: a.y + ab.y * t))
    }

    static func signedArea(_ pts: [CGPoint]) -> CGFloat {
        guard pts.count > 2 else { return 0 }
        var s: CGFloat = 0
        for i in 0..<pts.count {
            let p = pts[i], q = pts[(i + 1) % pts.count]
            s += p.x * q.y - q.x * p.y
        }
        return s / 2
    }

    static func centroid(_ pts: [CGPoint]) -> CGPoint {
        guard !pts.isEmpty else { return .zero }
        let a = signedArea(pts)
        if abs(a) < 1e-6 {
            let sx = pts.reduce(0) { $0 + $1.x }, sy = pts.reduce(0) { $0 + $1.y }
            return CGPoint(x: sx / CGFloat(pts.count), y: sy / CGFloat(pts.count))
        }
        var cx: CGFloat = 0, cy: CGFloat = 0
        for i in 0..<pts.count {
            let p = pts[i], q = pts[(i + 1) % pts.count]
            let f = p.x * q.y - q.x * p.y
            cx += (p.x + q.x) * f
            cy += (p.y + q.y) * f
        }
        return CGPoint(x: cx / (6 * a), y: cy / (6 * a))
    }

    static func bounds(_ pts: [CGPoint]) -> CGRect {
        guard let f = pts.first else { return .zero }
        var r = CGRect(origin: f, size: .zero)
        for p in pts.dropFirst() {
            r = r.union(CGRect(origin: p, size: .zero))
        }
        return r
    }
}

// MARK: - Randomness

/// SplitMix64: tiny, fast and stable across launches, so seeded levels look the same every time.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed ^ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
    mutating func unit() -> Double { Double(next() >> 11) / Double(1 << 53) }
    mutating func range(_ lo: Double, _ hi: Double) -> Double { lo + (hi - lo) * unit() }
    mutating func int(_ n: Int) -> Int { n <= 1 ? 0 : Int(next() % UInt64(n)) }
}

func fnv1a(_ s: String) -> UInt64 {
    var h: UInt64 = 0xcbf29ce484222325
    for b in s.utf8 {
        h ^= UInt64(b)
        h = h &* 0x100000001b3
    }
    return h
}

/// Stateless hash noise in 0..1 — used for ambient particles so they need no stored state.
@inline(__always)
func hash01(_ i: Int, _ salt: Int = 0) -> Double {
    var x = UInt64(bitPattern: Int64(i &* 374761393 &+ salt &* 668265263))
    x = (x ^ (x >> 13)) &* 1274126177
    x = x ^ (x >> 16)
    return Double(x & 0xFFFFFF) / Double(0xFFFFFF)
}
