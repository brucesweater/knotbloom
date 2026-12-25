import SwiftUI

// MARK: - Gallery

struct GalleryView: View {
    @Environment(AppModel.self) private var app
    @State private var detail: DetailRef?

    private struct DetailRef: Identifiable { let world: Int; let index: Int; var id: Int { world * 100 + index } }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.99, green: 0.95, blue: 0.9), Color(red: 0.93, green: 0.92, blue: 0.97)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    HStack(spacing: 12) {
                        RoundIconButton(icon: "chevron.left", label: tr("Back", "返回")) { app.go(.home) }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tr("Gallery", "画廊")).font(.display(30))
                            Text(tr("\(app.totalSolved) of \(Catalog.shared.totalCount) pictures bloomed", "已开花 \(app.totalSolved) / \(Catalog.shared.totalCount) 幅"))
                                .font(.ui(13, .semibold)).opacity(0.7)
                        }
                        Spacer()
                    }
                    ForEach(WorldList.all) { w in
                        section(w)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
        }
        .environment(\.colorScheme, .light)
        .foregroundStyle(Color(red: 0.2, green: 0.18, blue: 0.2))
        .sheet(item: $detail) { d in
            PictureDetailView(world: WorldList.all[d.world], index: d.index) {
                detail = nil
                app.go(.play(.story(world: d.world, index: d.index)))
            }
        }
    }

    private func section(_ w: World) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(app.isChinese ? w.nameZH : w.nameEN).font(.display(21))
                Text(tr(w.mediumEN, w.mediumZH)).font(.ui(12, .semibold)).opacity(0.55)
                Spacer()
                Text("\(app.solvedCount(world: w.id))/\(w.pictures.count)").font(.ui(13, .bold)).opacity(0.6)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                ForEach(Array(w.pictures.enumerated()), id: \.offset) { i, p in
                    let solved = app.isSolved(p.id)
                    ZStack {
                        TileBackdrop(world: w)
                        if solved {
                            PictureThumb(picture: p, world: w, animated: false, fill: 0.8)
                        } else {
                            KnotGlyph(color: w.thread.color(0.45), lineWidth: 1.4, spinning: false).padding(16)
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onTapGesture {
                        if solved {
                            Haptics.shared.tap()
                            detail = DetailRef(world: w.id, index: i)
                        }
                    }
                    .accessibilityLabel(solved ? tr(p.nameEN, p.nameZH) : tr("Not yet untangled", "还没有解开"))
                }
            }
        }
    }
}

/// A tiny, still slice of a world's backdrop for gallery tiles.
struct TileBackdrop: View {
    let world: World
    var body: some View {
        Canvas { g, size in
            Backdrop.draw(world.id, in: g, size: CGSize(width: size.width, height: size.height * 2.2), time: 12)
        }
        .overlay((world.darkBackdrop ? Color.black : Color.white).opacity(0.18))
    }
}

// MARK: - Daily Bloom

struct DailyView: View {
    @Environment(AppModel.self) private var app

    private var key: String { app.today }
    private var worldID: Int { Int(fnv1a("world-" + key) % UInt64(WorldList.all.count)) }

