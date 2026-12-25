// Renders one bloomed Knotbloom picture in its world's medium as a transparent PNG, using the
// app's own PictureRenderer (compiled for macOS with Model/, Data/ and Render/Paint+PictureRenderer).
//
//   picture <picture-id> <out.png> <height-px> [--outline 0..1] [--dots]
import SwiftUI
import ImageIO
import UniformTypeIdentifiers

/// Same as the app's PicTransform (Game/PuzzleEngine.swift), which is not compiled here.
struct PicTransform: Equatable {
    var center: CGPoint
    var picCenter: CGPoint
    var scale: CGFloat
    func map(_ p: CGPoint) -> CGPoint {
        CGPoint(x: center.x + (p.x - picCenter.x) * scale, y: center.y + (p.y - picCenter.y) * scale)
    }
}

let args = CommandLine.arguments
guard args.count >= 4, let height = Double(args[3]) else {
    print("usage: picture <picture-id> <out.png> <height-px> [--outline a] [--dots]")
    exit(2)
}
// "daily-YYYY-MM-DD" renders that day's Daily Bloom in its world, exactly as the app picks them.
let world: World
let pic: Picture
if args[1].hasPrefix("daily-") {
    let key = String(args[1].dropFirst(6))
    pic = Procedural.daily(dateKey: key)
    world = WorldList.all[Int(fnv1a("world-" + key) % UInt64(WorldList.all.count))]
} else {
    guard let found = Catalog.shared.picture(id: args[1]) else { print("no picture \(args[1])"); exit(1) }
    world = WorldList.all[found.world]
    pic = found.picture
}
var outline: CGFloat = 1
if let i = args.firstIndex(of: "--outline"), i + 1 < args.count { outline = CGFloat(Double(args[i + 1]) ?? 1) }
let dots = args.contains("--dots")

let b = pic.bounds
let pad = 0.08
let scale = height * (1 - 2 * pad) / Double(b.height)
let width = Double(b.width) * scale / (1 - 2 * pad)
let size = CGSize(width: width.rounded(), height: height.rounded())

let view = Canvas { g, sz in
    let tf = PicTransform(center: CGPoint(x: sz.width / 2, y: sz.height / 2), picCenter: CGPoint(x: b.midX, y: b.midY), scale: scale)
    var o = PictureRenderer.Options()
    o.outlineAlpha = outline
    PictureRenderer.draw(pic, style: world.style, world: world, in: g, transform: tf, time: 0, options: o)
    if dots {
        for p in pic.points {
            let q = tf.map(p)
            let r = max(3, scale * 1.1)
            g.fill(Path(ellipseIn: CGRect(x: q.x - r, y: q.y - r, width: 2 * r, height: 2 * r)), with: .color(.white.opacity(0.95)))
        }
    }
}
.frame(width: size.width, height: size.height)

let img: CGImage? = MainActor.assumeIsolated {
    let r = ImageRenderer(content: view)
    r.scale = 1
    r.isOpaque = false
    return r.cgImage
}
guard let cg = img else { print("render failed"); exit(1) }
let url = URL(fileURLWithPath: args[2]) as CFURL
let dest = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, cg, nil)
CGImageDestinationFinalize(dest)
print("\(args[2]) \(cg.width)x\(cg.height) \(world.nameEN) / \(pic.nameEN)")
