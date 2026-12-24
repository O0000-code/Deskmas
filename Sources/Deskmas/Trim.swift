// The decorations: which school is out, which window each thing stands on, and when it is painted. They share the wind, the windows, the Dock and the snow with everything else on the desk.
import AppKit
import Metal
import QuartzCore
import simd

/// Ten ways of making a winter thing. One of them is out at a time.
enum School: String, CaseIterable, Identifiable { case plates, torn, bit, straw, wool, cut, print, wood, home, ice
    var id: Self { self } }
struct Thing { let id: String, title: String, on: Bool, hat: Bool, make: () -> Piece
    init(_ id: String, _ t: String, on: Bool = false, hat: Bool = false, _ f: @escaping () -> Piece) { self.id = id; title = t; self.on = on; self.hat = hat; make = f } }
/// When candles and lamps burn.
enum Lamps: String, CaseIterable, Identifiable { case evening, always, never
    var id: Self { self } }

extension School {
    /// What there is, in the order in which it is painted. One hangs, one stands on a window, one is a hat for the Dock; the rest can be added.
    var items: [Thing] { switch self {
        case .plates: [Thing("viscum", say("Mistletoe", "槲寄生"), on: true) { Mistletoe() }, Thing("robin", say("Robin", "知更鸟"), on: true) { Bird() }, Thing("holly", say("Holly", "冬青"), on: true, hat: true) { Hat("holly", "holly", sink: 9, e: 0.05, sh: Shade(b: 2.5, dy: 2, a: 0.28)) }, Thing("wren", say("Wren", "鹪鹩"), hat: true) { Wren() }, Thing("rosa", say("Rose hips", "蔷薇果枝")) { RoseHips() }]
        case .torn: [Thing("cat", say("Cat", "猫"), on: true) { Cat() }, Thing("sock", say("Stocking", "圣诞袜"), on: true) { Hung("sock", "sock", at: 0.90, len: 58, ax: 0.20, ay: 0.01, col: 0xd9c9a6, cw: 2.4, sh: Shade(b: 3.5, dy: 3, a: 0.26), c: 0.9, film: true) }, Thing("crown", say("Paper crown", "纸冠"), on: true, hat: true) { Hat("crown", "crown", sink: 7, e: 0, g: 700, grid: 3, sh: Shade(b: 2, dy: 1.6, a: 0.26)) }, Thing("fox", say("Fox", "狐狸")) { Fox() }, Thing("owl", say("Owl", "猫头鹰")) { Owl() }, Thing("dorm", say("Dormouse", "睡鼠"), hat: true) { Dormouse() }]
        case .bit: [Thing("mouse", say("Mouse with a tree", "运树的老鼠"), on: true) { Mouse() }, Thing("puck", say("Wrapped mouse", "鼠标礼物"), on: true) { Puck() }, Thing("b_cap", say("Cap", "圣诞帽"), on: true, hat: true) { BitCap() }, Thing("chim", say("Chimney", "烟囱")) { Chimney() }, Thing("b_dog", say("Sleeping dog", "睡着的狗")) { BitDog() }]
        case .straw: [Thing("himmeli", say("Himmeli", "麦秆吊饰"), on: true) { Himmeli() }, Thing("goat", say("Straw goat", "麦秆山羊"), on: true) { Standee("goat", "goat", at: -86, ax: 0.45, lean: Lean(2.7, 0.07, 0.5), wind: 0.10, kick: 0.9, sh: Shade(b: 4, dy: 3, a: 0.26)) }, Thing("star", say("Straw star", "麦秆星"), on: true, hat: true) { StrawStar() }]
        case .wool: [Thing("mitts", say("Mittens", "连指手套"), on: true) { Mittens() }, Thing("scarf", say("Scarf", "围巾"), on: true) { Scarf() }, Thing("hat", say("Bobble hat", "绒球帽"), on: true, hat: true) { PomHat() }, Thing("ball", say("Ball of yarn", "毛线球")) { YarnBall() }]
        case .cut: [Thing("lamp", say("Lamplighter", "点灯人"), on: true) { Lamplighter() }, Thing("zoe", say("Turning lantern", "转影灯"), on: true) { Zoetrope() }, Thing("roof", say("Rooftops", "屋顶"), on: true, hat: true) { PaperRoof() }, Thing("arch", say("Candle arch", "烛拱")) { CandleArch() }, Thing("girl", say("Girl with a tree", "拖树的女孩")) { TreeGirl() }]
        case .print: [Thing("mobile", say("Mobile", "平衡吊饰"), on: true) { Mobile() }, Thing("deer", say("Deer", "鹿"), on: true) { Standee("deer", "m_deer", at: -92, lean: Lean(4.2, 0.09, 0.8), wind: 0.06, sh: Shade(b: 3.5, dy: 3, dx: 2, a: 0.24)) }, Thing("cone", say("Party hat", "尖顶纸帽"), on: true, hat: true) { let h = Hat("cone", "m_cone", sink: 8, e: 0.32, sh: Shade(b: 3, dy: 2.2, a: 0.26)); h.sq = Spring(4, 0.12); return h }, Thing("tree", say("Tree", "圣诞树")) { Standee("tree", "m_tree", at: -176, lean: Lean(4.2, 0.09, 0.8), wind: 0.06, sh: Shade(b: 3.5, dy: 3, dx: 2, a: 0.24)) }]
        case .wood: [Thing("pyramid", say("Christmas pyramid", "圣诞金字塔"), on: true) { Pyramid() }, Thing("fan", say("Fan-tailed bird", "扇翅鸟"), on: true) { FanBird() }, Thing("shako", say("Nutcracker’s hat", "胡桃夹子军帽"), on: true, hat: true) { Hat("shako", "shako", sink: 9, e: 0.20, g: 3600, sh: Shade(b: 4, dy: 3, a: 0.32)) }, Thing("smoker", say("Smoking watchman", "吐烟的守夜人")) { Smoker() }, Thing("finch", say("Bullfinch", "红腹灰雀")) { Finch() }]
        case .home: [Thing("garland", say("Apple and gingerbread garland", "苹果姜饼串"), on: true) { Garland() }, Thing("dog", say("Sleeping dog", "睡着的狗"), on: true) { HomeDog() }, Thing("lucia", say("Lucia crown", "露西亚烛冠"), on: true, hat: true) { LuciaCrown() }, Thing("clip", say("Candle clip", "烛夹")) { CandleClip() }, Thing("apples", say("Apple sprig", "苹果枝")) { Hung("apples", "h_apples", at: 0.945, len: 42, ax: 0.55, col: 0xb5402f, sh: Shade(b: 4, dy: 3, a: 0.20)) }]
        case .ice: [Thing("skaters", say("Skaters", "滑冰的人"), on: true) { Skaters() }, Thing("skates", say("Skates", "冰鞋"), on: true) { Hung("skates", "a_skates", at: 0.90, len: 32, ay: 0.01, col: 0x6b4a30, sh: Shade(b: 5, dy: 4, a: 0.28), c: 0.5, k: 0.8, turn: 0.35) }, Thing("a_hat", say("Black felt hat", "黑毡帽"), on: true, hat: true) { Hat("a_hat", "a_hat", sink: 10, e: 0.08, g: 2000, sh: Shade(b: 4, dy: 3, a: 0.32)) }, Thing("kolf", say("Kolf players", "打冰球的人")) { Kolf() }, Thing("sledge", say("Horse sledge", "马拉雪橇")) { Sledge() }] } }
    var usual: Set<String> { Set(items.filter(\.on).map(\.id)) }
}

