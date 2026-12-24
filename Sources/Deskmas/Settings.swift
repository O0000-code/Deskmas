// What the user chose. Kept in the app's own preferences.
import SwiftUI

/// How the snow is drawn. The snow itself is the same in all of them.
enum Look: String, CaseIterable, Identifiable { case fresh, ridge, aftersnow, oil, washi, crystal, glass, pixel, strata, grain
    var id: Self { self }
    var number: Int { Look.allCases.firstIndex(of: self)! }
    /// How the flakes, the frost and the ice are drawn that go with it; the constants are in Shaders.metal.
    var style: Float { switch self { case .glass: 1; case .strata: 2; case .grain: 3; case .pixel: 4; case .fresh, .ridge, .aftersnow: 5; default: 0 } }
    /// How the village is drawn that goes with it; the constants are in village.metal: painted, cut from paper, of frosted glass, in dots, in pixels.
    var craft: Float { switch self { case .fresh, .ridge, .aftersnow, .oil: 0; case .glass, .crystal: 2; case .grain: 3; case .pixel: 4; default: 1 } }
    /// What it sounds like when it is touched.
    var matter: String { switch self { case .crystal, .glass: "ice"; case .washi: "paper"; case .pixel: "pixel"; default: "snow" } }
    /// It wants to know where the surface was when the weather changed.
    var layered: Bool { self == .strata || self == .washi || self == .oil }
    /// It takes its light from the wallpaper.
    var lit: Bool { self == .fresh || self == .ridge }
    var title: String { switch self {
        case .fresh: say("Fresh snow", "真雪"); case .ridge: say("Hills in mist", "雾中远山"); case .aftersnow: say("After snow", "雪霁"); case .oil: say("Oil paint", "油画")
        case .washi: say("Layered paper", "叠纸雪"); case .crystal: say("Ice crystal", "冰晶"); case .glass: say("Frosted glass", "磨砂"); case .pixel: say("Pixels", "像素"); case .strata: say("Layers", "雪层"); case .grain: say("Grain", "颗粒") } }
    var note: String { switch self {
        case .fresh: say("Lit by your wallpaper", "光线取自当前壁纸"); case .ridge: say("Three mountain ranges in the snow", "雪中透出三层远山"); case .aftersnow: say("Powder in low morning sun", "清晨斜光下的粉雪");
        case .oil: say("Palette knife and brushwork", "刮刀与笔触的质感"); case .washi: say("A sheet of torn paper per snowfall", "每场雪叠加一层手撕纸"); case .crystal: say("Clear ice under fine frost", "细霜下的透明冰面")
        case .glass: say("Tinted by your wallpaper", "透出壁纸的颜色"); case .pixel: say("Two-colour pixel art", "双色像素风格"); case .strata: say("A new line every 15 minutes", "每 15 分钟新增一道纹理"); case .grain: say("Built from dots, like print", "由细点组成，类似印刷网点") } }
}
enum Amount: String, CaseIterable, Identifiable { case natural, light, medium, heavy, frost
    var id: Self { self }
    var title: String { switch self { case .natural: say("Natural", "自然变化"); case .light: say("Light snow", "持续小雪"); case .medium: say("Snow", "持续中雪"); case .heavy: say("Heavy snow", "持续大雪"); case .frost: say("Frost only", "仅结霜") } }
    var note: String { switch self { case .natural: say("Cycles through snow, thaw, ice and frost", "下雪、停雪、融化、结冰和结霜循环进行"); case .light: say("Sparse flakes that never stop", "雪花稀疏，持续不停"); case .medium: say("Steady snow that never melts", "雪势平稳，积雪不融化"); case .heavy: say("Dense snow that never melts", "雪花密集，积雪不融化"); case .frost: say("No snow. Frost grows along window edges", "不下雪，窗口边缘逐渐结霜") } }
}
/// What the snow is like when it comes loose.
enum Feel: String, CaseIterable, Identifiable { case powder, mixed, clumps
    var id: Self { self }
    var title: String { switch self { case .powder: say("Powder", "粉雪"); case .mixed: say("Mixed", "混合"); case .clumps: say("Clumps", "结块") } }
    var note: String { switch self { case .powder: say("Dry and loose. Slides off like fine sand.", "干燥松散，滑落时如细沙。"); case .mixed: say("Mostly powder with small clumps.", "以粉雪为主，夹杂小块。"); case .clumps: say("Moist. Falls off in clumps.", "湿润黏结，成块掉落。") } }
    var fine: Float { switch self { case .powder: 0.88; case .mixed: 0.5; case .clumps: 0.12 } }
}
enum Depth: String, CaseIterable, Identifiable { case thin, middle, deep
    var id: Self { self }
    var title: String { switch self { case .thin: say("Thin", "薄"); case .middle: say("Medium", "适中"); case .deep: say("Deep", "厚") } }
    var limit: Float { switch self { case .thin: 12; case .middle: 20; case .deep: 32 } }
}
enum Breeze: String, CaseIterable, Identifiable { case calm, light, strong
    var id: Self { self }
    var title: String { switch self { case .calm: say("Calm", "无风"); case .light: say("Light", "微风"); case .strong: say("Strong", "大风") } }
    var note: String { switch self { case .calm: say("Snow falls straight down.", "雪花垂直飘落。"); case .light: say("Snow drifts gently, with occasional gusts.", "雪花轻微倾斜，偶有阵风。"); case .strong: say("Snow blows sideways, with longer gusts.", "雪花明显倾斜，阵风更久。") } }
    var force: Float { switch self { case .calm: 0.3; case .light: 1; case .strong: 2.3 } }
}

