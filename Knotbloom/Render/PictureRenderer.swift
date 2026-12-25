import SwiftUI

/// Draws a finished (or blooming) picture in its world's medium.
enum PictureRenderer {
    struct Options {
        var faceReveal: (Int) -> CGFloat = { _ in 1 }
        var decorAlpha: CGFloat = 1
        var outlineAlpha: CGFloat = 1
        var animWeight: CGFloat = 1
        var opacity: Double = 1
        /// Constellation pictures keep their stars after blooming.
        var starAlpha: CGFloat = 1
    }

    static func draw(_ pic: Picture, style: ArtStyle, world: World, in gc: GraphicsContext,
                     transform tf: PicTransform, time: Double,
                     override: [CGPoint]? = nil, options o: Options = Options()) {
        var g = gc
        g.opacity = o.opacity
        let b = pic.bounds
        func place(_ p: CGPoint) -> CGPoint {
            tf.map(Animator.displace(p, pic.anim, t: time, bounds: b, weight: o.animWeight))
        }
        let pts = override ?? pic.points.map(place)
        let unitW = max(0.6, tf.scale)

        // Decor behind the faces.
        if o.decorAlpha > 0.01 {
            for d in pic.decor where d.behind { drawDecor(d, style: style, g: g, place: place, unit: unitW, alpha: o.decorAlpha) }
        }

        // Paper-cut: one soft shadow under the whole picture.
        if style == .papercut {
            var s = g
            s.translateBy(x: 2.4 * unitW / 3, y: 3.4 * unitW / 3)
            for (i, f) in pic.faces.enumerated() {
                let r = o.faceReveal(i)
                guard r > 0.01 else { continue }
                let poly = facePoints(f, pts, reveal: r)
                s.fill(Paint.polygon(poly), with: .color(.black.opacity(0.30 * Double(min(1, r)))))
            }
        }

        for (i, f) in pic.faces.enumerated() {
            let r = o.faceReveal(i)
            guard r > 0.01 else { continue }
            drawFace(f, index: i, pts: pts, reveal: r, style: style, world: world, g: g, unit: unitW, time: time)
        }

        // Outlines (the threads, now resting).
        if o.outlineAlpha > 0.01 {
            drawOutlines(pic, pts: pts, style: style, world: world, g: g, unit: unitW, alpha: o.outlineAlpha, time: time)
        }

        if o.decorAlpha > 0.01 {
            for d in pic.decor where !d.behind { drawDecor(d, style: style, g: g, place: place, unit: unitW, alpha: o.decorAlpha) }
        }

        if style == .constellation && o.starAlpha > 0.01 {
            for (i, p) in pts.enumerated() {
                let tw = 0.7 + 0.3 * sin(time * 2.3 + Double(i) * 1.7)
                var s = g
                s.opacity = o.opacity * Double(o.starAlpha) * tw
                let r = max(2.2, unitW * 1.3)
                s.fill(Paint.circle(p, r * 2.4), with: .radialGradient(Gradient(colors: [.white.opacity(0.55), .white.opacity(0)]),
                                                                       center: p, startRadius: 0, endRadius: r * 2.4))
                s.fill(Paint.sparkle(p, r * 1.6, rotation: time * 0.3), with: .color(.white))
            }
        }

        if style == .frost && o.decorAlpha > 0.01 {
            for (i, f) in pic.faces.enumerated() where i % 2 == 0 {
                let c = Geo.centroid(f.idx.map { pts[$0] })
                let tw = max(0, sin(time * 1.7 + Double(i) * 2.1))
                var s = g
                s.opacity = o.opacity * Double(o.decorAlpha) * tw
                s.fill(Paint.sparkle(c + CGPoint(x: unitW * 3, y: -unitW * 2), max(2, unitW * 2.2)), with: .color(.white))
            }
        }
    }

    private static func facePoints(_ f: PicFace, _ pts: [CGPoint], reveal r: CGFloat) -> [CGPoint] {
        let poly = f.idx.map { pts[$0] }
        if r >= 0.999 { return poly }
        // Ease-out-back so each pane pops gently into place.
        let x = Double(min(1, r))
        let c1 = 1.5, c3 = c1 + 1
        let k = 1 + c3 * pow(x - 1, 3) + c1 * pow(x - 1, 2)
        return Paint.scaled(poly, about: Geo.centroid(poly), by: CGFloat(0.35 + 0.65 * k))
    }

