import SwiftUI

/// A world's map: a winding path with one knot (or bloomed picture) at each stop.
struct WorldView: View {
    @Environment(AppModel.self) private var app
    let worldID: Int
    @State private var detail: Int?
    @State private var toast: String?

    private var world: World { WorldList.all[worldID] }

    /// Stops along a gentle zig-zag, bottom to top.
    private static let stops: [CGPoint] = [
        CGPoint(x: 0.30, y: 0.90), CGPoint(x: 0.70, y: 0.78), CGPoint(x: 0.32, y: 0.66), CGPoint(x: 0.68, y: 0.54),
        CGPoint(x: 0.30, y: 0.42), CGPoint(x: 0.70, y: 0.30), CGPoint(x: 0.34, y: 0.18), CGPoint(x: 0.66, y: 0.06),
    ]

    var body: some View {
        FullScreenReader { size, safe in
            let top = safe.top + 96
            let mapRect = CGRect(x: 0, y: top, width: size.width, height: size.height - top - safe.bottom - 40)
            let pics = world.pictures
            let spot: CGFloat = min(108, size.width * 0.27)
            ZStack(alignment: .top) {
                BackdropView(world: worldID)
                MapPath(world: world, rect: mapRect, stops: Self.stops, solved: pics.map { app.isSolved($0.id) })
                    .allowsHitTesting(false)

                ForEach(Array(pics.enumerated()), id: \.offset) { i, p in
                    let s = Self.stops[i % Self.stops.count]
                    let pos = CGPoint(x: mapRect.minX + s.x * mapRect.width, y: mapRect.minY + s.y * mapRect.height)
                    StopView(world: world, picture: p, index: i, size: spot,
                             solved: app.isSolved(p.id), open: app.isLevelUnlocked(world: worldID, index: i))
                        .position(pos)
                        .onTapGesture { tap(i) }
                }

                header.padding(.top, safe.top + 4)

                if let toast {
                    VStack { Spacer(); Toast(text: toast).padding(.bottom, safe.bottom + 30) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
                }
            }
        }
        .sheet(item: Binding(get: { detail.map { DetailID(id: $0) } }, set: { detail = $0?.id })) { d in
            PictureDetailView(world: world, index: d.id) {
                detail = nil
                app.go(.play(.story(world: worldID, index: d.id)))
            }
            .presentationDetents([.large])
        }
    }

    private struct DetailID: Identifiable { let id: Int }

    private var header: some View {
        let solved = app.solvedCount(world: worldID)
        return HStack(spacing: 12) {
            RoundIconButton(icon: "chevron.left", label: tr("Back", "返回")) { app.go(.home) }
            VStack(alignment: .leading, spacing: 2) {
                Text(app.isChinese ? world.nameZH : world.nameEN).font(.display(24))
                Text(tr("\(world.mediumEN) · \(solved) of \(world.pictures.count) bloomed", "\(world.mediumZH) · 已开花 \(solved) / \(world.pictures.count)"))
                    .font(.ui(13, .semibold)).opacity(0.75)
            }
            .foregroundStyle(world.textColor)
            Spacer()
            if solved == world.pictures.count {
                Image(systemName: "sparkles").font(.system(size: 22)).foregroundStyle(world.accent.color)
            }
        }
        .padding(.horizontal, 18)
        .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
    }

    private func tap(_ i: Int) {
        let p = world.pictures[i]
        if app.isSolved(p.id) {
            Haptics.shared.tap()
            Sound.shared.tap()
            detail = i
        } else if app.isLevelUnlocked(world: worldID, index: i) {
            app.go(.play(.story(world: worldID, index: i)))
        } else {
            Haptics.shared.tangle()
            show(tr("Untangle the earlier knots first", "先解开前面的结吧"))
        }
    }

    private func show(_ s: String) {
        withAnimation(.spring) { toast = s }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeOut) { if toast == s { toast = nil } }
        }
    }
}

private struct MapPath: View {
    let world: World
    let rect: CGRect
    let stops: [CGPoint]
    let solved: [Bool]