final class Settings: ObservableObject {
    static let shared = Settings()
    private static let store = opt("store").flatMap { UserDefaults(suiteName: $0) } ?? .standard        // tests use a store of their own

    @Published var snowing: Bool { didSet { save("snowing", snowing) } }
    @Published var look: Look { didSet { save("look", look.rawValue) } }
    @Published var depth: Depth { didSet { save("depth", depth.rawValue) } }
    @Published var amount: Amount { didSet { save("amount", amount.rawValue) } }
    @Published var breeze: Breeze { didSet { save("breeze", breeze.rawValue) } }
    @Published var feel: Feel { didSet { save("feel", feel.rawValue); Bank.fine = feel.fine } }
    @Published var village: Bool { didSet { save("village", village) } }
    /// Whether decorations are out, which style, and which things of it. Every style remembers its own choice.
    @Published var decor: Bool { didSet { save("decor", decor) } }
    @Published var school: School { didSet { save("school", school.rawValue) } }
    @Published var pieces: [String: [String]] { didSet { save("pieces", pieces) } }
    @Published var lamps: Lamps { didSet { save("lamps", lamps.rawValue) } }
    func chosen(_ s: School) -> Set<String> { pieces[s.rawValue].map(Set.init) ?? s.usual }
    @Published var onWindows: Bool { didSet { save("onWindows", onWindows) } }
    @Published var onDock: Bool { didSet { save("onDock", onDock) } }
    @Published var inFront: Bool { didSet { save("inFront", inFront) } }
    @Published var pointer: Bool { didSet { save("pointer", pointer) } }
    @Published var restOnBattery: Bool { didSet { save("restOnBattery", restOnBattery) } }
    @Published var sound: Bool { didSet { save("sound", sound) } }
    @Published var volume: Double { didSet { save("volume", volume) } }
    @Published var place: Place { didSet { save("place", place.rawValue) } }
    @Published var tune: Tune { didSet { save("tune", tune.rawValue) } }
    @Published var noises: Bool { didSet { save("noises", noises) } }
    @Published var giveWay: Bool { didSet { save("giveWay", giveWay) } }
    @Published var folderSet: String { didSet { save("folderSet", folderSet) } }

    private init() {
        let d = Settings.store
        func flag(_ k: String, _ v: Bool) -> Bool { d.object(forKey: k) as? Bool ?? v }
        func pick<T: RawRepresentable>(_ k: String, _ v: T) -> T where T.RawValue == String { (opt(k) ?? d.string(forKey: k)).flatMap(T.init(rawValue:)) ?? v }
        snowing = opt("snowing").map { $0 == "yes" } ?? flag("snowing", false)
        look = pick("look", .fresh); depth = pick("depth", .middle); amount = pick("amount", .natural); breeze = pick("breeze", .light); feel = pick("feel", .mixed); village = opt("village").map { $0 == "yes" } ?? flag("village", false)
        decor = opt("school") != nil || flag("decor", false); school = pick("school", .plates); pieces = opt("pieces").flatMap { p in opt("school").map { [$0: p.split(separator: ",").map(String.init)] } } ?? d.dictionary(forKey: "pieces") as? [String: [String]] ?? [:]; lamps = pick("lamps", .evening)
        onWindows = flag("onWindows", true); onDock = opt("dock") != nil || flag("onDock", true); inFront = argv.contains("--front") || flag("inFront", false)
        pointer = flag("pointer", true); restOnBattery = flag("restOnBattery", false); folderSet = d.string(forKey: "folderSet") ?? "pendant"
        sound = opt("sound").map { $0 == "yes" } ?? flag("sound", false); volume = d.object(forKey: "volume") as? Double ?? 0.6; place = pick("place", .outside); tune = pick("tune", .none); noises = flag("noises", true); giveWay = flag("giveWay", true); Bank.fine = feel.fine
    }
    private func save(_ k: String, _ v: Any) { Settings.store.set(v, forKey: k) }
}
