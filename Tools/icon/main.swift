// Renders the three 1024 px app icons (light, dark, tinted) from the game's own tulip picture.
// Run with Tools/make-icon.sh.

import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// `make-icon --mark <px> <out.png>` draws only the knot and tulip (dark-variant colours) on a
// transparent square, for the App Store header.
let markMode = CommandLine.arguments.count > 3 && CommandLine.arguments[1] == "--mark"
let out = markMode ? CommandLine.arguments[3] : (CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Knotbloom/Assets.xcassets/AppIcon.appiconset")
let S: CGFloat = markMode ? CGFloat(Double(CommandLine.arguments[2]) ?? 1024) : 1024
/// With --no-knot the mark is the tulip alone (for art that already has its own knot).
let noKnot = markMode && CommandLine.arguments.contains("--no-knot")
let tulip = Catalog.shared.pictures(world: 0).first { $0.id == "tulip" }!

func cg(_ c: RGB, _ a: Double = 1) -> CGColor { CGColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: c.a * a) }

enum Variant { case light, dark, tinted, mark }

func render(_ v: Variant) -> CGImage? {
    guard let ctx = CGContext(data: nil, width: Int(S), height: Int(S), bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!,
                              bitmapInfo: (v == .mark ? CGImageAlphaInfo.premultipliedLast : CGImageAlphaInfo.noneSkipLast).rawValue) else { return nil }
    // Flip so y runs down like the picture space.
    ctx.translateBy(x: 0, y: S)
    ctx.scaleBy(x: 1, y: -1)

    // Background
    let bg: [RGB]
    switch v {
    case .light: bg = [.h("FFE7D6"), .h("FBD3DC"), .h("D9D4F5")]
    case .dark: bg = [.h("1C1838"), .h("2A1F4A"), .h("3B2560")]
    case .tinted, .mark: bg = [.h("000000"), .h("000000"), .h("000000")]
    }
    let grad = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: bg.map { cg($0) } as CFArray,
                          locations: [0, 0.55, 1])!
    if v != .mark {
        ctx.drawLinearGradient(grad, start: CGPoint(x: S * 0.2, y: 0), end: CGPoint(x: S * 0.8, y: S), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    if v == .light || v == .dark {
        let glow = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
                              colors: [cg(.h("FFFFFF"), v == .light ? 0.75 : 0.18), cg(.h("FFFFFF"), 0)] as CFArray, locations: [0, 1])!
        ctx.drawRadialGradient(glow, startCenter: CGPoint(x: S * 0.5, y: S * 0.42), startRadius: 0,
                               endCenter: CGPoint(x: S * 0.5, y: S * 0.42), endRadius: S * 0.48, options: [])
    }

    // A golden thread loop (trefoil knot) behind the flower.
    let thread: RGB = v == .tinted ? .h("8A8A8A") : (v == .light ? .h("E9A23B") : .h("FFD27A"))
    let k = S / 1024
    let path = CGMutablePath()
    for k in 0...360 {
        let u = Double(k) / 360 * 2 * .pi
        let x = sin(u) + 2 * sin(2 * u), y = cos(u) - 2 * cos(2 * u)
        let p = CGPoint(x: S * 0.5 + CGFloat(x) * S * 0.118, y: S * 0.47 + CGFloat(y) * S * 0.118)
        if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
    }
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    if !noKnot {
        ctx.addPath(path); ctx.setStrokeColor(cg(thread, 0.22)); ctx.setLineWidth(40 * k); ctx.strokePath()
        ctx.addPath(path); ctx.setStrokeColor(cg(thread, 0.9)); ctx.setLineWidth(14 * k); ctx.strokePath()
    }

    // The tulip, centred.
    let b = tulip.bounds
    let scale = S * 0.62 / max(b.width, b.height)
    func m(_ q: CGPoint) -> CGPoint {
        CGPoint(x: S * 0.5 + (q.x - b.midX) * scale, y: S * 0.53 + (q.y - b.midY) * scale)
    }
    func gray(_ c: RGB) -> RGB { let l = 0.35 + 0.65 * c.luminance; return RGB(l, l, l) }
    func col(_ c: RGB) -> RGB { v == .tinted ? gray(c) : c }

    for d in tulip.decor where d.behind {
        if case .shape(let pts) = d.kind {
            ctx.setFillColor(cg(col(d.color)))
            ctx.move(to: m(pts[0])); for q in pts.dropFirst() { ctx.addLine(to: m(q)) }; ctx.closePath(); ctx.fillPath()
        } else if case .line(let a, let c, let w) = d.kind {
            ctx.setStrokeColor(cg(col(d.color))); ctx.setLineWidth(w * scale * 0.8)
            ctx.move(to: m(a)); ctx.addLine(to: m(c)); ctx.strokePath()
        }
    }
    // Soft shadow under the bloom.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 18 * k), blur: 40 * k, color: CGColor(gray: 0, alpha: v == .light ? 0.18 : 0.45))
    for f in tulip.faces {
        ctx.setFillColor(cg(col(f.color)))
        ctx.move(to: m(tulip.points[f.idx[0]]))
        for i in f.idx.dropFirst() { ctx.addLine(to: m(tulip.points[i])) }
        ctx.closePath(); ctx.fillPath()
    }
    ctx.restoreGState()
    // Watercolour inner wash on each petal, then fine outlines.
    for f in tulip.faces {
        let pts = f.idx.map { m(tulip.points[$0]) }
        let c = Geo.centroid(pts)
        let inner = pts.map { CGPoint(x: c.x + ($0.x - c.x) * 0.68, y: c.y + ($0.y - c.y) * 0.68) }
        ctx.setFillColor(cg(col(f.color).lighter(0.35), 0.35))
        ctx.move(to: inner[0]); for q in inner.dropFirst() { ctx.addLine(to: q) }; ctx.closePath(); ctx.fillPath()
        ctx.setStrokeColor(cg(col(f.color).darker(0.25), 0.5)); ctx.setLineWidth(3 * k)
        ctx.move(to: pts[0]); for q in pts.dropFirst() { ctx.addLine(to: q) }; ctx.closePath(); ctx.strokePath()
    }
    // Little dew-drop nodes at the petal tips.
    for i in [0, 1, 2] {
        let p = m(tulip.points[i])
        ctx.setFillColor(CGColor(gray: 1, alpha: v == .tinted ? 0.9 : 0.95))
        ctx.fillEllipse(in: CGRect(x: p.x - 17 * k, y: p.y - 17 * k, width: 34 * k, height: 34 * k))
        ctx.setFillColor(cg(thread, 0.8))
        ctx.fillEllipse(in: CGRect(x: p.x - 7 * k, y: p.y - 7 * k, width: 14 * k, height: 14 * k))
    }
    return ctx.makeImage()
}

func save(_ img: CGImage, _ name: String) {
    let url = URL(fileURLWithPath: "\(out)/\(name)")
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { return }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

if markMode {
    if let i = render(.mark) {
        let url = URL(fileURLWithPath: out)
        if let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) {
            CGImageDestinationAddImage(dest, i, nil); CGImageDestinationFinalize(dest)
        }
        print("mark written to \(out)")
    }
} else {
    if let i = render(.light) { save(i, "icon-1024.png") }
    if let i = render(.dark) { save(i, "icon-1024-dark.png") }
    if let i = render(.tinted) { save(i, "icon-1024-tinted.png") }
    print("icons written to \(out)")
}
