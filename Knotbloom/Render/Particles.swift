import SwiftUI

/// Short-lived bursts: petals, sparks, bubbles, ink, stardust, leaves, neon and snow.
final class ParticleField {
    struct P {
        var pos: CGPoint
        var vel: CGPoint
        var life: Double
        var maxLife: Double
        var size: CGFloat
        var color: RGB
        var spin: Double
        var angle: Double
    }

    private(set) var items: [P] = []

    func burst(at c: CGPoint, count: Int, world: World, speed: CGFloat = 160) {
        var rng = SeededRNG(seed: UInt64(Date().timeIntervalSince1970 * 1000))
        let palette = Self.palette(world)
        for _ in 0..<count {
            let a = rng.range(0, 2 * .pi)
            let v = CGFloat(rng.range(0.25, 1)) * speed
            let life = rng.range(1.0, 2.2)
            items.append(P(pos: c, vel: CGPoint(x: cos(a), y: sin(a)) * v + CGPoint(x: 0, y: -40),
                           life: life, maxLife: life, size: CGFloat(rng.range(2.5, 6.5)),
                           color: palette[rng.int(palette.count)], spin: rng.range(-4, 4), angle: rng.range(0, 6.28)))
        }
        if items.count > 400 { items.removeFirst(items.count - 400) }
    }

    func step(_ dt: Double, world: World) {
        guard !items.isEmpty else { return }
        let gravity: CGFloat
        let drag: CGFloat
        switch world.style {
        case .glow: gravity = -50; drag = 1.6        // bubbles rise
        case .papercut: gravity = -20; drag = 1.2    // sparks drift up
        case .frost, .watercolor, .stainedGlass: gravity = 40; drag = 1.8
        default: gravity = 25; drag = 1.4
        }
        let f = CGFloat(exp(-Double(drag) * dt))
        for i in items.indices {
            items[i].vel = items[i].vel * f + CGPoint(x: 0, y: gravity * CGFloat(dt))
            items[i].pos = items[i].pos + items[i].vel * CGFloat(dt)
            items[i].life -= dt
            items[i].angle += items[i].spin * dt
        }
        items.removeAll { $0.life <= 0 }
    }

    func draw(_ g: GraphicsContext, world: World) {
        for p in items {
            let a = Paint.clamp01(p.life / p.maxLife * 1.5)
            let c = p.color
            switch world.style {
            case .watercolor, .stainedGlass:
                var s = g
                s.translateBy(x: p.pos.x, y: p.pos.y)
                s.rotate(by: .radians(p.angle))
                s.fill(Path(ellipseIn: CGRect(x: -p.size, y: -p.size * 0.5, width: p.size * 2, height: p.size)), with: .color(c.color(a)))
            case .glow:
                g.stroke(Paint.circle(p.pos, p.size), with: .color(c.color(0.7 * a)), style: Paint.round(1.2))
            case .ink:
                g.fill(Paint.circle(p.pos, p.size * 0.7), with: .color(c.color(0.8 * a)))
            case .frost:
                g.fill(Paint.sparkle(p.pos, p.size * 1.3, rotation: p.angle), with: .color(c.color(a)))
            default:
                g.fill(Paint.circle(p.pos, p.size * 1.8), with: .color(c.color(0.2 * a)))
                g.fill(Paint.sparkle(p.pos, p.size * 1.2, rotation: p.angle), with: .color(c.color(a)))
            }
        }
    }

    static func palette(_ w: World) -> [RGB] {
        switch w.style {
        case .watercolor: return [.h("F7B2C4"), .h("FFFFFF"), .h("FFE08A"), .h("BDE5B5")]
        case .papercut: return [.h("FFD58A"), .h("FF8A5C"), .h("FFE7A8")]
        case .glow: return [.h("BFFCF4"), .h("FFFFFF"), .h("E6D6FF")]
        case .ink: return [.h("2B2926"), .h("C8402F"), .h("6B6760")]
        case .constellation: return [.h("FFFFFF"), .h("FFF3B0"), .h("CFE3FF")]
        case .stainedGlass: return [.h("E8562A"), .h("F5B841"), .h("D9381E"), .h("8DB050")]
        case .neon: return [.h("6FF3FF"), .h("FF6EC7"), .h("FFE66E")]
        case .frost: return [.h("FFFFFF"), .h("CFEAFF"), .h("A7E3FF")]
        }
    }
}