final class Trim {
    static let shared = Trim()
    // What every piece may ask for.
    static var clock = 0.0, calm = false, dusk = false, dark = false, dockEnd: Float?
    private static weak var here: Scene?                                                          // the display whose turn it is
    /// The wind at a place, in points per second.
    static func wind(_ p: V2) -> Float { guard let s = here else { return 0 }; let q = p - s.origin; return q.x > -40 && q.x < s.W + 40 && q.y > -40 && q.y < s.H + 40 ? s.air.wind(q).x * 1.25 : 0 }
    /// The surface that something falling past p has just reached: a window, its snow, the Dock, or the lower edge of the desk.
    static func land(_ p: V2, _ step: Float) -> Float? { guard let s = here else { return nil }; let q = p - s.origin
        for d in s.banks.values { if let t = s.shelf(d).top(q.x), q.y >= t.y, q.y - step <= t.y + 1.5 { return t.y + s.origin.y } }; return q.y >= s.H - 2 ? s.origin.y + s.H - 2 : nil }

    private(set) var pieces: [Piece] = [], school: School?; private var out: Set<String> = [], plots: [String: Plot] = [:], seen: [Int: Int] = [:], turn = 0, frame = -1.0, looked = -9.0, override: (Bool, Bool)?, lamps = Lamps.evening, dock: DockShape?, docked = 0, slot = -1, day = -1, looks: [ObjectIdentifier: Int] = [:]
    let grip = Grip()
    var isOut: Bool { !pieces.isEmpty }

