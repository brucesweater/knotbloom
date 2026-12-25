import SwiftUI

/// Draws a knot while it is being untangled, then hands over to PictureRenderer as it blooms.
enum PuzzleRenderer {
    static func draw(_ e: PuzzleEngine, in g: GraphicsContext, reduceMotion: Bool) {
        let w = e.world
        let style = w.style
        let pts = e.points
        let n = e.n

        if e.phase == .playing {
            drawThreads(e, pts: pts, g: g, alpha: 1)
            drawKnots(e, g: g)
            for i in 0..<n { drawNode(i, e: e, at: pts[i], g: g, alpha: 1) }
            return
        }

        // Blooming.
        let rt = e.revealTime
        let glideEnd = 1.05 + Double(n) * 0.018 + 0.02
        let threadAlpha = 1 - Paint.clamp01((rt - 1.0) / 0.7)
        let pic = e.picture
        let center = pic.bounds.center
        let maxD = pic.faces.map { pic.faceCentroid($0).distance(to: center) }.max() ?? 1
        let reveal: (Int) -> CGFloat = { i in
            let d = pic.faceCentroid(pic.faces[i]).distance(to: center) / max(maxD, 1)
            let delay = 0.8 + Double(d) * 0.6
            return CGFloat(Paint.clamp01((rt - delay) / 0.5))
        }
        var opts = PictureRenderer.Options()
        opts.faceReveal = reveal
        opts.decorAlpha = CGFloat(Paint.clamp01((rt - 1.55) / 0.55))
        opts.outlineAlpha = CGFloat(Paint.clamp01((rt - 1.1) / 0.6))
        opts.animWeight = reduceMotion ? 0 : CGFloat(Paint.clamp01((rt - glideEnd - 0.4) / 1.2))
        opts.starAlpha = CGFloat(Paint.clamp01((rt - 1.3) / 0.6))
        let override: [CGPoint]? = rt < glideEnd ? pts : nil

        if threadAlpha > 0.01 { drawThreads(e, pts: pts, g: g, alpha: threadAlpha) }
        PictureRenderer.draw(pic, style: style, world: w, in: g, transform: e.revealTransform,
                             time: e.time, override: override, options: opts)
        let nodeAlpha = 1 - Paint.clamp01((rt - 1.2) / 0.5)
        if nodeAlpha > 0.01 {
            for i in 0..<n { drawNode(i, e: e, at: pts[i], g: g, alpha: nodeAlpha) }
        }
    }

    // MARK: Threads

    private static func drawThreads(_ e: PuzzleEngine, pts: [CGPoint], g: GraphicsContext, alpha: Double) {
        let w = e.world
        for (k, ed) in e.edges.enumerated() {
            let a = pts[ed.a], b = pts[ed.b]
            let tangled = e.phase == .playing && e.tangled[k]
            var amp = e.pluckAmp[k] * CGFloat(sin(Double(e.pluckPhase[k])))
            if tangled { amp += CGFloat(sin(e.time * 19 + Double(k) * 1.3)) * 0.7 }
            let mid = a.lerp(b, 0.5)
            let ctrl = mid + (b - a).normalized.perpendicular * (amp * 2)
            thread(a, ctrl, b, index: k, tangled: tangled, world: w, g: g, alpha: alpha)
        }
    }

