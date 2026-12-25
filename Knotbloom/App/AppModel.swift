import SwiftUI
import Observation

enum Lang: String, Codable { case auto, en, zh }

struct Settings: Codable, Equatable {
    var sound = true
    var music = 0.7
    var effects = 0.8
    var haptics = true
    var lang: Lang = .auto
    var reduceMotion = false
}

struct SaveData: Codable {
    var solved: [String: Int] = [:]           // picture id → hints used on the best solve
    var daily: [String: Int] = [:]            // "yyyy-MM-dd" → moves
    var zenCount = 0
    var zenSize = 12
    var seenTutorial = false
    var guideSeen = false
    var settings = Settings()
    var lastWorld = 0

    var hasProgress: Bool { !solved.isEmpty || !daily.isEmpty || zenCount > 0 || seenTutorial }
}

// Every field decodes on its own with a default, so a save written by an older or newer
// version still loads instead of being replaced by an empty one.
extension Settings {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Settings()
        sound = c.value(.sound, d.sound)
        music = c.value(.music, d.music)
        effects = c.value(.effects, d.effects)
        haptics = c.value(.haptics, d.haptics)
        lang = c.value(.lang, d.lang)
        reduceMotion = c.value(.reduceMotion, d.reduceMotion)
    }
}

extension SaveData {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = SaveData()
        solved = c.value(.solved, d.solved)
        daily = c.value(.daily, d.daily)
        zenCount = c.value(.zenCount, d.zenCount)
        zenSize = c.value(.zenSize, d.zenSize)
        seenTutorial = c.value(.seenTutorial, d.seenTutorial)
        settings = c.value(.settings, d.settings)
        lastWorld = c.value(.lastWorld, d.lastWorld)
        if ![8, 12, 16, 22].contains(zenSize) { zenSize = d.zenSize }
        guideSeen = false
        // Saves from before the guide existed: anyone who has already played has no need for it.
        guideSeen = c.value(.guideSeen, hasProgress)
    }
}

extension KeyedDecodingContainer {
    func value<T: Decodable>(_ key: Key, _ fallback: T) -> T {
        (try? decodeIfPresent(T.self, forKey: key)) ?? fallback
    }
}

enum LevelRef: Equatable, Hashable {
    case story(world: Int, index: Int)
    case daily(String)
    case zen(size: Int, seed: UInt64)
}

enum Screen: Equatable {
    case opening, guide, home, world(Int), play(LevelRef), gallery, daily, zen
}

@Observable
final class AppModel {
    static let shared = AppModel()

    var save: SaveData
    var screen: Screen = .opening
    var focusedWorld = 0
    var showSettings = false
    @ObservationIgnored private var guideAfterSettings = false
    /// A knotbloom:// link that arrived during the opening or the first-launch guide; followed afterwards.
    @ObservationIgnored private var pendingLink: Screen?
    private(set) var isChinese: Bool = false
    /// Today's date key; observed, so views that depend on the day redraw after midnight.
    private(set) var today = AppModel.nowKey()

    private(set) var unlockAll = false
    private(set) var autosolve = false
    /// The player's own choices while a launch argument overrides them; never saved over.
    private var savedSound: Bool?
    private var savedLang: Lang?
    /// The screen after the opening appears under it at once, so only the opening fades.
    private(set) var enteringFromOpening = false

    private static let key = "kb.save.v1"
    private static let unreadableKey = "kb.save.v1.unreadable"
    private static let openingKey = "kb.openingSeen"