    /// Brings out what the settings ask for, and puts the rest away.
    func dress(_ s: School?, _ ids: Set<String>) {
        if s != school { pieces = []; plots = [:]; Plates.forget(); school = s; slot = -1 }; out = ids; guard let s else { grip.let_(go: true); return }
        settle(); let all = s.items.filter { ids.contains($0.id) }; pieces = all.map { i in pieces.first { $0.id == i.id } ?? i.make() }; plots = plots.filter { p in pieces.contains { $0.id == p.key } }; grip.let_(go: true) }
    /// Touching one lamp lights them all, or puts them out, until the hour does it.
    func toggleLights() { let h = lampsBurn; override = (!Trim.dusk, h); Trim.dusk.toggle() }
    /// Whether the lamps burn now: by the hour or the settings, unless a touch has changed it.
    private func settle() { let b = lampsBurn; if let o = override, o.1 != b || lamps != Settings.shared.lamps { override = nil }; lamps = Settings.shared.lamps; Trim.dusk = override?.0 ?? b }
    private var lampsBurn: Bool { switch Settings.shared.lamps { case .always: return true; case .never: return false
        case .evening: let c = Calendar.current.dateComponents([.hour, .minute], from: Date()), h = Double(c.hour ?? 12) + Double(c.minute ?? 0) / 60; return opt("dusk").map { $0 == "yes" } ?? (h >= 16.5 || h < 7.5) } }
    /// An icon of the Dock jumps, because its app starts: the hat on it goes up too.
    func hop(_ r: ClosedRange<Double>) { for case let h as Hat in pieces where r.contains(Double(h.seat.x)) { h.toss(520) } }
    /// A window, or the Dock, that has houses on it as well: where they have to make room, counted from its left end; on the Dock, from where that end is when no icon grows.
    func taken(_ id: Int) -> [ClosedRange<Float>] {
        if id == Bank.dock { guard let d = dock, d.slots.indices.contains(slot), pieces.contains(where: { $0.place == .dock }) else { return [] }; let a = Float(d.slots[slot].minX - d.rest.minX); return [(a - 6)...(a + Float(d.slots[slot].width) + 6)] }
        return pieces.compactMap { p in guard p.host == id, !p.roams else { return nil }; let n = p.need, x = n.part > 0 && n.u == 0 ? p.seat.w * n.part : n.u < 0 ? p.seat.w + n.u : n.u; return (x - n.l - 6)...(x + n.r + 6) } }

    // MARK: one frame
    /// Called by every display once in a frame, when its windows and its snow are up to date.
    func step(_ s: Scene, _ dt: Float) {
        guard !pieces.isEmpty else { return }; Trim.here = s; let now = s.now, main = s.isMain
        if now != frame { frame = now; Trim.clock += Double(dt); Trim.calm = s.calmed; settle()
            // Counted in frames, not in seconds: after a frame that took long, the windows are still there.
            turn += 1; for p in pieces where p.host.map({ turn - (seen[$0] ?? -99) > 6 }) == true { leave(p, now) }; seen = seen.filter { turn - $0.value < 100 }
            watchDock(s); if turn - docked > 2 { for p in pieces where p.place == .dock { p.shown = 0 } } }
        for id in s.banks.keys { seen[id] = turn }; let k = dock.flatMap { s.frame.intersects($0.now) && $0.now.maxY <= s.frame.maxY + 6 && $0.now.maxY > s.frame.maxY - 60 ? $0 : nil }; if k != nil { docked = turn }          // a hidden Dock lies below its display, and may lie on the next one
        if main, now - looked > 2 { looked = now; Trim.dark = s.dim }
        let n = max(1, Int((dt / 0.0085).rounded(.up))), h = dt / Float(n)
        for p in pieces { switch p.place {
            case .sky, .ground: guard main else { continue }; p.seat = Seat(x: s.origin.x, y: s.origin.y + s.beam - 32, w: s.W, h: s.H - s.beam + 32); p.shown = min(1, p.shown + dt * 2.5); p.veil = 1; for _ in 0..<n { p.step(h) }
            case .dock: guard let d = k else { continue }; guard d.items.indices.contains(slot) else { p.shown = 0; continue }
                let r = d.items[slot], w = Float(r.width), over = s.pointer.map { r.insetBy(dx: 0, dy: -4).contains(CGPoint(x: Double($0.x), y: Double($0.y))) } ?? false          // the name of the icon appears there
                let was = p.seat.x; p.seat = Seat(x: Float(r.midX), y: Float(r.minY) + 6 + w * 0.10, w: w, k: w / 62); if p.shown == 0 || abs(was - p.seat.x) > 200 { (p as? Hat)?.toss() }; p.shown = 1; p.veil += ((over ? 0 : 1) - p.veil) * min(1, dt * (over ? 22 : 9)); for _ in 0..<n { p.step(h) }
            case .ledge: ledge(p, s, dt, n, h, now) } }
        if main { paint(s) }; grip.step(self, s)
    }
    /// The hat keeps to one icon for a day.
    private func watchDock(_ s: Scene) {
        guard pieces.contains(where: { $0.place == .dock || $0 is Fox }) else { return }; let near = dock.map { d in s.pointer.map { Double($0.x) > d.now.minX - 60 && Double($0.x) < d.now.maxX + 60 && Double($0.y) > d.now.minY - 70 } ?? false } ?? false
        dock = s.pretend.map { $0.dock } ?? Desk.dock(near: near || dock?.calm == false); Trim.dockEnd = dock.map { Float($0.rest.maxX) }
        let today = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0; guard let d = dock, d.items.count == d.slots.count else { return }
        if slot < 0 || day != today || slot >= d.slots.count || d.slots[slot].width < 40 { day = today; let good = d.slots.indices.dropFirst(1).filter { d.slots[$0].width > 40 }, few = Array(good.dropLast(good.count > 4 ? 1 : 0)); slot = few.isEmpty ? -1 : few[today % few.count] } }