    static func thread(_ a: CGPoint, _ c: CGPoint, _ b: CGPoint, index k: Int, tangled: Bool, world w: World,
                       g: GraphicsContext, alpha: Double) {
        let path = Paint.quad(a, c, b)
        let col = tangled ? w.tangle : w.thread
        switch w.style {
        case .watercolor:
            g.stroke(path, with: .color(.white.opacity(0.45 * alpha)), style: Paint.round(7))
            g.stroke(path, with: .color(col.color(0.92 * alpha)), style: Paint.round(tangled ? 2.6 : 3))
        case .papercut:
            var s = g
            s.translateBy(x: 1.4, y: 2.4)
            s.stroke(path, with: .color(.black.opacity(0.32 * alpha)), style: Paint.round(3))
            g.stroke(path, with: .color(col.color(alpha)), style: Paint.round(2.6))
        case .glow:
            g.stroke(path, with: .color(col.color(0.10 * alpha)), style: Paint.round(11))
            g.stroke(path, with: .color(col.color(0.24 * alpha)), style: Paint.round(5))
            g.stroke(path, with: .color(col.lighter(0.55).color(alpha)), style: Paint.round(1.8))
        case .ink:
            g.fill(Paint.brush(a, c, b, minW: 0.8, maxW: tangled ? 3.4 : 4.6), with: .color(col.color(0.9 * alpha)))
        case .constellation:
            g.stroke(path, with: .color(col.color(0.14 * alpha)), style: Paint.round(6))
            g.stroke(path, with: .color(col.color(0.9 * alpha)), style: Paint.round(1.4))
        case .stainedGlass:
            g.stroke(path, with: .color(col.color(alpha)), style: Paint.round(4.2))
            g.stroke(path, with: .color(RGB.h("F5B841").color((tangled ? 0.2 : 0.55) * alpha)), style: Paint.round(1.1))
        case .neon:
            let tube = tangled ? w.tangle : (k % 2 == 0 ? w.thread : w.accent)
            g.stroke(path, with: .color(tube.color(0.12 * alpha)), style: Paint.round(10))
            g.stroke(path, with: .color(tube.color(0.32 * alpha)), style: Paint.round(4.5))
            g.stroke(path, with: .color(tube.lighter(0.6).color(alpha)), style: Paint.round(1.7))
        case .frost:
            g.stroke(path, with: .color(RGB.h("9FD8FF").color(0.22 * alpha)), style: Paint.round(7))
            g.stroke(path, with: .color(col.color(alpha)), style: Paint.round(2.2))
        }
    }

    private static func drawKnots(_ e: PuzzleEngine, g: GraphicsContext) {
        let pulse = CGFloat(1 + 0.25 * sin(e.time * 5))
        let c = e.world.tangle
        for p in e.knots {
            g.fill(Paint.circle(p, 8 * pulse), with: .color(c.color(0.18)))
            g.fill(Paint.circle(p, 3.2), with: .color(c.color(0.95)))
        }
    }

    // MARK: Nodes

    private static func drawNode(_ i: Int, e: PuzzleEngine, at p: CGPoint, g: GraphicsContext, alpha: Double) {
        let lift = e.lift[i]
        let r: CGFloat = 10 * (1 + 0.35 * lift)
        var s = g
        s.opacity = alpha
        if lift > 0.02 {
            s.fill(Paint.circle(p, r * 2.4), with: .color(e.world.accent.color(0.16 * Double(lift))))
        }
        if e.hintNode == i {
            let k = CGFloat(e.hintAge.truncatingRemainder(dividingBy: 1.2) / 1.2)
            s.stroke(Paint.circle(p, r + 6 + 18 * k), with: .color(e.world.accent.color(Double(1 - k))), style: Paint.round(2))
        }
        if e.phase == .playing && e.nodeTangled[i] {
            s.stroke(Paint.circle(p, r + 4), with: .color(e.world.tangle.color(0.8)), style: Paint.round(2))
        }
        node(at: p, r: r, world: e.world, time: e.time, index: i, g: s)
    }

