import Foundation

/// Each world is painted in its own medium.
enum ArtStyle: Int {
    case watercolor, papercut, glow, ink, constellation, stainedGlass, neon, frost
}

struct World: Identifiable {
    let id: Int
    let key: String
    let nameEN: String
    let nameZH: String
    let mediumEN: String
    let mediumZH: String
    let blurbEN: String
    let blurbZH: String
    let style: ArtStyle
    /// True when the backdrop is dark and UI text should be light.
    let darkBackdrop: Bool
    let thread: RGB
    let tangle: RGB
    let node: RGB
    let accent: RGB
    let source: String

    var pictures: [Picture] { Catalog.shared.pictures(world: id) }
}

enum WorldList {
    static let all: [World] = [
        World(id: 0, key: "meadow", nameEN: "Dawn Meadow", nameZH: "晨光草地",
              mediumEN: "Watercolor", mediumZH: "水彩",
              blurbEN: "Dew on every thread, and the whole day ahead.",
              blurbZH: "每根线上都挂着露珠，一整天还在前面。",
              style: .watercolor, darkBackdrop: false,
              thread: .h("5E9C6A"), tangle: .h("E5735B"), node: .h("FFFFFF"), accent: .h("F29E8E"),
              source: PictureSource.meadow),
        World(id: 1, key: "lantern", nameEN: "Lantern Town", nameZH: "灯笼小镇",
              mediumEN: "Paper-cut", mediumZH: "剪纸",
              blurbEN: "Red strings and paper lanterns at dusk.",
              blurbZH: "黄昏里的红线和纸灯笼。",
              style: .papercut, darkBackdrop: true,
              thread: .h("FFD58A"), tangle: .h("FF5C5C"), node: .h("E8483B"), accent: .h("FFB547"),
              source: PictureSource.lantern),
        World(id: 2, key: "coral", nameEN: "Coral Deep", nameZH: "珊瑚深海",
              mediumEN: "Bioluminescence", mediumZH: "荧光",
              blurbEN: "Glowing threads drift where the sunlight ends.",
              blurbZH: "阳光照不到的地方，发光的线轻轻漂着。",
              style: .glow, darkBackdrop: true,
              thread: .h("7DF9E8"), tangle: .h("FF8FA8"), node: .h("F4F0FF"), accent: .h("6EE7F2"),
              source: PictureSource.coral),
        World(id: 3, key: "ink", nameEN: "Ink Mountains", nameZH: "水墨山水",
              mediumEN: "Ink wash", mediumZH: "水墨",
              blurbEN: "Brushstrokes, mist, and a little red seal.",
              blurbZH: "笔墨、云雾，和一枚小小的红印。",
              style: .ink, darkBackdrop: false,
              thread: .h("2B2926"), tangle: .h("C8402F"), node: .h("1E1C1A"), accent: .h("C8402F"),
              source: PictureSource.ink),
        World(id: 4, key: "stars", nameEN: "Starlight", nameZH: "星河",
              mediumEN: "Constellations", mediumZH: "星座",
              blurbEN: "Connect the stars. Someone up there is waiting.",
              blurbZH: "把星星连起来，上面有谁在等你。",
              style: .constellation, darkBackdrop: true,
              thread: .h("CFE3FF"), tangle: .h("FF9E7A"), node: .h("FFFFFF"), accent: .h("B9A6FF"),
              source: PictureSource.stars),
        World(id: 5, key: "autumn", nameEN: "Autumn Wood", nameZH: "秋林",
              mediumEN: "Stained glass", mediumZH: "彩绘玻璃",
              blurbEN: "Light pours through leaves of red and gold.",
              blurbZH: "光穿过红色与金色的叶子洒下来。",
              style: .stainedGlass, darkBackdrop: false,
              thread: .h("4A2C1A"), tangle: .h("D93B2B"), node: .h("F5B841"), accent: .h("E8702A"),
              source: PictureSource.autumn),
        World(id: 6, key: "neon", nameEN: "Neon Rain", nameZH: "霓虹雨夜",
              mediumEN: "Neon", mediumZH: "霓虹",
              blurbEN: "Rain on the window, lo-fi on the radio.",
              blurbZH: "雨打着窗，收音机里放着慢歌。",
              style: .neon, darkBackdrop: true,
              thread: .h("6FF3FF"), tangle: .h("FF4F8B"), node: .h("FFFFFF"), accent: .h("FF6EC7"),
              source: PictureSource.neon),
        World(id: 7, key: "snow", nameEN: "Snow Cabin", nameZH: "雪夜小屋",
              mediumEN: "Frost", mediumZH: "霜花",
              blurbEN: "Aurora overhead, cocoa by the window.",
              blurbZH: "头顶是极光，窗边有热可可。",
              style: .frost, darkBackdrop: true,
              thread: .h("E8F4FF"), tangle: .h("FF8A8A"), node: .h("FFFFFF"), accent: .h("8FD8FF"),
              source: PictureSource.snow),
    ]
}

/// Parses every world's pictures once.
final class Catalog {
    static let shared = Catalog()
    private(set) var byWorld: [[Picture]] = []
    private(set) var issues: [String] = []

    private init() {
        for w in WorldList.all {
            let r = PictureParser.parse(w.source)
            byWorld.append(r.pictures)
            issues += r.issues
        }
    }

    func pictures(world: Int) -> [Picture] { world < byWorld.count ? byWorld[world] : [] }

    func picture(id: String) -> (world: Int, index: Int, picture: Picture)? {
        for (w, list) in byWorld.enumerated() {
            if let i = list.firstIndex(where: { $0.id == id }) { return (w, i, list[i]) }
        }
        return nil
    }

    var totalCount: Int { byWorld.reduce(0) { $0 + $1.count } }
}