    private func ledge(_ p: Piece, _ s: Scene, _ dt: Float, _ n: Int, _ h: Float, _ now: Double) {
        if p.host == nil { p.shown = max(0, p.shown - dt * 9); if p.shown == 0, now - p.lost > 0.35, now - p.since > 0.25, let d = seek(p, s) { p.host = d.id; p.since = now; p.lost = 0; p.seat = Seat(); place(p, d, s, 99); p.shown = 0.001 }; return }
        guard let d = s.banks[p.host!], s.mine(d) else { return }; let was = p.seat; place(p, d, s, dt); let to = p.seat, hidden = !fits(p, d, s, loose: true)
        if hidden { if p.lost == 0 { p.lost = now } else if now - p.lost > 2.5, let e = seek(p, s), e.id != d.id { leave(p, 0); return } } else { p.lost = 0 }                                       // something else lies over it: after a while it goes where it can be seen
        // The window was pushed against the menu bar, or made too small: there is no room for it any more.
        if !roomy(p, d, s) { p.shown = max(0, p.shown - dt * 3.2); if p.shown == 0 { leave(p, now); return } } else { p.shown = min(1, p.shown + dt * 3.2) }; let jump = abs(to.x - was.x) > 300 || p.since == now
        for i in 1...n { if !jump { let k = Float(i) / Float(n); p.seat.x = was.x + (to.x - was.x) * k; p.seat.y = was.y + (to.y - was.y) * k }; p.step(h) }; p.seat = to
        let hand = s.pointer.map { p.covers($0) && d.rect.contains(CGPoint(x: Double($0.x), y: Double($0.y))) } ?? false; p.veil += ((hand ? 0.12 : 1) - p.veil) * min(1, dt * (hand ? 16 : 6)) }                  // what the pointer is after lies under it: it becomes clear as glass

    private func leave(_ p: Piece, _ now: Double) { p.host = nil; p.lost = now; p.floor = { _ in 0 }; if grip.held === p { grip.let_(go: true) } else { p.drop() }; p.left() }

    private func place(_ p: Piece, _ d: Bank, _ s: Scene, _ dt: Float) {
        let need = p.need, w = Float(d.rect.width), x = need.part > 0 && need.u == 0 ? w * need.part : need.u < 0 ? w + need.u : need.u
        // In deep snow it stands on the snow, up to its ankles.
        func deep(_ d: Bank, _ a: Float, _ b: Float) -> Float { let i = max(0, d.column(a)), j = min(d.h.count - 1, d.column(b)); guard j >= i else { return 0 }; var t: Float = 0; for c in i...j { t += d.h[c] }; return max(0, t / Float(j - i + 1) - 3.5) * 0.9 }
        let left = Float(d.rect.minX); p.floor = { [weak d] x in d.map { deep($0, x - left - 16, x - left + 16) } ?? 0 }
        let lift = p.roams ? 0 : p.over ? deep(d, x - 12, x + 12) * 1.1 + 0.5 : deep(d, x - need.l * 0.5, x + need.r * 0.5)
        p.seat = Seat(x: left, y: Float(d.rect.minY), w: w, h: Float(d.rect.height), vx: d.vel.x, ax: clamp(d.pull.x, -16000, 16000), lift: p.seat.lift + (lift - p.seat.lift) * min(1, dt * 3)) }

