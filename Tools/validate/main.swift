// Checks every authored picture and renders a contact sheet.
// Build + run with Tools/validate.sh (compiles the app's Model and Data files for macOS).

import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Tools/out"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

var problems: [String] = Catalog.shared.issues
var report: [String] = []

for w in WorldList.all {
    report.append("== \(w.id + 1) \(w.nameEN)")
    for (i, p) in w.pictures.enumerated() {
        let n = p.nodeCount, e = p.edges.count
        let tc = p.targetCrossings()
        if tc > 0 { problems.append("\(p.id): \(tc) crossings in the finished picture") }
        // Nodes resting on other threads in the finished picture.
        for v in 0..<n {
            for ed in p.edges where ed.a != v && ed.b != v {
                if Geo.distanceToSegment(p.points[v], p.points[ed.a], p.points[ed.b]) < 1.2 {
                    problems.append("\(p.id): point \(p.pointNames[v]) sits on thread \(p.pointNames[ed.a])-\(p.pointNames[ed.b])")
                }
            }
        }
        // Lonely nodes and connectivity.
        var deg = Array(repeating: 0, count: n)
        for ed in p.edges { deg[ed.a] += 1; deg[ed.b] += 1 }
        for v in 0..<n where deg[v] == 0 { problems.append("\(p.id): point \(p.pointNames[v]) has no thread") }
        var seen = Set([0]), stack = [0]
        while let v = stack.popLast() {
            for ed in p.edges where ed.a == v || ed.b == v {
                let u = ed.a == v ? ed.b : ed.a
                if seen.insert(u).inserted { stack.append(u) }
            }
        }
        if seen.count != n { problems.append("\(p.id): graph is not connected") }
        // Faces should be simple polygons that don't overlap their neighbours' interiors.
        for (fi, f) in p.faces.enumerated() {
            let pts = f.idx.map { p.points[$0] }
            for a in 0..<pts.count {
                for b in (a + 1)..<pts.count {
                    let a2 = (a + 1) % pts.count, b2 = (b + 1) % pts.count
                    if a2 == b || b2 == a { continue }
                    if Geo.segmentsCross(pts[a], pts[a2], pts[b], pts[b2]) {
                        problems.append("\(p.id): face \(fi) self-intersects")
                    }
                }
            }
        }
        let diff = w.id == 0 && i < 2 ? 0.0 : min(0.62, 0.3 + Double(w.id) * 0.045)
        let start = Scrambler.ring(for: p, seed: fnv1a(p.id), difficulty: diff)
        let sc = Scrambler.ringCrossings(orderOnRing(start), edges: p.edges)
        if sc == 0 { problems.append("\(p.id): scramble has no crossings") }
        report.append(String(format: "  %-11@ nodes %2d  threads %2d  faces %2d  start crossings %3d", p.id as NSString, n, e, p.faces.count, sc))
    }
}

func orderOnRing(_ pts: [CGPoint]) -> [Int] {
    let idx = Array(0..<pts.count)
    return idx.sorted { atan2(pts[$0].y - 0.5, pts[$0].x - 0.5) < atan2(pts[$1].y - 0.5, pts[$1].x - 0.5) }
}

// Procedural puzzles must also be clean.
for k in 0..<40 {
    let key = String(format: "2026-%02d-%02d", 1 + k % 12, 1 + (k * 7) % 28)
    let d = Procedural.daily(dateKey: key)
    if d.targetCrossings() > 0 { problems.append("daily \(key): crossings in target") }
    if d.faces.isEmpty { problems.append("daily \(key): no faces") }
}
for size in [8, 12, 16, 22] {
    for s in 0..<25 {
        let z = Procedural.zen(nodes: size, seed: UInt64(s * 7919 + size))
        if z.targetCrossings() > 0 { problems.append("zen \(size)/\(s): crossings in target") }
        if z.nodeCount != size { problems.append("zen \(size)/\(s): \(z.nodeCount) nodes") }
    }
}
// The opening knot gives way in three steps (30 → 20 → 10 → 0) and its dots never crowd.
for (twist, want) in [(144.0, 30), (138, 30), (136, 20), (118, 20), (117, 10), (86, 10), (85, 0), (0, 0)] {
    let got = OpeningKnot.crossings(OpeningKnot.nodes(twist: twist))
    if got != want { problems.append("opening knot at \(twist)°: \(got) crossings, expected \(want)") }
}
let openingGap = stride(from: 0.0, through: 144, by: 0.5).map { d -> CGFloat in
    let p = OpeningKnot.nodes(twist: d)
    return p.indices.flatMap { i in p.indices.filter { $0 > i }.map { p[i].distance(to: p[$0]) } }.min() ?? 0
}.min() ?? 0
if openingGap < 0.35 { problems.append("opening knot: dots \(openingGap) R apart") }

print(report.joined(separator: "\n"))
print(problems.isEmpty ? "\nALL CLEAN (\(Catalog.shared.totalCount) pictures)" : "\nPROBLEMS:\n" + problems.joined(separator: "\n"))

// MARK: - Contact sheet

func cg(_ c: RGB) -> CGColor { CGColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: c.a) }

func drawText(_ ctx: CGContext, _ s: String, _ x: CGFloat, _ y: CGFloat, size: CGFloat, color: CGColor) {
    let font = CTFontCreateWithName("Helvetica" as CFString, size, nil)
    let attr = NSAttributedString(string: s, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
    ])
    let line = CTLineCreateWithAttributedString(attr)
    ctx.textPosition = CGPoint(x: x, y: y)
    CTLineDraw(line, ctx)
}