    private static func drawFace(_ f: PicFace, index i: Int, pts: [CGPoint], reveal r: CGFloat, style: ArtStyle,
                                 world: World, g: GraphicsContext, unit: CGFloat, time: Double) {
        let poly = facePoints(f, pts, reveal: r)
        let path = Paint.polygon(poly)
        let a = Double(min(1, r))
        let jitter = (hash01(i, 77) - 0.5) * 0.09
        var c = Paint.tone(f.color, style)
        c = jitter > 0 ? c.lighter(jitter) : c.darker(-jitter)
        let bb = Geo.bounds(poly)
        let cen = Geo.centroid(poly)

        switch style {
        case .watercolor:
            g.fill(path, with: .color(c.lighter(0.04).color(0.9 * a)))
            g.fill(Paint.polygon(Paint.scaled(poly, about: cen, by: 0.68)), with: .color(c.lighter(0.35).color(0.32 * a)))
            g.stroke(path, with: .color(c.darker(0.22).color(0.35 * a)), style: Paint.round(max(0.8, unit * 0.35)))
        case .papercut:
            g.fill(path, with: .color(c.color(a)))
            g.fill(path, with: .linearGradient(Gradient(colors: [.white.opacity(0.10 * a), .clear]),
                                              startPoint: CGPoint(x: bb.minX, y: bb.minY), endPoint: CGPoint(x: bb.midX, y: bb.maxY)))
        case .glow:
            g.fill(path, with: .linearGradient(Gradient(colors: [c.lighter(0.28).color(0.92 * a), c.darker(0.12).color(0.85 * a)]),
                                              startPoint: CGPoint(x: bb.midX, y: bb.minY), endPoint: CGPoint(x: bb.midX, y: bb.maxY)))
        case .ink:
            let rad = max(bb.width, bb.height) * 0.7
            let wash = 0.06 + 0.16 * c.luminance
            g.fill(path, with: .radialGradient(Gradient(colors: [c.lighter(wash).color(0.7 * a), c.color(0.95 * a)]),
                                              center: cen, startRadius: 0, endRadius: max(rad, 1)))
        case .constellation:
            let rad = max(bb.width, bb.height) * 0.75
            g.fill(path, with: .color(c.color(0.26 * a)))
            g.fill(path, with: .radialGradient(Gradient(colors: [c.lighter(0.3).color(0.45 * a), c.color(0.05 * a)]),
                                              center: cen, startRadius: 0, endRadius: max(rad, 1)))
        case .stainedGlass:
            let glass = c.saturated(1.12, brighter: 1.04)
            g.fill(path, with: .color(glass.color(a)))
            let shimmer = 0.22 + 0.1 * sin(time * 0.8 + Double(i))
            g.fill(path, with: .linearGradient(Gradient(colors: [.white.opacity(shimmer * a), .white.opacity(0)]),
                                              startPoint: CGPoint(x: bb.minX, y: bb.minY), endPoint: cen))
        case .neon:
            g.fill(path, with: .color(RGB.h("120E26").color(0.82 * a)))
            g.fill(path, with: .color(c.color(0.34 * a)))
            g.stroke(path, with: .color(c.color(0.16 * a)), style: Paint.round(max(3, unit * 2.2)))
            g.stroke(path, with: .color(c.lighter(0.35).color(0.95 * a)), style: Paint.round(max(1, unit * 0.45)))
        case .frost:
            let lift = 0.12 + 0.3 * c.luminance
            g.fill(path, with: .linearGradient(Gradient(colors: [c.lighter(lift).color(0.96 * a), c.color(0.94 * a)]),
                                              startPoint: CGPoint(x: bb.minX, y: bb.minY), endPoint: CGPoint(x: bb.maxX, y: bb.maxY)))
        }
    }