    /// Whether a piece has room on a window, and enough of that place is open to view.
    private func fits(_ p: Piece, _ d: Bank, _ s: Scene, loose: Bool = false) -> Bool {
        guard d.id != Bank.dock else { return false }; let n = p.need, w = Float(d.rect.width), x = n.part > 0 && n.u == 0 ? w * n.part : n.u < 0 ? w + n.u : n.u, a = x - n.l, b = x + n.r
        if !loose { guard a >= 14 || p.over, b <= w - (n.u < 0 ? -1 : 14) || p.over, Float(d.rect.minY - s.frame.minY) - s.beam >= n.up * 0.92 else { return false } }
        let i = d.column(max(0, a)), j = d.column(min(w, b)); guard j >= i, d.seen.count > j else { return false }; var open = 0; for c in i...j where d.seen[c] > 0.5 { open += 1 }; return Float(open) >= Float(j - i + 1) * (loose ? 0.35 : p.roams ? 0.7 : 0.9) }
    /// It may stay: a window that moves gets less strict rules than a new one.
    private func roomy(_ p: Piece, _ d: Bank, _ s: Scene) -> Bool { let n = p.need, w = Float(d.rect.width), x = n.part > 0 && n.u == 0 ? w * n.part : n.u < 0 ? w + n.u : n.u
        return Float(d.rect.minY - s.frame.minY) - s.beam >= n.up * 0.62 && (p.over || x - n.l >= -8 && x + n.r <= w + 8) }
    /// The window in front that has room for it. One thing to a window, as long as there are enough windows; and rather where nothing else lies behind it.
    private func seek(_ p: Piece, _ s: Scene) -> Bank? {
        let all = s.stack.compactMap { w in s.banks[w.id].map { ($0, w) } }.filter { d, _ in s.mine(d) && fits(p, d, s) && room(p, d) }; if all.isEmpty { return nil }
        func price(_ d: Bank, _ i: Int) -> Float { let n = p.need, w = Float(d.rect.width), x = n.part > 0 && n.u == 0 ? w * n.part : n.u < 0 ? w + n.u : n.u, above = CGRect(x: d.rect.minX + Double(x - n.l), y: d.rect.minY - Double(n.up), width: Double(n.l + n.r), height: Double(n.up)), back = s.stack.drop { $0.id != d.id }.dropFirst().filter { $0.rect.intersects(above) }.map { let q = $0.rect.intersection(above); return q.width * q.height }.max() ?? 0
            return Float(i) + (pieces.contains { $0 !== p && $0.host == d.id } ? 6 : 0) + Float(back / max(1, above.width * above.height)) * 2.5 }
        return all.enumerated().min { price($0.element.0, $0.offset) < price($1.element.0, $1.offset) }?.element.0 }
    private func room(_ p: Piece, _ d: Bank) -> Bool { let n = p.need, w = Float(d.rect.width); func span(_ n: (u: Float, part: Float, l: Float, r: Float, up: Float)) -> (Float, Float) { let x = n.part > 0 && n.u == 0 ? w * n.part : n.u < 0 ? w + n.u : n.u; return (x - n.l, x + n.r) }
        let a = span(n); return !pieces.contains { q in guard q !== p, q.host == d.id else { return false }; if q.over != p.over { return false }; if q.roams || p.roams { return q.roams == p.roams || w < 640 }; let b = span(q.need); return a.0 < b.1 + 8 && b.0 < a.1 + 8 } }