    var body: some View {
        Canvas { g, _ in
            let pts = stops.prefix(solved.count).map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
            guard pts.count > 1 else { return }
            for i in 0..<(pts.count - 1) {
                let a = pts[i], b = pts[i + 1]
                let c = CGPoint(x: (a.x + b.x) / 2 + (b.y - a.y) * 0.25, y: (a.y + b.y) / 2)
                let path = Paint.quad(a, c, b)
                let done = solved[i] && solved[i + 1]
                g.stroke(path, with: .color((done ? world.accent : world.thread).color(done ? 0.85 : 0.45)),
                         style: StrokeStyle(lineWidth: done ? 3 : 2.4, lineCap: .round, dash: done ? [] : [2, 9]))
            }
        }
    }
}

private struct StopView: View {
    let world: World
    let picture: Picture
    let index: Int
    let size: CGFloat
    let solved: Bool
    let open: Bool
    @State private var breathe = false

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [world.accent.color(solved ? 0.35 : 0.18), world.accent.color(0)],
                                     center: .center, startRadius: 0, endRadius: size * 0.6))
                .frame(width: size * 1.25, height: size * 1.25)
            if solved {
                PictureThumb(picture: picture, world: world, animated: true, fill: 0.9)
                    .frame(width: size, height: size)
            } else {
                ZStack {
                    Circle().fill(.clear).frame(width: size * 0.78, height: size * 0.78)
                        .glassPanel(radius: size * 0.39)
                    KnotGlyph(color: world.thread.color(open ? 1 : 0.35), lineWidth: 2.2, spinning: open)
                        .frame(width: size * 0.6, height: size * 0.6)
                    if !open {
                        Image(systemName: "lock.fill").font(.system(size: size * 0.16, weight: .bold))
                            .foregroundStyle(world.textColor.opacity(0.7))
                            .offset(y: size * 0.3)
                    }
                    Text("\(index + 1)")
                        .font(.ui(13, .heavy))
                        .foregroundStyle(world.textColor)
                        .padding(6)
                        .background(Circle().fill(world.accent.color(0.6)))
                        .offset(x: size * 0.3, y: -size * 0.3)
                }
                .scaleEffect(open && breathe ? 1.05 : 1)
                .onAppear {
                    if open && !AppModel.shared.reduceMotion { withAnimation(.easeInOut(duration: 1.6).repeatForever()) { breathe = true } }
                }
                .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
            }
        }
        .frame(width: size * 1.25, height: size * 1.25)
        .contentShape(Circle())
        .accessibilityElement()
        .accessibilityLabel(solved ? tr(picture.nameEN, picture.nameZH) : tr("Knot \(index + 1)", "第 \(index + 1) 个结"))
        .accessibilityAddTraits(.isButton)
    }
}

/// A bloomed picture, large, with its little line of poetry.
struct PictureDetailView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let world: World
    let index: Int
    let replay: () -> Void

    var body: some View {
        let p = world.pictures[index]
        ZStack {
            BackdropView(world: world.id)
            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    RoundIconButton(icon: "xmark", label: tr("Close", "关闭"), size: 40) { dismiss() }
                }
                .padding(.horizontal, 20).padding(.top, 16)
                Spacer()
                PictureThumb(picture: p, world: world, animated: true, fill: 0.86)
                    .frame(maxWidth: 380, maxHeight: 380)
                    .padding(.horizontal, 24)
                VStack(spacing: 8) {
                    Text(app.isChinese ? p.nameZH : p.nameEN).font(.display(34))
                    Text(app.isChinese ? p.nameEN : p.nameZH).font(.display(18, .regular)).opacity(0.7)
                    Text(app.isChinese ? p.lineZH : p.lineEN)
                        .font(.display(18, .regular)).italic()
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                        .padding(.horizontal, 30)
                }
                .foregroundStyle(world.textColor)
                Spacer()
                PillButton(title: tr("Untangle again", "再解一次"), icon: "arrow.counterclockwise") { replay() }
                    .padding(.bottom, 40)
            }
            .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
        }
    }
}
