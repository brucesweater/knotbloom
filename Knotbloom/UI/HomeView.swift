import SwiftUI

/// Swipe through the eight worlds; the whole sky changes with each one.
struct HomeView: View {
    @Environment(AppModel.self) private var app
    @State private var shake = 0

    var body: some View {
        @Bindable var app = app
        ZStack {
            ForEach(WorldList.all) { w in
                if w.id == app.focusedWorld {
                    BackdropView(world: w.id).transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.6), value: app.focusedWorld)

            GeometryReader { geo in
                // Short screens (iPhone SE, 667 pt) give up the emblem first, then card height.
                let spare = geo.size.height - 640
                let emblemH = min(190, max(0, spare))
                VStack(spacing: 0) {
                    header
                    ZStack {
                        ForEach(WorldList.all) { w in
                            if w.id == app.focusedWorld {
                                WorldEmblem(world: w).transition(.opacity.combined(with: .scale(scale: 0.9)))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: emblemH)
                    .scaleEffect(min(1, emblemH / 190))
                    .opacity(emblemH < 90 ? 0 : 1)
                    .animation(.easeInOut(duration: 0.5), value: app.focusedWorld)
                    TabView(selection: $app.focusedWorld) {
                        ForEach(WorldList.all) { w in
                            WorldCard(world: w)
                                .padding(.horizontal, 22)
                                .tag(w.id)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(maxWidth: 560)
                    .frame(height: min(430, geo.size.height - 62 - 21 - 120 - emblemH))
                    .onChange(of: app.focusedWorld) { _, _ in
                        Haptics.shared.tap()
                    }
                    pageDots.padding(.top, 6)
                    Spacer(minLength: 8)
                    modes.padding(.bottom, spare < 0 ? 12 : 30)
                }
            }
        }
    }

    private var world: World { WorldList.all[app.focusedWorld] }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(app.isChinese ? "结花" : "Knotbloom").font(.display(26))
                Text(tr("\(app.totalSolved) of \(Catalog.shared.totalCount) bloomed", "已开花 \(app.totalSolved) / \(Catalog.shared.totalCount)"))
                    .font(.ui(13, .semibold))
                    .opacity(0.75)
            }
            .foregroundStyle(world.textColor)
            .animation(.easeInOut, value: app.focusedWorld)
            Spacer()
            RoundIconButton(icon: "gearshape.fill", label: tr("Settings", "设置")) {
                Haptics.shared.tap()
                app.showSettings = true
            }
            .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
        }
        .padding(.horizontal, 22)
        .padding(.top, 16)
    }

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(WorldList.all) { w in
                Capsule()
                    .fill(world.textColor.opacity(w.id == app.focusedWorld ? 0.9 : 0.3))
                    .frame(width: w.id == app.focusedWorld ? 18 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: app.focusedWorld)
    }

    private var modes: some View {
        HStack(spacing: 12) {
            ModeTile(icon: "sun.horizon.fill", title: tr("Daily Bloom", "每日一花"),
                     detail: app.todayDone ? tr("Bloomed ✓", "今日已开 ✓") : (app.dailyStreak > 0 ? tr("\(app.dailyStreak)-day streak", "连续 \(app.dailyStreak) 天") : tr("New today", "今日新花")),
                     badge: !app.todayDone) { app.go(.daily) }
            ModeTile(icon: "leaf.fill", title: tr("Zen", "禅意"), detail: tr("Endless knots", "无尽的结"), badge: false) { app.go(.zen) }
            ModeTile(icon: "square.grid.2x2.fill", title: tr("Gallery", "画廊"), detail: "\(app.totalSolved)/\(Catalog.shared.totalCount)", badge: false) { app.go(.gallery) }
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: 560)
        .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
    }
}

private struct ModeTile: View {
    let icon: String
    let title: String
    let detail: String
    let badge: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold))
                    .overlay(alignment: .topTrailing) {
                        if badge { Circle().fill(Color.accentColor).frame(width: 9, height: 9).offset(x: 6, y: -3) }
                    }
                Text(title).font(.ui(14, .bold)).lineLimit(1).minimumScaleFactor(0.8)
                Text(detail).font(.ui(11, .medium)).opacity(0.7).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .pressable()
        .glassPanel(radius: 22)
    }
}