    // MARK: painting
    /// How often this display has to paint its front because of what stands there: 0 not at all ... 3 in every frame.
    func pace(_ s: Scene) -> Int { var n = 0, look = Hasher(); for p in pieces where p.place == .ledge || p.place == .dock { let mine = p.host.map({ s.banks[$0] != nil }) ?? (p.shown > 0); if !mine { continue }
        // A window that came to the front, a hat on an icon that grows: the piece itself is at rest, and yet it looks different.
        look.combine(p.id); look.combine(p.seat.x); look.combine(p.seat.k); if p.place == .ledge { let c = covers(p, s); look.combine(c); if c == nil { continue } }; n = max(n, p.shown < 1 && p.shown > 0 || p.veil < 0.99 && p.veil > 0.13 ? 2 : 0, p.pace) }; let now = look.finalize(), key = ObjectIdentifier(s); if looks[key] != now { looks[key] = now; return 3 }; return n }
    /// Something that hangs above the desk moves so fast that every frame counts.
    func rush(_ s: Scene) -> Bool { s.isMain && pieces.contains { ($0.place == .sky || $0.place == .ground) && $0.pace == 3 && plots[$0.id]?.visible != false } }
    /// The windows in front of a thing. Nil: more than can be told apart, and then it is not there at all, neither for the eye nor for the pointer.
    func covers(_ p: Piece, _ s: Scene) -> [SIMD4<Float>]? { guard let d = p.host.flatMap({ s.banks[$0] }) else { return [] }; var hide: [SIMD4<Float>] = []; let box = CGRect(x: d.rect.minX - 60, y: d.rect.minY - 330, width: d.rect.width + 120, height: 640)
        for w in s.stack { if w.id == d.id { break }; if w.rect.intersects(box) { hide.append([Float(w.rect.minX) - s.origin.x, Float(w.rect.minY) - s.origin.y, Float(w.rect.width), Float(w.rect.height)]) } }; return hide.count > Easel.covers ? nil : hide }
    /// What stands on the windows of one display, for each window in two layers: behind the snow on its edge, and hanging over it. And what sits on the Dock.
    func easels(_ s: Scene) -> (on: [Int: (low: Easel, high: Easel)], dock: Easel)? {
        guard !pieces.isEmpty else { return nil }; var on: [Int: (low: Easel, high: Easel)] = [:]; let dock = Easel(px: s.scale); Trim.here = s
        for p in pieces where p.shown > 0.001 { let c: Easel; var ahead = V2(), hide: [SIMD4<Float>] = []
            switch p.place {
            case .sky, .ground: continue
            case .dock: c = dock
            case .ledge: guard let d = p.host.flatMap({ s.banks[$0] }) else { continue }; let l = on[d.id] ?? (Easel(px: s.scale), Easel(px: s.scale)); on[d.id] = l; c = p.over ? l.high : l.low; ahead = s.ahead(d); guard let w = covers(p, s) else { continue }; hide = w }
            c.behind(hide); c.hold { c.move(ahead - s.origin); c.fade(p.shown * p.veil); if p.place == .ledge, p.shown < 1 { c.move([0, -7 * (1 - p.shown) * (1 - p.shown)]) }; p.draw(c) } }
        return (on, dock) }
    /// What hangs above the desk has small windows of its own, behind the icons of the desk.
    private func paint(_ s: Scene) {
        guard let screen = s.screen else { return }; for p in pieces where p.place == .sky || p.place == .ground { let (o, z) = p.area([s.W, s.H]), r = CGRect(x: Double(o.x), y: Double(o.y), width: Double(z.x), height: Double(z.y)).integral.intersection(s.frame); if r.isNull || r.width < 8 || r.height < 8 { plots[p.id] = nil; continue }
            let q = plots[p.id].flatMap { $0.rect == r && $0.scale == s.scale ? $0 : nil } ?? { let q = Plot(r, screen); plots[p.id] = q; return q }()
            q.show(p, s) } }
}