    private static func drawOutlines(_ pic: Picture, pts: [CGPoint], style: ArtStyle, world: World,
                                     g: GraphicsContext, unit: CGFloat, alpha: CGFloat, time: Double) {
        let a = Double(alpha)
        var lines = Path()
        for e in pic.edges {
            lines.move(to: pts[e.a])
            lines.addLine(to: pts[e.b])
        }
        switch style {
        case .watercolor:
            g.stroke(lines, with: .color(world.thread.color(0.22 * a)), style: Paint.round(max(0.7, unit * 0.25)))
        case .papercut:
            g.stroke(lines, with: .color(.black.opacity(0.16 * a)), style: Paint.round(max(0.6, unit * 0.22)))
        case .glow:
            g.stroke(lines, with: .color(world.thread.color(0.16 * a)), style: Paint.round(max(3, unit * 1.6)))
            g.stroke(lines, with: .color(world.thread.lighter(0.5).color(0.85 * a)), style: Paint.round(max(0.8, unit * 0.32)))
        case .ink:
            for e in pic.edges {
                let p = pts[e.a], q = pts[e.b]
                g.fill(Paint.brush(p, p.lerp(q, 0.5), q, minW: 0.3, maxW: max(1.2, unit * 0.7)),
                       with: .color(world.thread.color(0.75 * a)))
            }
        case .constellation:
            g.stroke(lines, with: .color(world.thread.color(0.14 * a)), style: Paint.round(max(3, unit * 1.4)))
            g.stroke(lines, with: .color(world.thread.color(0.85 * a)), style: Paint.round(max(0.7, unit * 0.28)))
        case .stainedGlass:
            g.stroke(lines, with: .color(world.thread.color(a)), style: Paint.round(max(1.6, unit * 0.95)))
            g.stroke(lines, with: .color(RGB.h("E8B04B").color(0.28 * a)), style: Paint.round(max(0.5, unit * 0.18)))
        case .neon:
            break
        case .frost:
            g.stroke(lines, with: .color(RGB.h("9FD8FF").color(0.25 * a)), style: Paint.round(max(2.5, unit * 1.2)))
            g.stroke(lines, with: .color(.white.opacity(0.85 * a)), style: Paint.round(max(0.6, unit * 0.25)))
        }
    }

    private static func drawDecor(_ d: Decor, style: ArtStyle, g: GraphicsContext, place: (CGPoint) -> CGPoint,
                                  unit: CGFloat, alpha: CGFloat) {
        let c = Paint.tone(d.color, style)
        let a = Double(alpha)
        let glow = style == .neon || style == .glow
        switch d.kind {
        case .dot(let p, let r):
            let pp = place(p)
            if glow { g.fill(Paint.circle(pp, r * unit * 1.45), with: .color(c.color(0.14 * a))) }
            g.fill(Paint.circle(pp, r * unit), with: .color(c.color(a)))
        case .ring(let p, let r, let w):
            let path = Paint.circle(place(p), r * unit)
            if glow { g.stroke(path, with: .color(c.color(0.2 * a)), style: Paint.round(w * unit * 2.4)) }
            g.stroke(path, with: .color(c.color(a)), style: Paint.round(max(0.5, w * unit * 0.8)))
        case .line(let p, let q, let w):
            var path = Path()
            path.move(to: place(p)); path.addLine(to: place(q))
            if style == .ink {
                g.fill(Paint.brush(place(p), place(p).lerp(place(q), 0.5), place(q), minW: 0.3, maxW: max(0.8, w * unit * 1.1)),
                       with: .color(c.color(a)))
            } else {
                if glow { g.stroke(path, with: .color(c.color(0.2 * a)), style: Paint.round(w * unit * 2.6)) }
                g.stroke(path, with: .color(c.color(a)), style: Paint.round(max(0.5, w * unit * 0.8)))
            }
        case .curve(let p, let k, let q, let w):
            let path = Paint.quad(place(p), place(k), place(q))
            if glow { g.stroke(path, with: .color(c.color(0.2 * a)), style: Paint.round(w * unit * 2.6)) }
            g.stroke(path, with: .color(c.color(a)), style: Paint.round(max(0.5, w * unit * 0.8)))
        case .shape(let pts):
            let path = Paint.polygon(pts.map(place))
            if glow { g.stroke(path, with: .color(c.color(0.18 * a)), style: Paint.round(unit * 1.6)) }
            g.fill(path, with: .color(c.color(a)))
        }
    }
}