    static func node(at p: CGPoint, r: CGFloat, world w: World, time: Double, index i: Int, g: GraphicsContext) {
        switch w.style {
        case .watercolor:
            g.fill(Paint.circle(p, r + 4), with: .color(.white.opacity(0.4)))
            g.fill(Paint.circle(p, r), with: .radialGradient(
                Gradient(colors: [.white, RGB.h("DDF3E2").color, w.thread.lighter(0.25).color]),
                center: p + CGPoint(x: -r * 0.35, y: -r * 0.4), startRadius: 0, endRadius: r * 1.3))
            g.stroke(Paint.circle(p, r), with: .color(w.thread.darker(0.2).color(0.6)), style: Paint.round(1.2))
            g.fill(Paint.circle(p + CGPoint(x: -r * 0.35, y: -r * 0.38), r * 0.22), with: .color(.white))
        case .papercut:
            g.fill(Paint.circle(p, r * 2.6), with: .radialGradient(Gradient(colors: [RGB.h("FFB547").color(0.35), .clear]),
                                                                  center: p, startRadius: 0, endRadius: r * 2.6))
            let body = CGRect(x: p.x - r * 0.8, y: p.y - r * 0.95, width: r * 1.6, height: r * 1.9)
            var sh = g
            sh.translateBy(x: 1.2, y: 2)
            sh.fill(Path(roundedRect: body, cornerRadius: r * 0.7), with: .color(.black.opacity(0.3)))
            g.fill(Path(roundedRect: body, cornerRadius: r * 0.7), with: .linearGradient(
                Gradient(colors: [RGB.h("FF6A4D").color, RGB.h("D93030").color]),
                startPoint: CGPoint(x: body.minX, y: body.midY), endPoint: CGPoint(x: body.maxX, y: body.midY)))
            g.fill(Path(CGRect(x: p.x - r * 0.5, y: body.minY - 1.5, width: r, height: 3)), with: .color(RGB.h("FFD58A").color))
            g.fill(Path(CGRect(x: p.x - r * 0.5, y: body.maxY - 1.5, width: r, height: 3)), with: .color(RGB.h("FFD58A").color))
            g.fill(Paint.circle(p, r * 0.35), with: .color(RGB.h("FFE7A8").color(0.8)))
        case .glow:
            g.fill(Paint.circle(p, r * 2.4), with: .radialGradient(Gradient(colors: [w.thread.color(0.4), .clear]),
                                                                  center: p, startRadius: 0, endRadius: r * 2.4))
            g.fill(Paint.circle(p, r * 0.9), with: .radialGradient(
                Gradient(colors: [.white, RGB.h("F3E8FF").color, RGB.h("BBA8F0").color]),
                center: p + CGPoint(x: -r * 0.3, y: -r * 0.3), startRadius: 0, endRadius: r * 1.1))
            g.fill(Paint.circle(p + CGPoint(x: -r * 0.3, y: -r * 0.32), r * 0.18), with: .color(.white))
        case .ink:
            let ink = w.node.color
            g.fill(Paint.circle(p, r * 0.85), with: .color(ink))
            for k in 0..<3 {
                let a = Double(k) * 2.1 + Double(i)
                g.fill(Paint.circle(p + CGPoint(x: cos(a), y: sin(a)) * (r * 0.32), r * 0.62), with: .color(w.node.color(0.45)))
            }
        case .constellation:
            let tw = 0.8 + 0.2 * sin(time * 3 + Double(i))
            g.fill(Paint.circle(p, r * 2.6), with: .radialGradient(Gradient(colors: [Color.white.opacity(0.55 * tw), .clear]),
                                                                  center: p, startRadius: 0, endRadius: r * 2.6))
            g.fill(Paint.sparkle(p, r * 1.5, rotation: .pi / 4 * sin(time * 0.4 + Double(i))), with: .color(.white))
            g.fill(Paint.circle(p, r * 0.42), with: .color(.white))
        case .stainedGlass:
            g.fill(Paint.circle(p, r), with: .radialGradient(
                Gradient(colors: [RGB.h("FFE9A8").color, RGB.h("F5B841").color, RGB.h("C9851F").color]),
                center: p + CGPoint(x: -r * 0.3, y: -r * 0.35), startRadius: 0, endRadius: r * 1.2))
            g.stroke(Paint.circle(p, r), with: .color(w.thread.color), style: Paint.round(2.6))
            g.fill(Paint.circle(p + CGPoint(x: -r * 0.32, y: -r * 0.35), r * 0.2), with: .color(.white.opacity(0.85)))
        case .neon:
            let ring = Paint.circle(p, r * 0.75)
            g.stroke(ring, with: .color(w.accent.color(0.16)), style: Paint.round(8))
            g.stroke(ring, with: .color(w.accent.color(0.45)), style: Paint.round(3.6))
            g.stroke(ring, with: .color(w.accent.lighter(0.6).color), style: Paint.round(1.6))
            g.fill(Paint.circle(p, r * 0.22), with: .color(.white))
        case .frost:
            g.fill(Paint.circle(p, r * 1.5), with: .radialGradient(Gradient(colors: [Color.white.opacity(0.45), .clear]),
                                                                  center: p, startRadius: 0, endRadius: r * 1.5))
            var flake = Path()
            for k in 0..<6 {
                let a = Double(k) * .pi / 3 + time * 0.2
                flake.move(to: p)
                flake.addLine(to: p + CGPoint(x: cos(a), y: sin(a)) * (r * 1.05))
            }
            g.stroke(flake, with: .color(.white), style: Paint.round(1.8))
            g.fill(Paint.circle(p, r * 0.32), with: .color(.white))
        }
    }
}