/// A small clear window for one thing that hangs above the desk. The icons on the desk stay in front of it.
final class Plot { let rect: CGRect, scale: Float; private let window: NSWindow, layer = CAMetalLayer(), hanger = Hanger(); private var wait = 0, still = 0
    init(_ r: CGRect, _ s: NSScreen) { rect = r; scale = Float(s.backingScaleFactor); let H = (NSScreen.screens.first ?? s).frame.height, f = CGRect(x: r.minX, y: H - r.maxY, width: r.width, height: r.height)
        window = NSWindow(contentRect: f, styleMask: .borderless, backing: .buffered, defer: false); window.setFrame(f, display: false); window.level = .init(Int(CGWindowLevelForKey(.desktopIconWindow)) - 1); window.isOpaque = false; window.backgroundColor = .clear; window.hasShadow = false; window.ignoresMouseEvents = true; window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenNone]
        layer.device = GPU.kit?.device; layer.pixelFormat = .bgra8Unorm; layer.isOpaque = false; layer.contentsScale = s.backingScaleFactor; layer.frame = CGRect(origin: .zero, size: r.size); layer.drawableSize = CGSize(width: r.width * s.backingScaleFactor, height: r.height * s.backingScaleFactor); layer.colorspace = CGColorSpace(name: CGColorSpace.sRGB); layer.displaySyncEnabled = false
        let v = NSView(); v.wantsLayer = true; v.layer = layer; window.contentView = v; window.orderFrontRegardless() }
    deinit { window.close() }
    var visible: Bool { window.occlusionState.contains(.visible) }
    func show(_ p: Piece, _ s: Scene) {
        let pace = max(p.pace, p.shown < 1 ? 2 : 0), every = pace > 1 ? 1 : pace == 1 ? 3 : 20; wait += 1; if pace == 0 { still += 1 } else { still = 0 }; guard visible, wait >= every || still == 1 else { return }                                     // once more when it has come to rest
        wait = 0; guard let g = GPU.kit, let d = layer.nextDrawable(), let cb = g.queue.makeCommandBuffer() else { return }; let c = Easel(px: scale); c.hold { c.move([-Float(rect.minX), -Float(rect.minY)]); c.fade(p.shown); p.draw(c) }
        let q = MTLRenderPassDescriptor(), t = q.colorAttachments[0]!; t.texture = d.texture; t.loadAction = .clear; t.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0); guard let e = cb.makeRenderCommandEncoder(descriptor: q) else { return }
        hanger.paint(e, c, size: [Float(rect.width), Float(rect.height)]); e.endEncoding(); cb.present(d); cb.commit() }
}

/// Lets one take hold of a decoration. The panes never take a click; this clear panel of six points does, and it is only there while the pointer is on something that can be moved and nothing else lies there: no window of any size, no part of the Dock, no icon or widget of the desk. Whoever cannot be sure takes no click.
final class Grip { private final class Pad: NSView { weak var grip: Grip?
        override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
        override func mouseDown(with e: NSEvent) { grip?.down() }
        override func mouseDragged(with e: NSEvent) { grip?.moved() }
        override func mouseUp(with e: NSEvent) { grip?.up() } }
    static let size = 6.0
    private(set) var held: Piece?; private var panel: NSPanel?, on: Piece?, start = V2(), dragged = false, pressed = 0.0
    var hand: () -> V2 = { let l = NSEvent.mouseLocation; return [Float(l.x), Float((NSScreen.screens.first?.frame.height ?? 0) - l.y)] }
    var button: () -> Bool = { NSEvent.pressedMouseButtons & 1 == 1 }
    /// Tests have no desk, and say themselves what lies at a place.
    var trial: ((V2) -> Bool)?
    private var last = (p: V2(-9e3, 0), at: -9.0, free: false), finder: (pid: pid_t, e: AXUIElement)?, rest = -9.0
    var isThere: Bool { panel?.isVisible == true }
    /// Nothing is under the pointer any more; `go`: whatever is held is let go as well.
    func let_(go: Bool = false) { if go, let h = held { held = nil; h.drop() }; if held == nil { on = nil; panel?.orderOut(nil) } }
    func step(_ t: Trim, _ s: Scene) {
        guard s.screen != nil || trial != nil else { return }
        if held != nil { if button() { pressed = s.now } else if s.now - pressed > 0.25 { let_(go: true) }; return }                                   // the end of the pull got lost, on another desktop or with a display
        guard let p = s.pointer, s.frame.contains(CGPoint(x: Double(p.x), y: Double(p.y))) else { return }; if button() { return }
        guard Settings.shared.pointer, let q = t.pieces.last(where: { $0.shown > 0.9 && Grip.reach($0, p, s) }), trial?(p) ?? free(p, s.frame) else { let_(); return }; pressed = s.now; take(q, p) }
    @discardableResult func take(_ q: Piece, _ p: V2) -> NSPanel { let k = panel ?? make(), n = Grip.size; on = q; let H = (NSScreen.screens.first?.frame.height ?? 0); k.level = .init(q.place == .ledge ? 22 : Int(CGWindowLevelForKey(.desktopIconWindow)) + 1); k.setFrame(CGRect(x: Double(p.x) - n / 2, y: H - Double(p.y) - n / 2, width: n, height: n), display: false); if !k.isVisible { k.orderFrontRegardless() }; return k }