    private init() {
        let d = UserDefaults.standard
        #if DEBUG
        if d.bool(forKey: "resetProgress") {
            d.removeObject(forKey: Self.key)
            d.removeObject(forKey: Self.openingKey)
        }
        #endif
        if let data = d.data(forKey: Self.key) {
            if let s = try? JSONDecoder().decode(SaveData.self, from: data) {
                save = s
            } else {
                // Never overwrite a save we could not read without keeping a copy of it.
                d.set(data, forKey: Self.unreadableKey)
                save = SaveData()
            }
        } else {
            save = SaveData()
        }
        #if DEBUG
        unlockAll = d.bool(forKey: "unlockAll")
        autosolve = d.bool(forKey: "autosolve")
        // Launch arguments win over saved settings (used for silent test runs).
        if d.object(forKey: "sound") != nil {
            savedSound = save.settings.sound
            save.settings.sound = d.bool(forKey: "sound")
        }
        if let l = d.string(forKey: "lang"), let v = Lang(rawValue: l) {
            savedLang = save.settings.lang
            save.settings.lang = v
        }
        #endif
        focusedWorld = max(0, min(save.lastWorld, WorldList.all.count - 1))
        updateLanguage()
        applySettings()

        #if DEBUG
        if let s = d.string(forKey: "screen") {
            switch s {
            case "guide": screen = .guide
            case "home": screen = .home
            case "gallery": screen = .gallery
            case "daily": screen = .daily
            case "zen": screen = .zen
            default: break
            }
        }
        // -noOpening YES (or -opening off) starts where the opening would have handed off.
        if screen == .opening, d.bool(forKey: "noOpening") || d.string(forKey: "opening") == "off" {
            screen = screenAfterOpening()
        }
        // -demoProgress YES: a believable mid-game save for screenshots and testing.
        if d.bool(forKey: "demoProgress") {
            for (w, n) in [8, 8, 6, 3, 1].enumerated() {
                for p in WorldList.all[w].pictures.prefix(n) { save.solved[p.id] = 0 }
            }
            for k in 1...9 { save.daily[Self.dateKey(Date().addingTimeInterval(-86400 * Double(k)))] = 20 }
            save.seenTutorial = true
            save.guideSeen = true
            save.zenCount = 12
        }
        if d.object(forKey: "world") != nil { screen = .world(d.integer(forKey: "world")) }
        if let id = d.string(forKey: "level"), let hit = Catalog.shared.picture(id: id) {
            screen = .play(.story(world: hit.world, index: hit.index))
        }
        #endif
        playMusic(for: screen)
        NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            self?.refreshDay()
        }
    }

    func persist() {
        var out = save
        if let savedSound { out.settings.sound = savedSound }
        if let savedLang { out.settings.lang = savedLang }
        if let data = try? JSONEncoder().encode(out) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }

    // MARK: Settings

    func updateSettings(_ change: (inout Settings) -> Void) {
        change(&save.settings)
        updateLanguage()
        applySettings()
        persist()
    }

    /// The in-app switch or the system's Reduce Motion setting.
    var reduceMotion: Bool { save.settings.reduceMotion || UIAccessibility.isReduceMotionEnabled }

    private func applySettings() {
        let s = save.settings
        Sound.shared.apply(enabled: s.sound, music: s.music, effects: s.effects)
        Haptics.shared.enabled = s.haptics
    }

    private func updateLanguage() {
        switch save.settings.lang {
        case .en: isChinese = false
        case .zh: isChinese = true
        case .auto: isChinese = (Locale.preferredLanguages.first ?? "en").hasPrefix("zh")
        }
    }

    func t(_ en: String, _ zh: String) -> String { isChinese ? zh : en }

    // MARK: Progress

    func isSolved(_ id: String) -> Bool { save.solved[id] != nil }

    func solvedCount(world w: Int) -> Int {
        WorldList.all[w].pictures.filter { isSolved($0.id) }.count
    }

    var totalSolved: Int { save.solved.keys.filter { !$0.hasPrefix("daily-") && !$0.hasPrefix("zen-") }.count }

    static let unlockNeed = 6

    func isWorldUnlocked(_ w: Int) -> Bool {
        if unlockAll || w == 0 { return true }
        return solvedCount(world: w - 1) >= Self.unlockNeed
    }

    /// The next unsolved level and the one after it are open, so nobody is ever stuck on one knot.
    func isLevelUnlocked(world w: Int, index i: Int) -> Bool {
        guard isWorldUnlocked(w) else { return false }
        if unlockAll || i == 0 { return true }
        let pics = WorldList.all[w].pictures
        let firstOpen = pics.firstIndex { !isSolved($0.id) } ?? pics.count
        return isSolved(pics[i].id) || i <= firstOpen + 1
    }

    func markSolved(_ pic: Picture, hints: Int) {
        let prev = save.solved[pic.id]
        save.solved[pic.id] = min(prev ?? hints, hints)
        persist()
    }

    func nextLevel(after ref: LevelRef) -> LevelRef? {
        guard case let .story(w, i) = ref else { return nil }
        let pics = WorldList.all[w].pictures
        for j in (i + 1)..<max(i + 1, pics.count) where !isSolved(pics[j].id) && isLevelUnlocked(world: w, index: j) {
            return .story(world: w, index: j)
        }
        if let j = pics.indices.first(where: { !isSolved(pics[$0].id) && isLevelUnlocked(world: w, index: $0) }) {
            return .story(world: w, index: j)
        }
        return nil
    }

    // MARK: Daily

    static func dateKey(_ d: Date = Date()) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents(in: .current, from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 2026, c.month ?? 1, c.day ?? 1)
    }

    /// Today's key; in Debug builds `-today yyyy-MM-dd` pretends it is that day (Daily tests, screenshots).
    private static func nowKey() -> String {
        #if DEBUG
        if let k = UserDefaults.standard.string(forKey: "today"), k.count == 10 { return k }
        #endif
        return dateKey()
    }

    /// Called at midnight and whenever the app becomes active.
    func refreshDay() {
        let k = Self.nowKey()
        if k != today { today = k }
    }

    var todayDone: Bool { save.daily[today] != nil }

    var dailyStreak: Int {
        _ = today  // observe the day, so the streak redraws after midnight
        // Step back by calendar day from noon, which is safe across daylight-saving changes.
        let cal = Calendar(identifier: .gregorian)
        var n = 0
        var d = cal.date(byAdding: .hour, value: 12, to: cal.startOfDay(for: Date()))!
        if save.daily[Self.dateKey(d)] == nil { d = cal.date(byAdding: .day, value: -1, to: d)! }
        while save.daily[Self.dateKey(d)] != nil {
            n += 1
            d = cal.date(byAdding: .day, value: -1, to: d)!
        }
        return n
    }

    func markDaily(_ key: String, moves: Int) {
        save.daily[key] = min(save.daily[key] ?? moves, moves)
        persist()
    }

    // MARK: Opening

    var openingSeen: Bool { UserDefaults.standard.bool(forKey: Self.openingKey) }

    /// Where the opening hands off to: the beginner guide until it has been finished or skipped, then home.
    func screenAfterOpening() -> Screen { save.guideSeen ? .home : .guide }

    /// Fades the opening out over the next screen; only now does the opening count as seen.
    func finishOpening(fade: Double) {
        var next = screenAfterOpening()
        if next == .home, let link = pendingLink {
            next = link
            pendingLink = nil
        }
        UserDefaults.standard.set(true, forKey: Self.openingKey)
        enteringFromOpening = true
        withAnimation(.timingCurve(0.65, 0, 0.35, 1, duration: fade)) { screen = next }
        playMusic(for: next)
    }

    // MARK: Guide

    /// Finishing or skipping the guide marks it seen for good; it only comes back from Settings.
    func finishGuide() {
        if !save.guideSeen {
            save.guideSeen = true
            persist()
        }
        let next = pendingLink ?? .home
        pendingLink = nil
        go(next)
    }

    // MARK: Links

    /// knotbloom://daily, knotbloom://zen, knotbloom://gallery, knotbloom:// (home). Used by the App Store
    /// in-app event. A link during the opening or the first-launch guide waits until they finish.
    func open(_ url: URL) {
        guard url.scheme?.lowercased() == "knotbloom" else { return }
        let target: Screen
        switch (url.host ?? "").lowercased() {
        case "daily": target = .daily
        case "zen": target = .zen
        case "gallery": target = .gallery
        default: target = .home
        }
        switch screen {
        case .opening, .guide:
            pendingLink = target
        default:
            showSettings = false
            if screen != target { go(target) }
        }
    }

    /// From Settings: the guide opens once the sheet has gone (see `settingsDismissed`).
    func replayGuide() {
        guideAfterSettings = true
        showSettings = false
    }

    func settingsDismissed() {
        guard guideAfterSettings else { return }
        guideAfterSettings = false
        go(.guide)
    }

    // MARK: Navigation

    func go(_ s: Screen) {
        Sound.shared.tap()
        Haptics.shared.tap()
        enteringFromOpening = false
        withAnimation(.easeInOut(duration: 0.45)) { screen = s }
        if case .world(let w) = s {
            save.lastWorld = w
            focusedWorld = w
        }
        playMusic(for: s)
    }

    private func playMusic(for s: Screen) {
        switch s {
        case .world(let w): Sound.shared.music(w)
        case .play(let ref): if case let .story(w, _) = ref { Sound.shared.music(w) }
        case .opening: break
        case .guide, .home, .gallery, .daily, .zen: Sound.shared.music(8)
        }
    }
}

/// Short alias used throughout the views.
func tr(_ en: String, _ zh: String) -> String { AppModel.shared.t(en, zh) }