    var body: some View {
        let w = WorldList.all[worldID]
        ZStack {
            BackdropView(world: worldID)
            ScrollView {
                VStack(spacing: 18) {
                    HStack {
                        RoundIconButton(icon: "chevron.left", label: tr("Back", "返回")) { app.go(.home) }
                        Spacer()
                    }
                    VStack(spacing: 6) {
                        Text(tr("Daily Bloom", "每日一花")).font(.display(36))
                        Text(tr("One new flower for everyone, every day.", "每天，每个人都会收到同一朵新花。"))
                            .font(.display(16, .regular)).italic().opacity(0.8)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(w.textColor)
                    // A tight outline keeps the words readable where they cross a bright moon or sun.
                    .shadow(color: w.darkBackdrop ? .black.opacity(0.75) : .white.opacity(0.75), radius: 1.5)
                    .shadow(color: w.darkBackdrop ? .black.opacity(0.5) : .white.opacity(0.6), radius: 6)

                    VStack(spacing: 16) {
                        ZStack {
                            if app.todayDone {
                                PictureThumb(picture: Procedural.daily(dateKey: key), world: w, animated: true, fill: 0.9)
                            } else {
                                KnotGlyph(color: w.thread.color, lineWidth: 3).padding(30)
                            }
                        }
                        .frame(width: 200, height: 200)

                        if app.todayDone {
                            Label(tr("Today's flower has bloomed", "今天的花已经开了"), systemImage: "checkmark.seal.fill")
                                .font(.ui(16, .bold))
                            Text(tr("A new knot arrives tomorrow.", "明天会有新的结。")).font(.ui(14)).opacity(0.7)
                            PillButton(title: tr("Untangle it again", "再解一次"), icon: "arrow.counterclockwise") {
                                app.go(.play(.daily(key)))
                            }
                        } else {
                            let fill = w.accent.darker(w.darkBackdrop ? 0 : 0.15)
                            PillButton(title: tr("Untangle today's knot", "解开今天的结"), icon: "sparkles", prominent: true,
                                       tint: fill.color, label: fill.luminance > 0.5 ? Color.black.opacity(0.82) : .white) {
                                app.go(.play(.daily(key)))
                            }
                        }
                        HStack(spacing: 6) {
                            Image(systemName: "flame.fill").foregroundStyle(.orange)
                            Text(tr("Streak: \(app.dailyStreak) day\(app.dailyStreak == 1 ? "" : "s")", "连续：\(app.dailyStreak) 天"))
                                .font(.ui(15, .bold))
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: 460)
                    .glassPanel(radius: 30)

                    BloomCalendar(world: w)
                        .padding(20)
                        .frame(maxWidth: 460)
                        .glassPanel(radius: 30)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
            }
        }
        .environment(\.colorScheme, w.darkBackdrop ? .dark : .light)
    }
}

/// This month's calendar; each finished day shows its little flower.
private struct BloomCalendar: View {
    @Environment(AppModel.self) private var app
    let world: World

    var body: some View {
        let cal = Calendar(identifier: .gregorian)
        let now = Date()
        let comps = cal.dateComponents([.year, .month], from: now)
        let first = cal.date(from: comps) ?? now
        let days = cal.range(of: .day, in: .month, for: first)?.count ?? 30
        let lead = (cal.component(.weekday, from: first) + 5) % 7  // Monday-first grid; Sunday = 1
        let month = cal.component(.month, from: now)
        let year = cal.component(.year, from: now)
        let today = cal.component(.day, from: now)
        VStack(alignment: .leading, spacing: 12) {
            let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
            Text(app.isChinese ? "\(year)年\(month)月" : months[month - 1] + " \(year)")
                .font(.display(20))
            let heads = app.isChinese ? ["一", "二", "三", "四", "五", "六", "日"] : ["M", "T", "W", "T", "F", "S", "S"]
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(0..<7, id: \.self) { i in
                    Text(heads[i]).font(.ui(11, .bold)).opacity(0.5)
                }
                ForEach(0..<(lead + days), id: \.self) { k in
                    if k < lead {
                        Color.clear.frame(height: 38)
                    } else {
                        let d = k - lead + 1
                        let key = String(format: "%04d-%02d-%02d", year, month, d)
                        ZStack {
                            if app.save.daily[key] != nil {
                                PictureThumb(picture: Procedural.daily(dateKey: key), world: world, animated: false, fill: 0.92)
                            } else {
                                Text("\(d)")
                                    .font(.ui(13, d == today ? .heavy : .medium))
                                    .opacity(d > today ? 0.3 : 0.75)
                            }
                            if d == today {
                                Circle().stroke(world.accent.color, lineWidth: 1.5)
                            }
                        }
                        .frame(height: 38)
                    }
                }
            }
        }
    }
}

// MARK: - Zen

struct ZenView: View {
    @Environment(AppModel.self) private var app
    @State private var preview = UInt64.random(in: 1...999_999)

    private let sizes: [(Int, String, String)] = [(8, "Gentle", "轻柔"), (12, "Calm", "平静"), (16, "Deep", "深沉"), (22, "Vast", "辽阔")]

    var body: some View {
        let w = WorldList.all[Int(preview % 8)]
        ZStack {
            BackdropView(world: w.id)
            VStack(spacing: 20) {
                HStack {
                    RoundIconButton(icon: "chevron.left", label: tr("Back", "返回")) { app.go(.home) }
                    Spacer()
                }
                Spacer()
                VStack(spacing: 8) {
                    Text(tr("Zen", "禅意")).font(.display(40))
                    Text(tr("Endless knots. No levels, no goals, just breathing.", "无尽的结。没有关卡，没有目标，只管呼吸。"))
                        .font(.display(17, .regular)).italic()
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                }
                .foregroundStyle(w.textColor)
                // A tight outline keeps the words readable where they cross a bright moon or sun.
                .shadow(color: w.darkBackdrop ? .black.opacity(0.75) : .white.opacity(0.75), radius: 1.5)
                .shadow(color: w.darkBackdrop ? .black.opacity(0.5) : .white.opacity(0.6), radius: 6)

                PictureThumb(picture: Procedural.zen(nodes: app.save.zenSize, seed: preview), world: w, animated: true, fill: 0.8)
                    .frame(width: 210).frame(maxHeight: 230)

                VStack(spacing: 14) {
                    HStack(spacing: 8) {
                        ForEach(sizes, id: \.0) { s in
                            let on = app.save.zenSize == s.0
                            Button {
                                Haptics.shared.tap()
                                app.save.zenSize = s.0
                                app.persist()
                            } label: {
                                VStack(spacing: 2) {
                                    Text(tr(s.1, s.2)).font(.ui(15, .bold))
                                    Text(tr("\(s.0) dots", "\(s.0) 个点")).font(.ui(11, .medium)).opacity(0.7)
                                }
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(on ? w.accent.color(0.35) : .clear))
                                .contentShape(Rectangle())
                            }
                            .pressable()
                            .foregroundStyle(.primary)
                        }
                    }
                    let fill = w.accent.darker(w.darkBackdrop ? 0 : 0.15)
                    PillButton(title: tr("Begin", "开始"), icon: "leaf.fill", prominent: true,
                               tint: fill.color, label: fill.luminance > 0.5 ? Color.black.opacity(0.82) : .white) {
                        app.go(.play(.zen(size: app.save.zenSize, seed: UInt64.random(in: 1...UInt64(1 << 40)))))
                    }
                    Text(tr("Knots untied in Zen: \(app.save.zenCount)", "禅意中已解开：\(app.save.zenCount) 个"))
                        .font(.ui(13, .semibold)).opacity(0.7)
                }
                .padding(20)
                .frame(maxWidth: 460)
                .glassPanel(radius: 30)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .environment(\.colorScheme, w.darkBackdrop ? .dark : .light)
        .onChange(of: app.save.zenSize) { _, _ in preview = UInt64.random(in: 1...999_999) }
    }
}

// MARK: - Settings

/// The pages App Store review and players reach from Settings.
enum AppLinks {
    static let support = URL(string: "https://onyx-payment-888.notion.site/Knotbloom-Support-412b68ad1a0f811ca691dd119aa05e9f")!
    static let privacy = URL(string: "https://onyx-payment-888.notion.site/Knotbloom-Privacy-Policy-412b68ad1a0f8114ba87d0b9d0aec8a0")!
}

struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                Section(tr("Sound", "声音")) {
                    Toggle(tr("Sound and music", "声音和音乐"), isOn: binding(\.sound))
                    if app.save.settings.sound {
                        LabeledContent(tr("Music", "音乐")) {
                            Slider(value: binding(\.music), in: 0...1).frame(maxWidth: 180)
                        }
                        LabeledContent(tr("Effects", "音效")) {
                            Slider(value: binding(\.effects), in: 0...1).frame(maxWidth: 180)
                        }
                    }
                    Toggle(tr("Haptics", "触感反馈"), isOn: binding(\.haptics))
                }
                Section(tr("Comfort", "舒适")) {
                    Toggle(tr("Reduce motion", "减少动态效果"), isOn: binding(\.reduceMotion))
                }
                Section(tr("Language", "语言")) {
                    Picker(tr("Language", "语言"), selection: binding(\.lang)) {
                        Text(tr("Automatic", "跟随系统")).tag(Lang.auto)
                        Text("English").tag(Lang.en)
                        Text("简体中文").tag(Lang.zh)
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Knotbloom · 结花").font(.display(20))
                        Text(tr("64 pictures across 8 painted worlds, a new flower every day, and endless Zen knots. No timers, no ads, no internet needed.",
                                "8 个画风各异的世界、64 幅画、每天一朵新花，还有无尽的禅意之结。没有计时，没有广告，也不需要网络。"))
                            .font(.ui(14)).opacity(0.75)
                        Text(tr("Every picture, sound and song is generated on your device.", "所有画面、音效和音乐都在你的设备上生成。"))
                            .font(.ui(13)).opacity(0.6)
                    }
                    .padding(.vertical, 4)
                }
                Section(tr("Help", "帮助")) {
                    Button { app.replayGuide() } label: {
                        Label(tr("How to Play", "玩法说明"), systemImage: "hand.point.up.left")
                    }
                    Link(destination: AppLinks.support) {
                        Label(tr("Support", "支持"), systemImage: "questionmark.circle")
                    }
                    Link(destination: AppLinks.privacy) {
                        Label(tr("Privacy Policy", "隐私政策"), systemImage: "hand.raised")
                    }
                }
                Section {
                    Button(tr("Reset progress", "重置进度"), role: .destructive) { confirmReset = true }
                }
            }
            .navigationTitle(tr("Settings", "设置"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(tr("Done", "完成")) { dismiss() }
                }
            }
            .confirmationDialog(tr("Reset all progress?", "要重置所有进度吗？"), isPresented: $confirmReset, titleVisibility: .visible) {
                Button(tr("Reset", "重置"), role: .destructive) {
                    let settings = app.save.settings
                    app.save = SaveData()
                    app.save.settings = settings
                    app.save.seenTutorial = true
                    app.save.guideSeen = true
                    app.persist()
                }
                Button(tr("Cancel", "取消"), role: .cancel) {}
            } message: {
                Text(tr("Every bloomed picture, daily flower and Zen count will be cleared.", "所有开过的画、每日之花和禅意记录都会被清除。"))
            }
        }
    }

    private func binding<T>(_ kp: WritableKeyPath<Settings, T>) -> Binding<T> {
        Binding(get: { app.save.settings[keyPath: kp] }, set: { v in app.updateSettings { $0[keyPath: kp] = v } })
    }
}