struct WorldCard: View {
    @Environment(AppModel.self) private var app
    let world: World
    @State private var nudge: CGFloat = 0

    var body: some View {
        let unlocked = app.isWorldUnlocked(world.id)
        let solved = app.solvedCount(world: world.id)
        let pics = world.pictures
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(tr("CHAPTER \(world.id + 1)", "第 \(world.id + 1) 章"))
                    .font(.ui(12, .bold)).tracking(2).opacity(0.65)
                Spacer()
                Text(tr(world.mediumEN, world.mediumZH))
                    .font(.ui(12, .semibold))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(world.accent.color(0.25)))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(app.isChinese ? world.nameZH : world.nameEN)
                    .font(.display(34))
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(app.isChinese ? world.nameEN : world.nameZH)
                    .font(.display(17, .regular)).opacity(0.65)
            }
            Text(tr(world.blurbEN, world.blurbZH))
                .font(.display(16, .regular)).italic()
                .opacity(0.82)
                .fixedSize(horizontal: false, vertical: true)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(Array(pics.enumerated()), id: \.offset) { i, p in
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(world.accent.color(0.14))
                        if app.isSolved(p.id) {
                            PictureThumb(picture: p, world: world, animated: false, fill: 0.78)
                        } else {
                            KnotGlyph(color: world.thread.color(unlocked ? 0.55 : 0.25), lineWidth: 1.6, spinning: false)
                                .padding(12)
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)
                }
            }

            HStack {
                ProgressView(value: Double(solved), total: Double(max(1, pics.count)))
                    .tint(world.accent.color)
                    .frame(maxWidth: 120)
                Text("\(solved) / \(pics.count)").font(.ui(14, .bold)).monospacedDigit()
                Spacer()
                if unlocked {
                    HStack(spacing: 6) {
                        Text(solved == 0 ? tr("Begin", "开始") : (solved == pics.count ? tr("Visit", "回顾") : tr("Continue", "继续")))
                        Image(systemName: "arrow.right")
                    }
                    .font(.ui(16, .bold))
                } else {
                    Label(tr("Untangle \(AppModel.unlockNeed) in Chapter \(world.id)", "在第 \(world.id) 章解开 \(AppModel.unlockNeed) 个"),
                          systemImage: "lock.fill")
                        .font(.ui(12, .semibold))
                        .opacity(0.8)
                }
            }
        }
        .foregroundStyle(.primary)
        .padding(22)
        .glassPanel(radius: 30, tint: world.accent.color)
        .offset(x: nudge)
        .contentShape(Rectangle())
        .onTapGesture {
            if unlocked {
                app.go(.world(world.id))
            } else {
                Haptics.shared.tangle()
                withAnimation(.spring(response: 0.12, dampingFraction: 0.2)) { nudge = 10 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) { nudge = 0 }
                }
            }
        }
        .environment(\.colorScheme, world.darkBackdrop ? .dark : .light)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// The newest bloomed picture of a world, floating above its card (or a turning knot if none yet).
private struct WorldEmblem: View {
    @Environment(AppModel.self) private var app
    let world: World
    @State private var float = false

    var body: some View {
        let latest = world.pictures.last { app.isSolved($0.id) }
        Group {
            if let p = latest {
                PictureThumb(picture: p, world: world, animated: true, fill: 0.86)
            } else {
                KnotGlyph(color: world.thread.color(app.isWorldUnlocked(world.id) ? 0.9 : 0.4), lineWidth: 3)
                    .padding(28)
            }
        }
        .frame(width: 170, height: 170)
        .offset(y: float ? -6 : 6)
        .onAppear {
            guard !app.reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.6).repeatForever()) { float = true }
        }
        .accessibilityHidden(true)
    }
}
