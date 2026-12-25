import SwiftUI

extension RGB {
    var color: Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a) }
    func color(_ alpha: Double) -> Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a * alpha) }
}

extension World {
    var textColor: Color { darkBackdrop ? .white : Color(red: 0.16, green: 0.15, blue: 0.14) }
    var subtextColor: Color { textColor.opacity(0.72) }
}

enum Paint {
    static func clamp01(_ x: Double) -> Double { max(0, min(1, x)) }

    static func polygon(_ pts: [CGPoint]) -> Path {
        var p = Path()
        guard let f = pts.first else { return p }
        p.move(to: f)
        for q in pts.dropFirst() { p.addLine(to: q) }
        p.closeSubpath()
        return p
    }

    static func scaled(_ pts: [CGPoint], about c: CGPoint, by k: CGFloat) -> [CGPoint] {
        pts.map { CGPoint(x: c.x + ($0.x - c.x) * k, y: c.y + ($0.y - c.y) * k) }
    }

    static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    static func sparkle(_ c: CGPoint, _ r: CGFloat, rotation: Double = 0) -> Path {
        var p = Path()
        for i in 0..<8 {
            let a = rotation + Double(i) * .pi / 4
            let rr = i % 2 == 0 ? r : r * 0.22
            let q = CGPoint(x: c.x + CGFloat(cos(a)) * rr, y: c.y + CGFloat(sin(a)) * rr)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }

    /// A brush stroke along a quadratic curve that swells in the middle and tapers at the ends.
    static func brush(_ a: CGPoint, _ c: CGPoint, _ b: CGPoint, minW: CGFloat, maxW: CGFloat) -> Path {
        let steps = 10
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let u = 1 - t
            let p = CGPoint(x: u * u * a.x + 2 * u * t * c.x + t * t * b.x,
                            y: u * u * a.y + 2 * u * t * c.y + t * t * b.y)
            let d = CGPoint(x: 2 * u * (c.x - a.x) + 2 * t * (b.x - c.x),
                            y: 2 * u * (c.y - a.y) + 2 * t * (b.y - c.y)).normalized.perpendicular
            let w = minW + (maxW - minW) * CGFloat(pow(sin(Double.pi * Double(t)), 0.6))
            left.append(p + d * (w / 2))
            right.append(p - d * (w / 2))
        }
        return polygon(left + right.reversed())
    }

    static func quad(_ a: CGPoint, _ c: CGPoint, _ b: CGPoint) -> Path {
        var p = Path()
        p.move(to: a)
        p.addQuadCurve(to: b, control: c)
        return p
    }

    static func round(_ w: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round) }

    /// Colour treatment that makes one picture belong to its world's medium.
    static func tone(_ c: RGB, _ style: ArtStyle) -> RGB {
        switch style {
        case .ink:
            let hsv = c.hsv
            if (hsv.h < 0.05 || hsv.h > 0.94) && hsv.s > 0.45 && hsv.v > 0.5 {
                return c.mix(.h("C8402F"), 0.35)
            }
            let l = pow(c.luminance, 1.25) * 0.9 + 0.06
            let ink = RGB(l, l * 0.985, l * 0.95, c.a)
            return ink.mix(c, 0.18)
        case .neon: return c.saturated(1.2, brighter: 1.06)
        case .frost: return c.mix(RGB(0.92, 0.97, 1, c.a), 0.1)
        case .constellation: return c.mix(RGB(0.8, 0.86, 1, c.a), 0.12)
        default: return c
        }
    }
}

/// Gentle idle motion for a finished picture, in picture space.
enum Animator {
    static func displace(_ p: CGPoint, _ anim: PicAnim, t: Double, bounds b: CGRect, weight w: CGFloat) -> CGPoint {
        guard w > 0.001, anim != .still else { return p }
        let cx = b.midX, cy = b.midY
        let hw = max(b.width / 2, 1), hh = max(b.height / 2, 1)
        var q = p
        func rotate(_ pt: CGPoint, about c: CGPoint, by a: Double) -> CGPoint {
            let s = CGFloat(sin(a)), co = CGFloat(cos(a))
            let d = pt - c
            return CGPoint(x: c.x + d.x * co - d.y * s, y: c.y + d.x * s + d.y * co)
        }
        switch anim {
        case .still: break
        case .sway:
            let k = pow(max(0, (b.maxY - p.y) / b.height), 1.6)
            q.x += CGFloat(sin(t * 1.3)) * 3.4 * k
        case .swim:
            let f = 0.35 + 0.65 * abs(p.x - cx) / hw
            q.y += CGFloat(sin(t * 3.0 - Double(p.x) * 0.07)) * 2.4 * f
            q.x += CGFloat(sin(t * 1.1)) * 1.2
        case .flap:
            let f = pow(abs(p.x - cx) / hw, 1.4)
            q.y += -CGFloat(sin(t * 4.0)) * 8 * f + CGFloat(sin(t * 2.0)) * 1.5
            q.x += (cx - p.x) * 0.08 * CGFloat((sin(t * 4.0) + 1) / 2) * f
        case .bob:
            q = rotate(p, about: CGPoint(x: cx, y: cy), by: sin(t * 1.3) * 0.035)
            q.y += CGFloat(sin(t * 1.8)) * 2.4
        case .breathe:
            let s = CGFloat(sin(t * 2.0))
            q.x = cx + (p.x - cx) * (1 + 0.016 * s)
            q.y = b.maxY + (p.y - b.maxY) * (1 + 0.034 * s)
        case .pulse:
            let s = CGFloat(sin(t * 2.6))
            q.x = cx + (p.x - cx) * (1 + 0.05 * s)
            q.y = b.minY + (p.y - b.minY) * (1 - 0.06 * s) - 2.5 * s
            q.x += CGFloat(sin(t * 3 + Double(p.y) * 0.12)) * 2 * max(0, (p.y - cy) / hh)
        case .spin:
            q = rotate(p, about: CGPoint(x: cx, y: cy), by: t * 0.3)
        case .twinkle:
            let s = 1 + 0.05 * CGFloat(sin(t * 3))
            q = rotate(CGPoint(x: cx + (p.x - cx) * s, y: cy + (p.y - cy) * s), about: CGPoint(x: cx, y: cy), by: sin(t * 1.5) * 0.07)
        case .hop:
            let h = abs(sin(t * 2.4))
            let squash = CGFloat(1 - h) * 0.06
            q.y = b.maxY + (p.y - b.maxY) * (1 - squash) - CGFloat(h) * 6
            q.x = cx + (p.x - cx) * (1 + squash * 0.6)
        case .pendulum:
            q = rotate(p, about: CGPoint(x: cx, y: b.minY), by: sin(t * 1.5) * 0.07)
        case .scuttle:
            q.x += CGFloat(sin(t * 2.6)) * 3.5
            q.y -= CGFloat(abs(sin(t * 5.2))) * 1.2
        case .waddle:
            q = rotate(p, about: CGPoint(x: cx, y: b.maxY), by: sin(t * 3.0) * 0.08)
        }
        return CGPoint(x: p.x + (q.x - p.x) * w, y: p.y + (q.y - p.y) * w)
    }
}
