import SwiftUI

/// Animated, stateless world backdrops. Every moving thing is a pure function of time,
/// so nothing needs to be stored between frames.
enum Backdrop {
    static func draw(_ world: Int, in g: GraphicsContext, size: CGSize, time t: Double) {
        switch world {
        case 0: meadow(g, size, t)
        case 1: lanternTown(g, size, t)
        case 2: coral(g, size, t)
        case 3: inkMountains(g, size, t)
        case 4: starlight(g, size, t)
        case 5: autumn(g, size, t)
        case 6: neonRain(g, size, t)
        default: snow(g, size, t)
        }
    }

    // MARK: Helpers

    private static func sky(_ g: GraphicsContext, _ s: CGSize, _ stops: [(String, Double)]) {
        let grad = Gradient(stops: stops.map { Gradient.Stop(color: RGB.h($0.0).color, location: $0.1) })
        g.fill(Path(CGRect(origin: .zero, size: s)), with: .linearGradient(grad, startPoint: .zero, endPoint: CGPoint(x: 0, y: s.height)))
    }

    /// Rolling ridge made of a few sines; `waves` are (cycles across the screen, weight, phase).
    private static func ridge(_ s: CGSize, base: CGFloat, amp: CGFloat, waves: [(Double, Double, Double)],
                              shift: Double = 0, lift: CGFloat = 0) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: -10, y: s.height + 10))
        var x: CGFloat = -10
        let step = max(6, s.width / 60)
        while x <= s.width + step {
            var y = 0.0
            for w in waves { y += w.1 * sin(Double(x / s.width) * w.0 * 2 * .pi + w.2 + shift) }
            p.addLine(to: CGPoint(x: x, y: base * s.height + amp * s.height * CGFloat(y) - lift))
            x += step
        }
        p.addLine(to: CGPoint(x: s.width + 10, y: s.height + 10))
        p.closeSubpath()
        return p
    }

    private static func ridgeY(_ x: CGFloat, _ s: CGSize, base: CGFloat, amp: CGFloat, waves: [(Double, Double, Double)]) -> CGFloat {
        var y = 0.0
        for w in waves { y += w.1 * sin(Double(x / s.width) * w.0 * 2 * .pi + w.2) }
        return base * s.height + amp * s.height * CGFloat(y)
    }

    /// Mountain range with distinct peaks.
    private static func peaks(_ s: CGSize, base: CGFloat, seed: Int, count: Int, height: CGFloat) -> Path {
        var tops: [(x: CGFloat, h: CGFloat, w: CGFloat)] = []
        for i in 0..<count {
            tops.append((CGFloat(hash01(i, seed)) * s.width * 1.2 - s.width * 0.1,
                         height * s.height * CGFloat(0.55 + 0.45 * hash01(i, seed + 1)),
                         s.width * CGFloat(0.18 + 0.2 * hash01(i, seed + 2))))
        }
        var p = Path()
        p.move(to: CGPoint(x: -10, y: s.height + 10))
        var x: CGFloat = -10
        while x <= s.width + 10 {
            var h: CGFloat = 0
            for tp in tops {
                let d = abs(x - tp.x) / tp.w
                if d < 1 { h = max(h, tp.h * CGFloat(pow(Double(1 - d), 1.25))) }
            }
            h += CGFloat(sin(Double(x) * 0.09 + Double(seed))) * 2.2
            p.addLine(to: CGPoint(x: x, y: base * s.height - h))
            x += 5
        }
        p.addLine(to: CGPoint(x: s.width + 10, y: s.height + 10))
        p.closeSubpath()
        return p
    }

    private static func wrap(_ v: Double, _ m: Double) -> Double {
        let r = v.truncatingRemainder(dividingBy: m)
        return r < 0 ? r + m : r
    }

    private static func glow(_ g: GraphicsContext, _ c: CGPoint, _ r: CGFloat, _ col: RGB, _ a: Double) {
        g.fill(Paint.circle(c, r), with: .radialGradient(Gradient(colors: [col.color(a), col.color(0)]),
                                                        center: c, startRadius: 0, endRadius: r))
    }

    // MARK: 1 · Dawn Meadow

    private static func meadow(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("A9D8F0", 0), ("CDE6F2", 0.3), ("FBE1D8", 0.62), ("FFE9C9", 0.8)])
        let sun = CGPoint(x: s.width * 0.74, y: s.height * 0.56)
        glow(g, sun, s.width * 0.55, .h("FFF4D6"), 0.85)
        g.fill(Paint.circle(sun, s.width * 0.065), with: .color(RGB.h("FFF9EC").color(0.95)))

        // Clouds
        for i in 0..<4 {
            let span = Double(s.width) + 260
            let x = CGFloat(wrap(hash01(i, 3) * span + t * (4 + 3 * hash01(i, 4)), span)) - 130
            let y = s.height * CGFloat(0.08 + 0.3 * hash01(i, 5))
            let k = CGFloat(0.7 + 0.6 * hash01(i, 6))
            var cloud = Path()
            for j in 0..<4 {
                let dx = CGFloat(j) * 26 * k - 40 * k
                let r = (j == 1 || j == 2 ? 24 : 16) * k
                cloud.addEllipse(in: CGRect(x: x + dx - r, y: y - r * 0.8, width: r * 2, height: r * 1.6))
            }
            g.fill(cloud, with: .color(.white.opacity(0.55)))
        }

        let layers: [(CGFloat, CGFloat, String, [(Double, Double, Double)])] = [
            (0.60, 0.022, "C9DDB8", [(1.2, 1, 0.3), (2.7, 0.4, 1.1)]),
            (0.68, 0.028, "AED39C", [(0.9, 1, 2.0), (2.1, 0.5, 0.2)]),
            (0.77, 0.032, "93C486", [(1.4, 1, 4.1), (3.3, 0.3, 1.7)]),
            (0.88, 0.028, "7DB874", [(1.1, 1, 0.9), (2.6, 0.4, 3.0)]),
        ]
        for (i, l) in layers.enumerated() {
            let c = RGB.h(l.2)
            g.fill(ridge(s, base: l.0, amp: l.1, waves: l.3, lift: 4), with: .color(c.color(0.35)))
            g.fill(ridge(s, base: l.0, amp: l.1, waves: l.3), with: .color(c.color(0.95)))
            if i >= 2 {
                var dots = [Path(), Path(), Path()]
                for k in 0..<26 {
                    let x = CGFloat(hash01(k, 20 + i)) * s.width
                    let y = ridgeY(x, s, base: l.0, amp: l.1, waves: l.3) + CGFloat(6 + 40 * hash01(k, 30 + i))
                    let r: CGFloat = i == 3 ? 2.6 : 1.8
                    dots[k % 3].addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
                }
                g.fill(dots[0], with: .color(RGB.h("F7B2C4").color))
                g.fill(dots[1], with: .color(.white.opacity(0.9)))
                g.fill(dots[2], with: .color(RGB.h("FFE08A").color))
            }
        }

        // Dandelion seeds
        var fluff = Path()
        for i in 0..<16 {
            let span = Double(s.width) + 60
            let x = CGFloat(wrap(hash01(i, 40) * span + t * (10 + 10 * hash01(i, 41)), span)) - 30
            let y = s.height * CGFloat(0.15 + 0.6 * hash01(i, 42)) + CGFloat(sin(t * 0.6 + Double(i))) * 22
            let r: CGFloat = 5
            for k in 0..<6 {
                let a = Double(k) * .pi / 3 + t * 0.4 + Double(i)
                fluff.move(to: CGPoint(x: x, y: y))
                fluff.addLine(to: CGPoint(x: x + CGFloat(cos(a)) * r, y: y + CGFloat(sin(a)) * r))
            }
            fluff.move(to: CGPoint(x: x, y: y))
            fluff.addLine(to: CGPoint(x: x - 2, y: y + 7))
        }
        g.stroke(fluff, with: .color(.white.opacity(0.85)), style: Paint.round(0.9))
    }

    // MARK: 2 · Lantern Town

    private static func lanternTown(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("2B1B4A", 0), ("6A2C5E", 0.38), ("D9604A", 0.66), ("F4A65E", 0.82)])
        let moon = CGPoint(x: s.width * 0.22, y: s.height * 0.19)
        glow(g, moon, s.width * 0.3, .h("FFE7B8"), 0.35)
        g.fill(Paint.circle(moon, s.width * 0.085), with: .color(RGB.h("FFF1D0").color))

        // Floating sky lanterns (behind the roofs)
        for i in 0..<12 {
            let span = Double(s.height) * 1.15
            let y = s.height - CGFloat(wrap(t * (10 + 10 * hash01(i, 8)) + hash01(i, 9) * span, span))
            let x = CGFloat(hash01(i, 7)) * s.width + CGFloat(sin(t * 0.3 + Double(i))) * 16
            let sz = CGFloat(5 + 6 * hash01(i, 10))
            let a = Paint.clamp01(Double(y / (s.height * 0.25)))
            glow(g, CGPoint(x: x, y: y), sz * 3, .h("FFB547"), 0.32 * a)
            let body = CGRect(x: x - sz * 0.6, y: y - sz * 0.75, width: sz * 1.2, height: sz * 1.5)
            g.fill(Path(roundedRect: body, cornerRadius: sz * 0.4), with: .linearGradient(
                Gradient(colors: [RGB.h("FFD98A").color(a), RGB.h("F0883E").color(a)]),
                startPoint: CGPoint(x: body.midX, y: body.minY), endPoint: CGPoint(x: body.midX, y: body.maxY)))
        }

        let layers: [(CGFloat, String, CGFloat, Int)] = [(0.66, "7A3558", 0.7, 1), (0.77, "55224A", 0.9, 2), (0.9, "321536", 1.15, 3)]
        for l in layers {
            let roofs = townRoofs(s, base: l.0, scale: l.2, seed: l.3)
            var sh = g
            sh.translateBy(x: 0, y: 6)
            sh.fill(roofs.shape, with: .color(.black.opacity(0.28)))
            g.fill(roofs.shape, with: .color(RGB.h(l.1).color))
            if l.3 >= 2 {
                g.fill(roofs.windows, with: .color(RGB.h("FFC870").color(l.3 == 2 ? 0.55 : 0.8)))
            }
        }

        // Strings of lanterns
        for k in 0..<2 {
            let y0 = s.height * (k == 0 ? 0.42 : 0.55), y1 = y0 + s.height * (k == 0 ? 0.05 : -0.03)
            let a = CGPoint(x: -10, y: y0), b = CGPoint(x: s.width + 10, y: y1)
            let c = CGPoint(x: s.width / 2, y: max(y0, y1) + 60)
            g.stroke(Paint.quad(a, c, b), with: .color(RGB.h("2A1020").color(0.8)), style: Paint.round(1.2))
            for i in 0..<9 {
                let u = (CGFloat(i) + 0.5) / 9
                let p = CGPoint(x: (1 - u) * (1 - u) * a.x + 2 * u * (1 - u) * c.x + u * u * b.x,
                                y: (1 - u) * (1 - u) * a.y + 2 * u * (1 - u) * c.y + u * u * b.y)
                let sway = CGFloat(sin(t * 1.3 + Double(i) + Double(k))) * 2.5
                let q = CGPoint(x: p.x + sway, y: p.y + 12)
                glow(g, q, 13, .h("FFB547"), 0.22)
                g.fill(Path(ellipseIn: CGRect(x: q.x - 4, y: q.y - 5, width: 8, height: 10)), with: .color(RGB.h("B8433F").color(0.75)))
                g.fill(Path(CGRect(x: q.x - 2.5, y: q.y - 6, width: 5, height: 1.8)), with: .color(RGB.h("D9A866").color(0.7)))
            }
        }
    }

    private static func townRoofs(_ s: CGSize, base: CGFloat, scale k: CGFloat, seed: Int) -> (shape: Path, windows: Path) {
        var shape = Path(), windows = Path()
        var x: CGFloat = -30
        var i = 0
        while x < s.width + 30 {
            let w = (46 + 50 * CGFloat(hash01(i, seed * 11))) * k
            let h = (30 + 70 * CGFloat(hash01(i, seed * 13))) * k
            let top = base * s.height - h
            let roofH = (12 + 8 * CGFloat(hash01(i, seed * 17))) * k
            func roof(_ x0: CGFloat, _ w0: CGFloat, _ y0: CGFloat, _ rh: CGFloat) {
                var r = Path()
                r.move(to: CGPoint(x: x0 - 10 * k, y: y0 - 3 * k))
                r.addQuadCurve(to: CGPoint(x: x0 + w0 * 0.22, y: y0 - rh), control: CGPoint(x: x0 + w0 * 0.05, y: y0 - 1))
                r.addLine(to: CGPoint(x: x0 + w0 * 0.78, y: y0 - rh))
                r.addQuadCurve(to: CGPoint(x: x0 + w0 + 10 * k, y: y0 - 3 * k), control: CGPoint(x: x0 + w0 * 0.95, y: y0 - 1))
                r.closeSubpath()
                shape.addPath(r)
            }
            shape.addRect(CGRect(x: x, y: top, width: w, height: s.height - top))
            roof(x, w, top, roofH)
            if hash01(i, seed * 19) > 0.6 {
                let w2 = w * 0.6
                shape.addRect(CGRect(x: x + (w - w2) / 2, y: top - roofH - 16 * k, width: w2, height: 18 * k))
                roof(x + (w - w2) / 2, w2, top - roofH - 14 * k, roofH * 0.8)
            }
            var wy = top + 10 * k
            while wy < base * s.height + 40 && wy < s.height {
                var wx = x + 7 * k
                while wx < x + w - 10 * k {
                    if hash01(Int(wx * 3 + wy * 7), seed) > 0.55 {
                        windows.addRoundedRect(in: CGRect(x: wx, y: wy, width: 5 * k, height: 7 * k), cornerSize: CGSize(width: 2, height: 2))
                    }
                    wx += 12 * k
                }
                wy += 16 * k
            }
            x += w + (4 + 10 * CGFloat(hash01(i, seed * 23))) * k
            i += 1
        }
        return (shape, windows)
    }

    // MARK: 3 · Coral Deep

    private static func coral(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("1B8299", 0), ("0F5A75", 0.35), ("083553", 0.75), ("061F38", 1)])
        // Light rays
        for i in 0..<6 {
            let x0 = s.width * CGFloat(0.05 + 0.18 * Double(i)) + CGFloat(sin(t * 0.25 + Double(i))) * 24
            let sway = CGFloat(sin(t * 0.3 + Double(i) * 1.7)) * 40
            var ray = Path()
            ray.move(to: CGPoint(x: x0 - 18, y: 0))
            ray.addLine(to: CGPoint(x: x0 + 18, y: 0))
            ray.addLine(to: CGPoint(x: x0 + 80 + sway, y: s.height * 0.78))
            ray.addLine(to: CGPoint(x: x0 - 6 + sway, y: s.height * 0.78))
            ray.closeSubpath()
            g.fill(ray, with: .linearGradient(Gradient(colors: [.white.opacity(0.10), .white.opacity(0)]),
                                             startPoint: CGPoint(x: x0, y: 0), endPoint: CGPoint(x: x0, y: s.height * 0.78)))
        }
        // Surface shimmer
        var shimmer = Path()
        for i in 0..<5 {
            let y = CGFloat(8 + i * 11)
            shimmer.move(to: CGPoint(x: 0, y: y))
            var x: CGFloat = 0
            while x < s.width {
                x += 10
                shimmer.addLine(to: CGPoint(x: x, y: y + CGFloat(sin(Double(x) * 0.05 + t * 1.5 + Double(i))) * 3))
            }
        }
        g.stroke(shimmer, with: .color(.white.opacity(0.07)), style: Paint.round(1.5))

        g.fill(ridge(s, base: 0.85, amp: 0.02, waves: [(1.3, 1, 0.5), (3.1, 0.5, 2)]), with: .color(RGB.h("0A3A52").color))

        // Branching corals
        let corals: [(CGFloat, String, CGFloat)] = [(0.12, "1C6577", 1.0), (0.4, "21586E", 0.8), (0.74, "1C6577", 1.1), (0.93, "214E6A", 0.7)]
        for (i, c) in corals.enumerated() {
            var path = Path()
            branch(&path, from: CGPoint(x: s.width * c.0, y: s.height * 0.95), angle: -.pi / 2, len: 70 * c.2, depth: 4, seed: i * 7, t: t)
            g.stroke(path, with: .color(RGB.h(c.1).color(0.9)), style: Paint.round(5 * c.2))
        }
        // Sea fans
        for i in 0..<2 {
            let base = CGPoint(x: s.width * (i == 0 ? 0.28 : 0.6), y: s.height * 0.93)
            var fan = Path()
            for k in 0..<14 {
                let a = -.pi + Double(k) / 13 * .pi + sin(t * 0.5 + Double(i)) * 0.05
                fan.move(to: base)
                fan.addLine(to: base + CGPoint(x: cos(a), y: sin(a)) * 60)
            }
            g.stroke(fan, with: .color(RGB.h("2B7A86").color(0.45)), style: Paint.round(1.3))
        }
        // Kelp
        for i in 0..<6 {
            let x0 = s.width * CGFloat(hash01(i, 50))
            let len = s.height * CGFloat(0.25 + 0.2 * hash01(i, 51))
            var kelp = Path()
            kelp.move(to: CGPoint(x: x0, y: s.height))
            var y: CGFloat = 0
            while y < len {
                y += 12
                let k = y / len
                kelp.addLine(to: CGPoint(x: x0 + CGFloat(sin(t * 0.8 + Double(y) * 0.02 + Double(i))) * 14 * k, y: s.height - y))
            }
            g.stroke(kelp, with: .color(RGB.h("1D6B5C").color(0.7)), style: Paint.round(7))
            g.stroke(kelp, with: .color(RGB.h("2E8A70").color(0.5)), style: Paint.round(2))
        }
        g.fill(ridge(s, base: 0.94, amp: 0.015, waves: [(1.7, 1, 1.5)]), with: .color(RGB.h("062A40").color))

        // Plankton
        var dim = Path(), bright = Path()
        for i in 0..<50 {
            let x = CGFloat(wrap(hash01(i, 60) * Double(s.width) + t * 6 * (hash01(i, 61) - 0.5), Double(s.width)))
            let y = CGFloat(hash01(i, 62)) * s.height + CGFloat(sin(t * 0.4 + Double(i))) * 10
            let r: CGFloat = 1.5
            if sin(t * 1.8 + Double(i)) > 0 { bright.addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)) }
            else { dim.addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)) }
        }
        g.fill(dim, with: .color(RGB.h("9FF7EE").color(0.25)))
        g.fill(bright, with: .color(RGB.h("9FF7EE").color(0.7)))
        // Bubbles
        var bubbles = Path()
        for i in 0..<24 {
            let span = Double(s.height) + 40
            let y = s.height + 20 - CGFloat(wrap(t * (30 + 40 * hash01(i, 71)) + hash01(i, 72) * span, span))
            let x = CGFloat(hash01(i, 70)) * s.width + CGFloat(sin(t * 1.5 + Double(i))) * 6
            let r = CGFloat(2 + 4 * hash01(i, 73))
            bubbles.addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
        }
        g.stroke(bubbles, with: .color(.white.opacity(0.4)), style: Paint.round(1))
    }

    private static func branch(_ p: inout Path, from a: CGPoint, angle: Double, len: CGFloat, depth: Int, seed: Int, t: Double) {
        let sway = sin(t * 0.6 + Double(seed)) * 0.04 * Double(5 - depth)
        let b = a + CGPoint(x: cos(angle + sway), y: sin(angle + sway)) * len
        p.move(to: a)
        p.addLine(to: b)
        guard depth > 0 else { return }
        let spread = 0.35 + 0.25 * hash01(seed, depth)
        branch(&p, from: b, angle: angle - spread, len: len * 0.72, depth: depth - 1, seed: seed * 3 + 1, t: t)
        branch(&p, from: b, angle: angle + spread, len: len * 0.68, depth: depth - 1, seed: seed * 3 + 2, t: t)
    }

    // MARK: 4 · Ink Mountains

    private static func inkMountains(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        g.fill(Path(CGRect(origin: .zero, size: s)), with: .color(RGB.h("F2EBDC").color))
        g.fill(Path(CGRect(origin: .zero, size: s)), with: .radialGradient(
            Gradient(colors: [.clear, RGB.h("D8C9AC").color(0.55)]), center: CGPoint(x: s.width / 2, y: s.height * 0.45),
            startRadius: s.width * 0.35, endRadius: s.height * 0.75))
        var fibers = Path()
        for i in 0..<70 {
            let x = CGFloat(hash01(i, 80)) * s.width, y = CGFloat(hash01(i, 81)) * s.height
            let a = hash01(i, 82) * .pi
            fibers.move(to: CGPoint(x: x, y: y))
            fibers.addLine(to: CGPoint(x: x + CGFloat(cos(a)) * 9, y: y + CGFloat(sin(a)) * 9))
        }
        g.stroke(fibers, with: .color(RGB.h("C9B992").color(0.3)), style: Paint.round(0.6))

        let sun = CGPoint(x: s.width * 0.72, y: s.height * 0.16)
        g.fill(Paint.circle(sun, s.width * 0.085), with: .color(RGB.h("C8402F").color(0.22)))
        g.fill(Paint.circle(sun, s.width * 0.07), with: .color(RGB.h("C8402F").color(0.85)))

        let layers: [(CGFloat, String, Double, Int, CGFloat)] = [
            (0.50, "BDB5A6", 0.55, 4, 0.20), (0.62, "9C958A", 0.65, 5, 0.22),
            (0.76, "6E6961", 0.75, 4, 0.2), (0.92, "3C3935", 0.85, 3, 0.18),
        ]
        for (i, l) in layers.enumerated() {
            let c = RGB.h(l.1)
            let top = s.height * (l.0 - l.4)
            g.fill(peaks(s, base: l.0, seed: 90 + i * 9, count: l.3, height: l.4),
                   with: .linearGradient(Gradient(colors: [c.color(l.2), c.color(0.04)]),
                                         startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: s.height * (l.0 + 0.06))))
            // Mist band drifting in front of each range
            let span = Double(s.width) * 2
            let mx = CGFloat(wrap(t * 5 * Double(i + 1) + Double(i) * 200, span)) - s.width * 0.5
            g.fill(Path(ellipseIn: CGRect(x: mx - s.width * 0.6, y: s.height * l.0 - 26, width: s.width * 1.2, height: 46)),
                   with: .color(.white.opacity(0.32)))
        }
        // Birds
        var birds = Path()
        for i in 0..<3 {
            let span = Double(s.width) + 80
            let x = CGFloat(wrap(hash01(i, 95) * span + t * 14, span)) - 40
            let y = s.height * 0.27 + CGFloat(sin(t * 0.5 + Double(i))) * 8 + CGFloat(i) * 14
            let f = CGFloat(sin(t * 6 + Double(i))) * 3
            birds.move(to: CGPoint(x: x - 7, y: y - 2))
            birds.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: x - 3, y: y - 5 - f))
            birds.addQuadCurve(to: CGPoint(x: x + 7, y: y - 2), control: CGPoint(x: x + 3, y: y - 5 - f))
        }
        g.stroke(birds, with: .color(RGB.h("2B2926").color(0.8)), style: Paint.round(1.3))
        // Seal stamp
        let seal = CGRect(x: s.width - 44, y: s.height - 74, width: 24, height: 24)
        g.fill(Path(roundedRect: seal, cornerRadius: 3), with: .color(RGB.h("C8402F").color(0.85)))
        var mark = Path()
        mark.move(to: CGPoint(x: seal.minX + 6, y: seal.minY + 7)); mark.addLine(to: CGPoint(x: seal.maxX - 6, y: seal.minY + 7))
        mark.move(to: CGPoint(x: seal.midX, y: seal.minY + 7)); mark.addLine(to: CGPoint(x: seal.midX, y: seal.maxY - 5))
        mark.move(to: CGPoint(x: seal.minX + 7, y: seal.maxY - 9)); mark.addLine(to: CGPoint(x: seal.maxX - 7, y: seal.maxY - 9))
        g.stroke(mark, with: .color(RGB.h("F2EBDC").color(0.9)), style: Paint.round(1.6))
    }

    // MARK: 5 · Starlight

    private static func starlight(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("050817", 0), ("12123A", 0.35), ("2E1F57", 0.7), ("5A3470", 0.88), ("7A4677", 1)])
        let a = CGPoint(x: s.width * 0.05, y: s.height * 0.78), b = CGPoint(x: s.width * 1.0, y: s.height * 0.08)
        let dir = (b - a).normalized, nrm = dir.perpendicular
        let blobs: [(Double, String, Double)] = [(0.15, "8A5CC7", 0.20), (0.35, "4A6FD6", 0.16), (0.55, "C7609E", 0.13), (0.75, "6A5CD6", 0.17), (0.9, "4A8FD6", 0.12)]
        for (i, bl) in blobs.enumerated() {
            let c = a.lerp(b, CGFloat(bl.0)) + nrm * CGFloat(sin(Double(i) * 2.3) * 30)
            glow(g, c, s.width * 0.42, .h(bl.1), bl.2 * (0.85 + 0.15 * sin(t * 0.3 + Double(i))))
        }
        var buckets = [Path(), Path(), Path()]
        for i in 0..<190 {
            let u = CGFloat(hash01(i, 100))
            let off = CGFloat(hash01(i, 101) + hash01(i, 102) - 1) * s.width * 0.22
            let p = a.lerp(b, u) + nrm * off
            let r = CGFloat(0.5 + 0.8 * hash01(i, 103))
            let k = Int((sin(t * (0.6 + hash01(i, 104) * 2) + Double(i)) + 1) * 1.49)
            buckets[min(2, k)].addEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
        }
        for i in 0..<45 {
            let p = CGPoint(x: CGFloat(hash01(i, 110)) * s.width, y: CGFloat(hash01(i, 111)) * s.height * 0.85)
            let r = CGFloat(0.7 + 1.2 * hash01(i, 112))
            let k = Int((sin(t * (0.8 + hash01(i, 113) * 2) + Double(i) * 1.3) + 1) * 1.49)
            buckets[min(2, k)].addEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
        }
        g.fill(buckets[0], with: .color(.white.opacity(0.3)))
        g.fill(buckets[1], with: .color(.white.opacity(0.6)))
        g.fill(buckets[2], with: .color(.white.opacity(0.95)))
        for i in 0..<7 {
            let p = CGPoint(x: CGFloat(hash01(i, 120)) * s.width, y: CGFloat(hash01(i, 121)) * s.height * 0.6)
            let tw = 0.6 + 0.4 * sin(t * 1.4 + Double(i) * 2)
            glow(g, p, 10, .h("FFFFFF"), 0.35 * tw)
            g.fill(Paint.sparkle(p, CGFloat(4 + 2 * tw)), with: .color(.white.opacity(0.9)))
        }
        // Shooting star every nine seconds
        let period = 9.0
        let k = Int(t / period)
        let ph = t - Double(k) * period
        if ph < 1.1 {
            let start = CGPoint(x: s.width * CGFloat(0.3 + 0.6 * hash01(k, 130)), y: s.height * CGFloat(0.05 + 0.25 * hash01(k, 131)))
            let d = CGPoint(x: -0.85, y: 0.5)
            let head = start + d * CGFloat(ph / 1.1) * s.width * 0.5
            let tail = head - d * 70
            var line = Path(); line.move(to: tail); line.addLine(to: head)
            let fade = sin(ph / 1.1 * .pi)
            g.stroke(line, with: .linearGradient(Gradient(colors: [.white.opacity(0), .white.opacity(0.9 * fade)]),
                                                 startPoint: tail, endPoint: head), style: Paint.round(1.6))
        }
        // Ground with a lone tree and a lit window
        let hill = ridge(s, base: 0.93, amp: 0.025, waves: [(0.8, 1, 0.4), (2.2, 0.3, 1.0)])
        g.fill(hill, with: .color(RGB.h("0B0A1E").color))
        let tx = s.width * 0.82, ty = ridgeY(tx, s, base: 0.93, amp: 0.025, waves: [(0.8, 1, 0.4), (2.2, 0.3, 1.0)])
        g.fill(Path(CGRect(x: tx - 2.5, y: ty - 34, width: 5, height: 36)), with: .color(RGB.h("0B0A1E").color))
        var canopy = Path()
        canopy.addEllipse(in: CGRect(x: tx - 22, y: ty - 62, width: 44, height: 34))
        canopy.addEllipse(in: CGRect(x: tx - 30, y: ty - 48, width: 30, height: 22))
        canopy.addEllipse(in: CGRect(x: tx, y: ty - 50, width: 30, height: 24))
        g.fill(canopy, with: .color(RGB.h("0B0A1E").color))
        let hx = s.width * 0.16, hy = ridgeY(hx, s, base: 0.93, amp: 0.025, waves: [(0.8, 1, 0.4), (2.2, 0.3, 1.0)])
        var house = Path()
        house.addRect(CGRect(x: hx - 14, y: hy - 18, width: 28, height: 20))
        house.move(to: CGPoint(x: hx - 18, y: hy - 17)); house.addLine(to: CGPoint(x: hx, y: hy - 32)); house.addLine(to: CGPoint(x: hx + 18, y: hy - 17))
        g.fill(house, with: .color(RGB.h("0B0A1E").color))
        glow(g, CGPoint(x: hx + 4, y: hy - 9), 16, .h("FFC870"), 0.35)
        g.fill(Path(CGRect(x: hx + 1, y: hy - 12, width: 6, height: 6)), with: .color(RGB.h("FFC870").color))
    }

    // MARK: 6 · Autumn Wood

    private static func autumn(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("FCE3A2", 0), ("F6B868", 0.45), ("E9874A", 0.82), ("C9603A", 1)])
        glow(g, CGPoint(x: s.width * 0.3, y: s.height * 0.12), s.width * 0.7, .h("FFF4D0"), 0.6)
        for i in 0..<4 {
            let x0 = s.width * CGFloat(0.05 + 0.25 * Double(i))
            var shaft = Path()
            shaft.move(to: CGPoint(x: x0, y: 0))
            shaft.addLine(to: CGPoint(x: x0 + 40, y: 0))
            shaft.addLine(to: CGPoint(x: x0 + 40 + s.height * 0.45, y: s.height))
            shaft.addLine(to: CGPoint(x: x0 + s.height * 0.45, y: s.height))
            shaft.closeSubpath()
            g.fill(shaft, with: .color(.white.opacity(0.07 + 0.03 * sin(t * 0.4 + Double(i)))))
        }
        func trees(_ count: Int, seed: Int, trunk: String, alpha: Double, scale: CGFloat, base: CGFloat, colors: [String]) {
            var trunks = Path()
            var canopies = Array(repeating: Path(), count: colors.count)
            for i in 0..<count {
                let x = CGFloat(hash01(i, seed)) * s.width
                let w = (8 + 8 * CGFloat(hash01(i, seed + 1))) * scale
                let top = s.height * (base - 0.42 * CGFloat(0.7 + 0.3 * hash01(i, seed + 2)))
                trunks.addRect(CGRect(x: x - w / 2, y: top, width: w, height: s.height - top))
                for k in 0..<5 {
                    let r = (24 + 26 * CGFloat(hash01(i * 5 + k, seed + 3))) * scale
                    let dx = CGFloat(hash01(i * 5 + k, seed + 4) - 0.5) * 70 * scale
                    let dy = CGFloat(hash01(i * 5 + k, seed + 5)) * -50 * scale
                    canopies[(i + k) % colors.count].addEllipse(in: CGRect(x: x + dx - r, y: top + dy - r, width: 2 * r, height: 2 * r))
                }
            }
            g.fill(trunks, with: .color(RGB.h(trunk).color(alpha)))
            for (k, c) in colors.enumerated() { g.fill(canopies[k], with: .color(RGB.h(c).color(alpha))) }
        }
        trees(7, seed: 140, trunk: "8C4A2F", alpha: 0.32, scale: 0.8, base: 0.7, colors: ["E8823A", "F2A541", "D9623B"])
        trees(5, seed: 150, trunk: "6B3420", alpha: 0.55, scale: 1.0, base: 0.8, colors: ["D9532B", "E8823A", "F5B841"])
        g.fill(ridge(s, base: 0.89, amp: 0.02, waves: [(1.1, 1, 0.3), (2.9, 0.4, 2.1)]), with: .color(RGB.h("B5542C").color))
        var litter = [Path(), Path(), Path()]
        for i in 0..<60 {
            let x = CGFloat(hash01(i, 160)) * s.width
            let y = s.height * CGFloat(0.9 + 0.1 * hash01(i, 161))
            litter[i % 3].addEllipse(in: CGRect(x: x - 5, y: y - 2, width: 10, height: 4))
        }
        g.fill(litter[0], with: .color(RGB.h("D9381E").color(0.8)))
        g.fill(litter[1], with: .color(RGB.h("F5B841").color(0.8)))
        g.fill(litter[2], with: .color(RGB.h("8C3A1E").color(0.8)))
        // Big framing trunks
        g.fill(Path(CGRect(x: -10, y: 0, width: 36, height: s.height)), with: .color(RGB.h("4A2414").color(0.8)))
        g.fill(Path(CGRect(x: s.width - 22, y: 0, width: 34, height: s.height)), with: .color(RGB.h("4A2414").color(0.8)))
        // Falling leaves
        let leafColors = ["D9381E", "F07A2E", "F5B841", "B5542C"]
        for i in 0..<18 {
            let span = Double(s.height) + 40
            let y = CGFloat(wrap(hash01(i, 170) * span + t * (24 + 20 * hash01(i, 171)), span)) - 20
            let x = CGFloat(wrap(hash01(i, 172) * Double(s.width) + Double(sin(t * 0.7 + Double(i))) * 30 + t * 8, Double(s.width)))
            var l = g
            l.translateBy(x: x, y: y)
            l.rotate(by: .radians(t * (0.8 + hash01(i, 173)) + Double(i)))
            var leaf = Path()
            leaf.move(to: CGPoint(x: -7, y: 0))
            leaf.addQuadCurve(to: CGPoint(x: 7, y: 0), control: CGPoint(x: 0, y: -6))
            leaf.addQuadCurve(to: CGPoint(x: -7, y: 0), control: CGPoint(x: 0, y: 6))
            l.fill(leaf, with: .color(RGB.h(leafColors[i % 4]).color(0.9)))
        }
    }

    // MARK: 7 · Neon Rain

    private static func neonRain(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("0B0920", 0), ("1C1440", 0.5), ("2D1A55", 0.8), ("160F30", 1)])
        glow(g, CGPoint(x: s.width * 0.5, y: s.height * 0.78), s.width * 0.8, .h("FF6EC7"), 0.13)
        func city(base: CGFloat, color: String, seed: Int, minH: CGFloat, maxH: CGFloat, lit: Double) {
            var shape = Path(), warm = Path(), cool = Path()
            var x: CGFloat = -10
            var i = 0
            while x < s.width + 10 {
                let w = 34 + 40 * CGFloat(hash01(i, seed))
                let h = s.height * (minH + (maxH - minH) * CGFloat(hash01(i, seed + 1)))
                let top = s.height * base - h
                shape.addRect(CGRect(x: x, y: top, width: w, height: s.height - top))
                var wy = top + 8
                while wy < s.height * base {
                    var wx = x + 5
                    while wx < x + w - 6 {
                        let hv = hash01(Int(wx * 5 + wy * 3), seed)
                        let flick = sin(t * 0.7 + hv * 40) > -0.95
                        if hv > lit && flick {
                            let r = CGRect(x: wx, y: wy, width: 3.5, height: 5)
                            if hv > 0.9 { cool.addRect(r) } else { warm.addRect(r) }
                        }
                        wx += 8
                    }
                    wy += 11
                }
                x += w + 3
                i += 1
            }
            g.fill(shape, with: .color(RGB.h(color).color))
            g.fill(warm, with: .color(RGB.h("FFD27A").color(0.55)))
            g.fill(cool, with: .color(RGB.h("6FF3FF").color(0.5)))
        }
        city(base: 0.8, color: "1A1638", seed: 200, minH: 0.18, maxH: 0.42, lit: 0.62)
        city(base: 0.87, color: "100C26", seed: 210, minH: 0.12, maxH: 0.3, lit: 0.8)
        // Neon signs
        let signs: [(CGFloat, CGFloat, String, Int)] = [(0.14, 0.62, "FF6EC7", 0), (0.62, 0.58, "6FF3FF", 1), (0.82, 0.7, "FFE66E", 2), (0.36, 0.72, "B57CFF", 3)]
        let street = s.height * 0.87
        for (i, sg) in signs.enumerated() {
            let flicker = sin(t * 9 + Double(i) * 3) > -0.92 || sin(t * 0.37 + Double(i)) < 0.9
            let a = flicker ? 1.0 : 0.25
            let c = RGB.h(sg.2)
            let r = CGRect(x: s.width * sg.0, y: s.height * sg.1, width: 46, height: 22)
            let box = Path(roundedRect: r, cornerRadius: 6)
            g.stroke(box, with: .color(c.color(0.15 * a)), style: Paint.round(9))
            g.stroke(box, with: .color(c.color(0.45 * a)), style: Paint.round(3.5))
            g.stroke(box, with: .color(c.lighter(0.6).color(a)), style: Paint.round(1.3))
            var icon = Path()
            let m = CGPoint(x: r.midX, y: r.midY)
            switch sg.3 {
            case 0:
                icon.move(to: m + CGPoint(x: 0, y: 6))
                icon.addCurve(to: m + CGPoint(x: 0, y: -3), control1: m + CGPoint(x: -10, y: -1), control2: m + CGPoint(x: -5, y: -9))
                icon.addCurve(to: m + CGPoint(x: 0, y: 6), control1: m + CGPoint(x: 5, y: -9), control2: m + CGPoint(x: 10, y: -1))
            case 1:
                icon.addRect(CGRect(x: m.x - 7, y: m.y - 5, width: 11, height: 10))
                icon.addEllipse(in: CGRect(x: m.x + 3, y: m.y - 3, width: 6, height: 6))
            case 2:
                for k in 0..<3 { icon.move(to: CGPoint(x: r.minX + 9, y: r.minY + 6 + CGFloat(k) * 5)); icon.addLine(to: CGPoint(x: r.maxX - 9, y: r.minY + 6 + CGFloat(k) * 5)) }
            default:
                icon.addEllipse(in: CGRect(x: m.x - 6, y: m.y - 6, width: 12, height: 12))
            }
            g.stroke(icon, with: .color(c.lighter(0.5).color(a)), style: Paint.round(1.4))
            // Reflection on the wet street
            let rx = r.midX + CGFloat(sin(t * 2 + Double(i))) * 3
            var refl = Path()
            refl.addRect(CGRect(x: rx - 14, y: street + 4, width: 28, height: s.height - street))
            g.fill(refl, with: .linearGradient(Gradient(colors: [c.color(0.22 * a), c.color(0)]),
                                              startPoint: CGPoint(x: rx, y: street), endPoint: CGPoint(x: rx, y: s.height)))
        }
        g.fill(Path(CGRect(x: 0, y: street, width: s.width, height: s.height - street)), with: .color(RGB.h("0A0818").color(0.75)))
        // Puddle ripples
        for i in 0..<5 {
            let ph = wrap(t / 1.6 + hash01(i, 220), 1)
            let c = CGPoint(x: CGFloat(hash01(i + Int(t / 1.6) * 7, 221)) * s.width, y: street + 10 + CGFloat(hash01(i, 222)) * (s.height - street - 20))
            let rr = CGFloat(ph) * 22
            g.stroke(Path(ellipseIn: CGRect(x: c.x - rr, y: c.y - rr * 0.25, width: rr * 2, height: rr * 0.5)),
                     with: .color(.white.opacity(0.35 * (1 - ph))), style: Paint.round(1))
        }
        // Rain
        var rain = Path()
        for i in 0..<110 {
            let span = Double(s.height) + 40
            let y = CGFloat(wrap(hash01(i, 230) * span + t * (520 + 200 * hash01(i, 231)), span)) - 20
            let x = CGFloat(wrap(hash01(i, 232) * Double(s.width) * 1.2 - Double(y) * 0.2, Double(s.width) * 1.2)) - s.width * 0.1
            let l = CGFloat(12 + 10 * hash01(i, 233))
            rain.move(to: CGPoint(x: x, y: y))
            rain.addLine(to: CGPoint(x: x - l * 0.22, y: y + l))
        }
        g.stroke(rain, with: .color(RGB.h("BFD4FF").color(0.28)), style: Paint.round(1))
    }

    // MARK: 8 · Snow Cabin

    private static func snow(_ g: GraphicsContext, _ s: CGSize, _ t: Double) {
        sky(g, s, [("0B1530", 0), ("16295A", 0.45), ("2C4C84", 0.75), ("4B6FA6", 0.9)])
        var stars = [Path(), Path()]
        for i in 0..<60 {
            let p = CGPoint(x: CGFloat(hash01(i, 300)) * s.width, y: CGFloat(hash01(i, 301)) * s.height * 0.55)
            let r = CGFloat(0.6 + 0.9 * hash01(i, 302))
            stars[sin(t * 1.3 + Double(i) * 1.7) > 0 ? 0 : 1].addEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r))
        }
        g.fill(stars[0], with: .color(.white.opacity(0.9)))
        g.fill(stars[1], with: .color(.white.opacity(0.4)))
        // Aurora: thin vertical curtains, brightest at the lower hem, fading upward.
        let auroras: [(String, CGFloat, Double)] = [("6EF2C2", 0.17, 0), ("7FD6FF", 0.25, 2.1), ("B69CFF", 0.12, 4.2)]
        let slice: CGFloat = 7
        for a in auroras {
            let c = RGB.h(a.0)
            var x: CGFloat = 0
            while x < s.width {
                let xm = Double(x + slice / 2)
                let hem = s.height * a.1 + CGFloat(sin(xm * 0.008 + t * 0.22 + a.2)) * 34 + CGFloat(sin(xm * 0.021 - t * 0.37)) * 12
                let h = 70 + CGFloat(sin(xm * 0.013 + t * 0.3 + a.2 * 2)) * 34 + CGFloat(sin(xm * 0.05 + t)) * 8
                let shimmer = 0.75 + 0.25 * sin(xm * 0.09 + t * 1.4 + a.2)
                g.fill(Path(CGRect(x: x - slice / 2, y: hem - h, width: slice * 2, height: h + 8)), with: .linearGradient(
                    Gradient(stops: [.init(color: c.color(0), location: 0), .init(color: c.color(0.07 * shimmer), location: 0.55),
                                     .init(color: c.color(0.17 * shimmer), location: 0.92), .init(color: c.color(0), location: 1)]),
                    startPoint: CGPoint(x: 0, y: hem - h), endPoint: CGPoint(x: 0, y: hem + 8)))
                x += slice
            }
        }
        g.fill(peaks(s, base: 0.66, seed: 310, count: 4, height: 0.12), with: .color(RGB.h("33507E").color))
        let hills: [(CGFloat, String, [(Double, Double, Double)])] = [
            (0.72, "9DB6D8", [(0.9, 1, 0.2), (2.4, 0.3, 1.2)]),
            (0.8, "C9D9EE", [(1.2, 1, 2.2), (2.8, 0.3, 0.4)]),
            (0.91, "EAF2FB", [(0.8, 1, 1.0), (2.2, 0.3, 2.6)]),
        ]
        for (i, h) in hills.enumerated() {
            let path = ridge(s, base: h.0, amp: 0.025, waves: h.2)
            g.fill(path, with: .color(RGB.h(h.1).color))
            g.stroke(path, with: .color(.white.opacity(0.5)), style: Paint.round(1.5))
            if i == 1 {
                // Pines and the little cabin on the middle hill
                var pines = Path(), caps = Path()
                for k in 0..<8 {
                    let x = CGFloat(hash01(k, 320)) * s.width
                    let y = ridgeY(x, s, base: h.0, amp: 0.025, waves: h.2) + 4
                    let sz = CGFloat(14 + 12 * hash01(k, 321))
                    for tier in 0..<3 {
                        let ty = y - CGFloat(tier) * sz * 0.55
                        let tw = sz * (1 - CGFloat(tier) * 0.25)
                        pines.move(to: CGPoint(x: x - tw * 0.6, y: ty))
                        pines.addLine(to: CGPoint(x: x, y: ty - sz * 0.8))
                        pines.addLine(to: CGPoint(x: x + tw * 0.6, y: ty))
                        pines.closeSubpath()
                    }
                    let tip = y - 2 * sz * 0.55 - sz * 0.8
                    caps.move(to: CGPoint(x: x - 3, y: tip + 5)); caps.addLine(to: CGPoint(x: x, y: tip)); caps.addLine(to: CGPoint(x: x + 3, y: tip + 5)); caps.closeSubpath()
                }
                g.fill(pines, with: .color(RGB.h("1F3358").color(0.92)))
                g.fill(caps, with: .color(.white.opacity(0.9)))
                let cx = s.width * 0.7, cy = ridgeY(cx, s, base: h.0, amp: 0.025, waves: h.2) + 2
                g.fill(Path(CGRect(x: cx - 16, y: cy - 18, width: 32, height: 20)), with: .color(RGB.h("3B2A2A").color))
                var roof = Path()
                roof.move(to: CGPoint(x: cx - 21, y: cy - 16)); roof.addLine(to: CGPoint(x: cx, y: cy - 32)); roof.addLine(to: CGPoint(x: cx + 21, y: cy - 16)); roof.closeSubpath()
                g.fill(roof, with: .color(RGB.h("F4F8FF").color))
                glow(g, CGPoint(x: cx - 5, y: cy - 9), 22, .h("FFC870"), 0.45)
                g.fill(Path(CGRect(x: cx - 9, y: cy - 13, width: 8, height: 7)), with: .color(RGB.h("FFD27A").color))
            }
        }
        // Snowfall
        var flakes = [Path(), Path()]
        for i in 0..<90 {
            let span = Double(s.height) + 20
            let y = CGFloat(wrap(hash01(i, 330) * span + t * (18 + 30 * hash01(i, 331)), span)) - 10
            let x = CGFloat(hash01(i, 332)) * s.width + CGFloat(sin(t * 0.8 + Double(i))) * 16
            let r = CGFloat(1 + 2 * hash01(i, 333))
            flakes[i % 2].addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
        }
        g.fill(flakes[0], with: .color(.white.opacity(0.9)))
        g.fill(flakes[1], with: .color(.white.opacity(0.55)))
    }
}

/// A full-screen animated backdrop.
struct BackdropView: View {
    let world: Int
    var paused = false
    private static let epoch = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: paused || AppModel.shared.reduceMotion)) { ctx in
            Canvas(rendersAsynchronously: true) { g, size in
                Backdrop.draw(world, in: g, size: size, time: ctx.date.timeIntervalSince(Self.epoch))
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