    /// Whether nothing but the bare desk lies here. An icon of the desk is something only the Finder can tell, and only to an app with the Accessibility permission.
    private func free(_ p: V2, _ display: CGRect) -> Bool {
        let t = CACurrentMediaTime(); if p == last.p, t - last.at < 0.15 { return last.free }; last = (p, t, false); guard t > rest, DockAccess.trusted, let f = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first?.processIdentifier else { return false }
        if finder?.pid != f { let e = AXUIElementCreateApplication(f); AXUIElementSetMessagingTimeout(e, 0.05); finder = (f, e) }
        var e: AXUIElement?, r: CFTypeRef?; let a = AXUIElementCopyElementAtPosition(finder!.e, p.x, p.y, &e)
        if a != .noValue { guard a == .success, let e else { rest = t + 1; return false }; AXUIElementSetMessagingTimeout(e, 0.05); guard AXUIElementCopyAttributeValue(e, kAXRoleAttribute as CFString, &r) == .success, ["AXGroup", "AXScrollArea"].contains(r as? String ?? "") else { return false } }          // a Finder that does not answer is left alone for a second
        last.free = Grip.clear(CGRect(x: Double(p.x), y: Double(p.y), width: 0, height: 0).insetBy(dx: -Grip.size / 2 - 1, dy: -Grip.size / 2 - 1), CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]], display); return last.free }
    /// No window lies here, however small, between the icons of the desk and this panel. What is as large as the display, and no ordinary window, is a pane that lets clicks through, or nobody could use this Mac: those of this app, that of the Dock (where the Dock really lies, `reach` knows), and what other apps draw over everything.
    static func clear(_ r: CGRect, _ all: [[String: Any]]?, _ display: CGRect) -> Bool {
        guard let all else { return false }; let low = Int(CGWindowLevelForKey(.desktopIconWindow))
        return !all.contains { w in guard let l = w[kCGWindowLayer as String] as? Int, l > low, l <= 22, w[kCGWindowAlpha as String] as? Double ?? 1 > 0.01, let b = w[kCGWindowBounds as String] as? NSDictionary, let f = CGRect(dictionaryRepresentation: b), f.intersects(r) else { return false }
            return l == 0 || !f.insetBy(dx: -1, dy: -1).contains(display) } }
    /// It is under the pointer, and no window lies there, in front of it or behind.
    static func reach(_ q: Piece, _ p: V2, _ s: Scene) -> Bool { let o = CGPoint(x: Double(p.x), y: Double(p.y))
        switch q.place { case .dock: return false
        case .sky, .ground: guard s.isMain else { return false }
        case .ledge: guard let h = q.host, s.banks[h] != nil, Trim.shared.covers(q, s) != nil else { return false } }
        return p.y > s.origin.y + s.beam && q.hit(p) && !s.stack.contains { $0.rect.contains(o) } && !s.overDock(o) }
    private func make() -> NSPanel { let r = CGRect(x: 0, y: 0, width: Grip.size, height: Grip.size), p = NSPanel(contentRect: r, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false); p.isOpaque = false; p.backgroundColor = NSColor(white: 1, alpha: 0.004); p.hasShadow = false; p.isReleasedWhenClosed = false; p.hidesOnDeactivate = false; p.ignoresMouseEvents = false; p.becomesKeyOnlyIfNeeded = true
        p.collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle, .fullScreenNone]; let v = Pad(frame: r); v.grip = self; p.contentView = v; panel = p; return p }
    private func down() { held = on; start = hand(); dragged = false }
    private func moved() { guard let h = held else { return }; let p = hand(); if !dragged, distance(p, start) > 4 { dragged = true; h.grab(start) }; if dragged { h.drag(p) } }
    private func up() { if let h = held { held = nil; if dragged { h.drop() } else { h.tap() } }; let_() }
}

extension Scene {
    var origin: V2 { [Float(frame.minX), Float(frame.minY)] }
    /// The display with the menu bar. That is where things hang.
    var isMain: Bool { pretend?.linked == false || frame.origin == .zero || opt("screen") != nil }
    /// The lower edge of the menu bar.
    var beam: Float { screen.map { Float(max(24, $0.frame.maxY - $0.visibleFrame.maxY)) } ?? 32 }
    /// The pointer, as the decorations count: from the upper left corner of the main display.
    var pointer: V2? { hand.x < -900 && hand.y < -900 ? nil : hand + origin }
    /// A wallpaper that is dark where things hang and stand asks for white paper.
    var dim: Bool { var s: Float = 0; for i in 0..<12 { for j in 0..<8 { s += light([W * (Float(i) + 0.5) / 12, H * 0.6 * (Float(j) + 0.5) / 8]) } }; return s > 0 && s / 96 < 0.36 }
    func overDock(_ p: CGPoint) -> Bool { (pretend.map { $0.dock } ?? Desk.dock(near: false))?.now.contains(p) == true }
}