func drawPicture(_ ctx: CGContext, _ p: Picture, in rect: CGRect, dark: Bool, showNodes: Bool) {
    let b = p.bounds
    let s = min(rect.width / b.width, rect.height / b.height) * 0.9
    func m(_ q: CGPoint) -> CGPoint {
        CGPoint(x: rect.midX + (q.x - b.midX) * s, y: rect.midY - (q.y - b.midY) * s)
    }
    func decor(_ d: Decor) {
        ctx.setFillColor(cg(d.color)); ctx.setStrokeColor(cg(d.color)); ctx.setLineCap(.round)
        switch d.kind {
        case .dot(let c, let r):
            let cc = m(c); ctx.fillEllipse(in: CGRect(x: cc.x - r * s, y: cc.y - r * s, width: 2 * r * s, height: 2 * r * s))
        case .ring(let c, let r, let w):
            let cc = m(c); ctx.setLineWidth(w * s * 0.8)
            ctx.strokeEllipse(in: CGRect(x: cc.x - r * s, y: cc.y - r * s, width: 2 * r * s, height: 2 * r * s))
        case .line(let a, let bb, let w):
            ctx.setLineWidth(w * s * 0.8); ctx.move(to: m(a)); ctx.addLine(to: m(bb)); ctx.strokePath()
        case .curve(let a, let c, let bb, let w):
            ctx.setLineWidth(w * s * 0.8); ctx.move(to: m(a)); ctx.addQuadCurve(to: m(bb), control: m(c)); ctx.strokePath()
        case .shape(let pts):
            guard let f = pts.first else { return }
            ctx.move(to: m(f)); for q in pts.dropFirst() { ctx.addLine(to: m(q)) }; ctx.closePath(); ctx.fillPath()
        }
    }
    for d in p.decor where d.behind { decor(d) }
    for f in p.faces {
        ctx.setFillColor(cg(f.color))
        ctx.move(to: m(p.points[f.idx[0]]))
        for i in f.idx.dropFirst() { ctx.addLine(to: m(p.points[i])) }
        ctx.closePath(); ctx.fillPath()
    }
    for d in p.decor where !d.behind { decor(d) }
    if showNodes {
        ctx.setStrokeColor(dark ? CGColor(gray: 1, alpha: 0.5) : CGColor(gray: 0, alpha: 0.35))
        ctx.setLineWidth(1)
        for e in p.edges { ctx.move(to: m(p.points[e.a])); ctx.addLine(to: m(p.points[e.b])) }
        ctx.strokePath()
        ctx.setFillColor(dark ? CGColor(gray: 1, alpha: 0.8) : CGColor(gray: 0, alpha: 0.6))
        for q in p.points { let c = m(q); ctx.fillEllipse(in: CGRect(x: c.x - 2, y: c.y - 2, width: 4, height: 4)) }
    }
}

func sheet(name: String, showNodes: Bool) {
    let cell: CGFloat = 230, cols = 8
    let rows = WorldList.all.count
    let W = Int(cell) * cols, H = Int(cell + 24) * rows
    guard let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
    for w in WorldList.all {
        let y0 = CGFloat(H) - CGFloat(w.id + 1) * (cell + 24)
        let bg: RGB = w.darkBackdrop ? .h("1F2440") : .h("F3EEE3")
        ctx.setFillColor(cg(bg)); ctx.fill(CGRect(x: 0, y: y0, width: CGFloat(W), height: cell + 24))
        for (i, p) in w.pictures.enumerated() {
            let r = CGRect(x: CGFloat(i) * cell + 8, y: y0 + 24, width: cell - 16, height: cell - 16)
            drawPicture(ctx, p, in: r, dark: w.darkBackdrop, showNodes: showNodes)
            drawText(ctx, "\(p.id) \(p.nodeCount)/\(p.edges.count)", CGFloat(i) * cell + 10, y0 + 6, size: 13,
                     color: w.darkBackdrop ? CGColor(gray: 1, alpha: 0.9) : CGColor(gray: 0, alpha: 0.8))
        }
    }
    guard let img = ctx.makeImage() else { return }
    let url = URL(fileURLWithPath: "\(outDir)/\(name).png")
    if let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) {
        CGImageDestinationAddImage(dest, img, nil)
        CGImageDestinationFinalize(dest)
    }
}

sheet(name: "sheet", showNodes: true)
sheet(name: "sheet-clean", showNodes: false)

// Procedural samples.
do {
    let cell: CGFloat = 230
    let W = Int(cell) * 6, H = Int(cell) * 2
    if let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpace(name: CGColorSpace.sRGB)!,
                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
        ctx.setFillColor(cg(.h("1F2440"))); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
        let keys = ["2026-10-23", "2026-10-24", "2026-10-25", "2026-10-26", "2026-10-27", "2026-10-28"]
        for (i, k) in keys.enumerated() {
            drawPicture(ctx, Procedural.daily(dateKey: k), in: CGRect(x: CGFloat(i) * cell + 8, y: cell + 8, width: cell - 16, height: cell - 16), dark: true, showNodes: true)
        }
        for (i, n) in [8, 12, 16, 22, 12, 16].enumerated() {
            drawPicture(ctx, Procedural.zen(nodes: n, seed: UInt64(i * 31 + 5)), in: CGRect(x: CGFloat(i) * cell + 8, y: 8, width: cell - 16, height: cell - 16), dark: true, showNodes: true)
        }
        if let img = ctx.makeImage(),
           let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: "\(outDir)/procedural.png") as CFURL, UTType.png.identifier as CFString, 1, nil) {
            CGImageDestinationAddImage(dest, img, nil)
            CGImageDestinationFinalize(dest)
        }
    }
}
