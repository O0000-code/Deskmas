// Is the little world alive, and does it hold together?   tests/run.sh
// A desk that is not there: three windows one above the other, a Dock below. No screen and no real window is touched.
// What is checked are laws, not looks: nothing gets lost, nothing runs away, nothing stands still, what is let go falls. A depth is measured against what its own ledge is meant to carry (`limit`),
// never against a number read off one version. A new look or a new rhythm must pass without touching this file; if it does not, first ask whether the law was one.
import CoreGraphics
import Foundation
import simd

@main enum World {
    static var bad = 0
    static func check(_ t: String, _ ok: Bool, _ d: String = "") { print(ok ? "ok  " : "FAIL", t, d); if !ok { bad += 1 } }
    static func f(_ s: String, _ a: CVarArg...) -> String { String(format: s, arguments: a) }

    static let list = CGRect(x: 238, y: 727, width: 804, height: 61), tiles = 14
    static func dock(_ x: Double, _ k: Double) -> DockShape {
        let w = (list.width - 16) / Double(tiles), slots = (0..<tiles).map { CGRect(x: list.minX + 8 + Double($0) * w, y: list.minY - 1, width: w, height: 57) }; if k < 0.004 { return DockShape(rest: list, now: list, slots: slots, items: slots) }
        let grown = slots.map { s -> Double in let d = abs(x - s.midX) / 190; return d < 1 ? 26 * k * (0.5 + 0.5 * cos(d * .pi)) : 0 }, all = grown.reduce(0, +); var x = list.minX + 8 - all / 2, items: [CGRect] = []
        for (s, g) in zip(slots, grown) { items.append(CGRect(x: x, y: s.minY - g, width: w + g, height: s.height + g)); x += w + g }
        return DockShape(rest: list, now: list.insetBy(dx: -all / 2, dy: 0), slots: slots, items: items)
    }
    static let desk = [CGRect(x: 420, y: 120, width: 420, height: 150), CGRect(x: 330, y: 330, width: 600, height: 150), CGRect(x: 260, y: 540, width: 740, height: 110)]
    static func wins(_ r: [CGRect]) -> [Win] { r.enumerated().map { Win(id: 100 + $0, rect: $1, layer: 0) } }

    final class Run {
        let p = Pretend(), s: Scene; var t = 1000.0
        init(_ sky: Climate? = Climate(T: -4, R: 2, clear: 0)) { p.sky = sky; p.dock = World.dock(0, 0); p.windows = World.wins(World.desk); s = Scene(p, width: 1280, height: 800, scale: 2) }
        func go(_ seconds: Double, hurry: Float = 1, _ each: ((Double) -> Void)? = nil) {
            for k in 0..<max(1, Int((seconds * 60).rounded())) { each?(Double(k) / 60); s.hurry = hurry; if p.sky == nil { Scene.shift += Double(hurry) / 60 } else { p.ahead += Double(hurry) / 60 }; s.step(1 / 60, t); t += 1 / 60 }; s.hurry = 1 }
        func fill() { Scene.piling = true; go(9, hurry: 220); Scene.piling = false }
        func snow(_ id: Int) -> Float { s.banks[id]?.area ?? 0 }
        var deepest: Float { s.banks.values.map { $0.h.max() ?? 0 }.max() ?? 0 }
        var sound: Bool { s.banks.values.allSatisfy { b in b.h.allSatisfy { $0.isFinite && $0 >= 0 } && b.den.allSatisfy { $0.isFinite && $0 > 20 } } && s.flakes.allSatisfy { $0.p.x.isFinite && $0.p.y.isFinite } && s.lumps.allSatisfy { $0.p.x.isFinite } && s.dust.allSatisfy { $0.p.x.isFinite } }
        /// What the desk looks like, coarsely: depths, water, ice, frost.
        var look: [Float] { [100, 101, 102, Bank.dock].flatMap { id -> [Float] in guard let b = s.banks[id] else { return [] }; return stride(from: 4, to: b.h.count, by: 12).map { b.h[$0] } + [s.eaves[id]?.reduce(0) { $0 + $1.ice } ?? 0, (s.frost[id]?.reduce(0) { $0 + $1.len } ?? 0) * 0.3] } }
    }

    /// A window is dragged: its snow is drawn where the window will be when the frame is seen, and nowhere else once it stands still.
    static func dragged() {
        let r = Run(); r.fill(); r.go(1); r.p.late = 0.033; let from = desk[0], v = 400.0; var off: [Double] = [], after: [Double] = []
        func drawn() -> Double { r.s.pictures(r.s.banks.values.map(r.s.shelf)).front.banks.first { $0.origin.y == Float(from.minY) }.map { Double($0.origin.x) } ?? .nan }
        for k in 0..<60 { let x = from.minX + v * Double(k + 1) / 60; r.p.windows[0] = Win(id: 100, rect: from.offsetBy(dx: x - from.minX, dy: 0), layer: 0); r.go(1 / 60); if k > 12 { off.append(drawn() - (x + v * 0.033)) } }
        let end = r.p.windows[0].rect.minX; for _ in 0..<12 { r.go(1 / 60); after.append(drawn() - end) }
        check("dragged: the snow is drawn where the window will be", off.allSatisfy { abs($0) < 1.5 }, f("at most %.1f points off", off.map(abs).max()!)); check("dragged: it stops with the window", after.dropFirst(2).allSatisfy { abs($0) < 0.01 }, after.map { f("%.1f", $0) }.joined(separator: " "))
        // The system may report every place twice: that is half the speed, not double. And a window that stops and is made wider stands still.
        func lead(_ each: Int) -> Double { let q = Run(); q.p.late = 0.033; q.go(0.5); var far = 0.0; for k in 0..<120 { q.p.windows[0] = Win(id: 100, rect: from.offsetBy(dx: 5 * Double(k / each), dy: 0), layer: 0); q.go(1 / 60); if k > 60 { far = max(far, Double(q.s.ahead(q.s.banks[100]!).x)) } }; return far }
        let one = lead(1), two = lead(2); check("dragged: a place that is reported twice does not double the speed", abs(two - one / 2) < one * 0.1, f("%.1f points ahead, %.1f when each is new", two, one))
        do { let q = Run(); q.p.late = 0.033; q.go(0.5); for k in 1...60 { q.p.windows[0] = Win(id: 100, rect: from.offsetBy(dx: 5 * Double(k), dy: 0), layer: 0); q.go(1 / 60) }; let at = q.p.windows[0].rect; for k in 1...30 { q.p.windows[0] = Win(id: 100, rect: CGRect(x: at.minX, y: at.minY, width: at.width + 2 * Double(k), height: at.height), layer: 0); q.go(1 / 60) }; let b = q.s.banks[100]!
            check("made wider after a drag: it stands still", q.s.ahead(b) == .zero && b.vel == .zero, f("%.1f points ahead, %.0f a second", q.s.ahead(b).x, b.vel.x)) }
        // What sticks to the snow goes along with it: flakes that have just landed, an icicle that stands in it. A narrower window loses what stood beyond its edge.
        do { let q = Run(); q.fill(); q.p.sky?.R = 0; q.s.falling = false; q.go(2); q.p.late = 0.033; let b = q.s.banks[100]!; for k in 1...40 { q.p.windows[0] = Win(id: 100, rect: from.offsetBy(dx: 5 * Double(k), dy: 0), layer: 0); q.go(1 / 60) }; b.seen = b.seen.map { _ in 1 }
            q.s.rests = [Rest(bank: 100, x: 100, spot: Spot(p: .zero, half: [77, 77]))]; q.s.icicles = [Icicle(p: q.s.place(b) + [100, 0], v: .zero, a: 0, w: 0, len: 9.5, bank: 100, x: 100)]; let p = q.s.pictures(q.s.banks.values.map(q.s.shelf)).front, want = Float(q.p.windows[0].rect.minX) + 100 + q.s.ahead(b).x
            let flake = p.flakes.first { $0.half.x == 77 }?.p.x ?? -99, cone = p.cones.first { $0.seed == 9.5 }?.p.x ?? -99; check("dragged: what sticks to the snow goes along", q.s.ahead(b).x > 5 && abs(flake - want) < 0.1 && abs(cone - want) < 0.1, f("flake %.1f, icicle %.1f, should be at %.1f", flake, cone, want))
            q.s.rests = [Rest(bank: 100, x: 390, spot: Spot(p: .zero, half: [77, 77]))]; q.s.icicles[0].x = 390; let r = q.p.windows[0].rect; q.p.windows[0] = Win(id: 100, rect: CGRect(x: r.minX, y: r.minY, width: 260, height: r.height), layer: 0); q.go(1 / 60); check("made narrower: nothing sticks to the air", !q.s.rests.contains { $0.bank == 100 && $0.x > 260 } && q.s.icicles.allSatisfy { $0.bank == nil }) }
        // Dragged through still air, loose snow blows off behind the window; for people who want less motion it does not. It starts gently: a jerk would shake powder off, and that is something else.
        for quiet in [false, true] { let q = Run(); Settings.shared.breeze = .calm; q.p.calm = quiet; q.p.windows = [Win(id: 9, rect: CGRect(x: 60, y: 300, width: 600, height: 120), layer: 0)]; q.go(0.5); let b = q.s.banks[9]!; for i in b.h.indices { b.h[i] = 9; b.den[i] = 130; b.bond[i] = 0.1 }; q.p.sky?.R = 0; q.s.falling = false
            func middle() -> Float { zip(b.h.indices, b.h).reduce(0) { $0 + Float($1.0) * $1.1 } / b.h.reduce(0, +) * 2 }
            var most = 0; let was = middle(); q.go(3) { t in q.p.windows[0] = Win(id: 9, rect: CGRect(x: 60 + (t < 1 ? 250 * t * t : 500 * t - 250), y: 300, width: 600, height: 120), layer: 0); most = max(most, q.s.dust.count { $0.fall < 41 }) }; let gone = middle() - was
            check(quiet ? "less motion: hardly any powder flies off a dragged window" : "dragged through still air: powder flies off, and the snow drifts to the end behind", quiet ? most < 40 && abs(gone) < 1 : most > 40 && gone < -2, f("%.0f grains at once, its middle moved by %.1f points", Float(most), gone)); Settings.shared.breeze = .light }
        // Six seconds of slow dragging: the snow lies still, and what blows off trails behind the window.
        do { let q = Run(); q.fill(); q.p.sky?.R = 0; q.go(1); let b = q.s.banks[100]!, h0 = b.h, x0 = q.p.windows[0].rect
            for k in 0..<360 { q.p.windows[0] = Win(id: 100, rect: x0.offsetBy(dx: 250 * Double(min(k, 180) - max(0, k - 180)) / 60, dy: 0), layer: 0); q.go(1 / 60) }
            func waves(_ h: [Float]) -> Float { let r = 24, c = r..<(h.count - r); return (c.map { i in let d = h[i] - h[(i - r)...(i + r)].reduce(0, +) / Float(2 * r + 1); return d * d }.reduce(0, +) / Float(c.count)).squareRoot() }
            check("dragged slowly for six seconds: the snow stays as it lay", waves(b.h) < waves(h0) + 0.7, f("waves of %.1f points, before %.1f", waves(b.h), waves(h0))) }
        r.p.windows[0] = Win(id: 100, rect: from, layer: 0); r.go(1 / 60); let jumped = r.s.ahead(r.s.banks[100]!); check("dragged: a jump is not taken for speed", jumped == .zero, f("%.0f points", jumped.x)); check("dragged: put somewhere else at one stroke, it does not fly past", drawn().isNaN && r.snow(100) < 40 || abs(drawn() - from.minX) < 0.01, f("%.0f of its snow is still there", r.snow(100)))
    }

    static func main() {
        Settings.shared.snowing = true; Settings.shared.onDock = true; Settings.shared.onWindows = true; Settings.shared.pointer = true; Settings.shared.breeze = .light; Settings.shared.amount = .natural; Settings.shared.depth = .middle
        let part = opt("part") ?? "all"; func want(_ s: String) -> Bool { part == "all" || part == s }
        if want("dock") { dockContact() }
        if want("edges") { edgeSpills() }
        if want("closing") { closing() }
        if want("shore") { shore() }; if want("sky") { sky() }; if want("life") { life() }; if want("snowfall") { snowfall() }; if want("depths") { depths() }; if want("hurried") { hurried() }; if want("things") { things() }; if want("dragged") { dragged() }; if want("wild") { wild() }; if want("displays") { displays() }; if want("seams") { seams() }; if want("returns") { returns() }
        exit(bad == 0 ? 0 : 1)
    }

    /// A closing window is still in the on-screen list while it fades. The last one used to be
    /// mistaken for a change of Space, and the first one waited for the window number to go away.
    static func closing() {
        let pref = Settings.shared, previous = (pref.look, pref.breeze)
        defer { (pref.look, pref.breeze) = previous; Scene.forget() }
        pref.breeze = .calm
        func deskWithSnow(_ count: Int, overlapping: Bool = false) -> Run {
            let r = Run(Climate(T: -5, R: 0, clear: 0))
            r.p.windows = Array(wins(desk).prefix(count))
            if overlapping { r.p.windows[1] = Win(id: 101, rect: desk[1].offsetBy(dx: 0, dy: -105), layer: 0) }
            r.s.falling = false; r.go(1.2)
            for w in r.p.windows {
                let d = r.s.banks[w.id]!
                for i in d.h.indices { d.h[i] = 8 + sin(Float(i) / 17); d.bond[i] = 0.4 }
                d.mark()
            }
            return r
        }
        func inFlight(_ s: Scene) -> Float {
            s.lumps.reduce(0) { $0 + $1.load * $1.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 } } + s.dust.reduce(0) { $0 + $1.area }
        }
        let r = deskWithSnow(2)
        for id in [100, 101] {
            r.p.windows[0].alpha = 0.42; r.go(1 / 60)
            let had = r.snow(id), before = inFlight(r.s)
            r.p.windows[0].alpha = 0.25; r.go(1 / 60)
            let bits = r.s.lumps.filter { $0.skip == id }
            check("closing \(id): moves on the first dim frame", r.s.banks[id] == nil && had > 1000 &&
                  !bits.isEmpty && bits.allSatisfy { $0.wait == 0 && $0.v.y > 0 }, "\(bits.count) pieces")
            check("closing \(id): all its snow in flight once", abs(inFlight(r.s) - before - had) < 0.01 * had)
            r.go(0.2); r.p.windows.removeFirst(); r.go(1.2)
            let next = id == 100 ? 101 : Bank.dock
            check("closing \(id): snow reaches the next ledge", (r.s.banks[next]?.got ?? 0) > 0.25 * had)
        }
        // Remove the last source of fresh windblown powder before checking for stranded pieces.
        r.p.dock = nil; r.go(8)
        check("closing: no suspended snow", r.s.lumps.isEmpty && r.s.dust.isEmpty && r.s.pictures([]).front.banks.isEmpty)
        Scene.forget()

        let q = deskWithSnow(1), window = q.p.windows, bank = q.s.banks[100]!
        q.p.offscreen = [100]; q.p.windows = []; q.go(0.3)
        q.p.offscreen = []; q.p.windows = window; q.go(1 / 60)
        check("another Space: the last window brings its bank back", q.s.banks[100] === bank && inFlight(q.s) == 0)
        q.p.windows = []; q.go(1 / 60)
        check("closing without a fade: no wait either", q.s.banks[100] == nil && !q.s.lumps.isEmpty &&
              q.s.lumps.allSatisfy { $0.wait == 0 && $0.v.y > 0 })

        let both = deskWithSnow(2)
        for i in both.p.windows.indices { both.p.windows[i].alpha = 0.18 }
        both.go(1 / 60)
        let pair = both.s.pictures([]).front
        check("closing together: two distinct falling surfaces", Set(pair.banks.map(\.first)).count == 2 &&
              Set(both.s.lumps.map(\.skip)) == [100, 101] && both.s.banks.count == 1)

        let hidden = deskWithSnow(2, overlapping: true)
        let rear = hidden.s.banks[101]!
        for i in rear.h.indices { rear.h[i] = 0.5 }
        hidden.p.windows[1].alpha = 0.2; hidden.go(1 / 60)
        let exposed = hidden.s.pictures([]).front.banks
        check("closing behind a window: only the exposed thin ends fall", !exposed.isEmpty &&
              exposed.allSatisfy { $0.span.y <= 90 || $0.span.x >= 510 })

        // One snapshot per window, with original grain, lighting, cutouts and strata. Switch
        // looks in flight too: the lines buffer must match the columns even on the last window.
        for fps in [30, 60] {
            let a = deskWithSnow(1), s = a.s, d = s.banks[100]!, step = 1 / Float(fps)
            d.wet = 0.3; d.slip = 7; d.lip[8] = 1; d.crust[22] = 0.7; d.sink[30] = 1
            var source = Drawing(); s.shelf(d).draw(into: &source, strata: true)
            a.p.windows[0].alpha = 0.2
            func advance() { s.step(step, a.t); a.t += Double(step) }
            advance()
            for look in Look.allCases {
                pref.look = look
                let p = s.pictures(s.banks.values.map(s.shelf)).front
                let same = p.columns.elementsEqual(source.columns) { $0.a == $1.a && $0.b == $1.b }
                check("closing at \(fps) fps, \(look): original material at lift-off", same &&
                      p.banks.count > 1 && p.banks.allSatisfy { $0.first == 0 && $0.seed == d.seed && $0.slip == 7 && $0.opacity == 1 } &&
                      p.steps.last?.banks == p.banks.count && p.flakes.isEmpty && p.lines == (look.layered ? source.lines : []))
            }
            for _ in 1..<(fps / 10) { advance() }
            let mid = s.pictures([]).front
            check("closing at \(fps) fps: grains emerge in motion", !mid.flakes.isEmpty && !mid.banks.isEmpty &&
                  mid.banks.allSatisfy { $0.opacity > 0 && $0.opacity < 1 })
            for _ in 0..<(fps / 6) { advance() }
            let after = s.pictures([]).front
            check("closing at \(fps) fps: no surface left behind", !after.flakes.isEmpty && after.banks.isEmpty && after.columns.isEmpty)
        }
    }

    /// The forecast is right, and a round goes through all the weather there is.
    static func sky() {
        do { var both = 0, snow = 0, thaw = 0; let was = Climate.origin; for day in 0..<6 { Climate.origin = 1_798_000_000 + Double(day) * 86_400 / 6 * 5; for m in 0..<600 { let c = Climate.at(Date(timeIntervalSince1970: Climate.origin + Double(m) * 60), .natural); if c.R > 0.02 && c.T > 0 { both += 1 }; if m < 45, c.R > 0.12 { snow += 1 }; if c.T > 0.3 { thaw += 1 } } }; Climate.origin = was
            check("changing weather: it never snows and thaws at once", both == 0 && thaw > 60, "\(both) minutes of both, \(thaw) of thaw in 60 hours"); check("changing weather: it begins with three quarters of an hour of snow", snow > 260, "\(snow) of 270 minutes") }
        do { let r = Run(); Settings.shared.village = false; r.go(4, hurry: 60); let none = r.s.banks.values.allSatisfy { $0.stands == nil }; Settings.shared.village = true; r.s.falling = false; r.p.sky = Climate(T: 4, R: 0, clear: 1); r.go(12, hurry: 60); let there = r.s.banks.values.filter { !($0.stands ?? []).isEmpty }.map(\.id).sorted()
            let kinds = Dictionary(uniqueKeysWithValues: r.s.banks.map { ($0.key, Set(($0.value.stands ?? []).map(\.kind))) }), dock = kinds[Bank.dock] ?? []
            check("village: there without any snow, on every window and on the Dock", none && there == [Bank.dock, 100, 101, 102].sorted(), "\(there)"); check("village: the Dock has a place of its own", dock.count > 3 && !dock.subtracting(kinds.filter { $0.key != Bank.dock }.values.reduce(into: Set()) { $0.formUnion($1) }).isEmpty, "\(dock.count) kinds of things"); Settings.shared.village = false; r.go(6); check("village: switched off, it is gone", r.s.banks.values.allSatisfy { $0.stands == nil }) }
        do {
            let r = Run(), pref = Settings.shared
            pref.village = true
            pref.onDock = false
            r.p.calm = true
            r.go(1)
            check("town: Dock off leaves the window village alone", r.s.banks[Bank.dock] == nil && r.s.banks[100]?.stands?.isEmpty == false)
            pref.onDock = true
            func buildings(_ width: CGFloat) -> [Home] {
                let rect = CGRect(x: (1280 - width) / 2, y: 727, width: width, height: 61)
                r.p.dock = DockShape(rest: rect, now: rect)
                r.go(1)
                return r.s.pictures(r.s.banks.values.map(r.s.shelf)).under.homes.filter {
                    $0.up > 0.95 && [Stand.Kind.cottage, .town, .hall].contains(Stand.Kind(rawValue: $0.kind)!)
                }
            }
            check("town: enabling a compact Dock draws a house", buildings(180).count == 1)
            let wide = buildings(1040)
            check("town: expanding the Dock restores both streets and a central house", wide.contains { $0.p.x < 400 } && wide.contains { abs($0.p.x - 640) < 45 } && wide.contains { $0.p.x > 880 })
            check("town: a smaller Dock keeps a house after resizing", buildings(140).count == 1)
            pref.village = false
        }
        for a in Amount.allCases {
            var wrong = 0, told = 0; let start = Date(timeIntervalSince1970: 1_798_000_000)
            for k in 0..<600 { let d = start.addingTimeInterval(Double(k) * 433), w = Climate.words(d, a); guard let n = w.next, let m = n.split(separator: " ").compactMap({ Int($0) }).first else { continue }; told += 1
                let name = n.split(separator: " ").last.map(String.init)?.drop { !$0.isLetter || $0.isASCII }.dropFirst(3).description ?? ""       // "大约 12 分钟后回暖化雪"
                if !(-4...4).contains(where: { Climate.words(d.addingTimeInterval(Double(m + $0) * 60), a).now.hasPrefix(name) }) { wrong += 1 } }
            let ever = a == .natural || a == .frost; check("forecast, \(a.rawValue): " + (ever ? "comes true" : "none, for it never changes"), wrong == 0 && (told > 0) == ever, "\(told) forecasts, \(wrong) wrong") }
        var all: [Bool] = []; for r in 0..<14 { var s: Set<String> = []; for m in 0..<125 { s.insert("\(Climate.at(Date(timeIntervalSince1970: 1_798_000_000 + Double(r * 6100 + m * 60)), .natural).spell)") }; all.append(s.isSuperset(of: ["snow", "thaw", "freeze", "frost"])) }
        check("changing weather: snow, thaw, ice and frost in every two hours", all.allSatisfy { $0 }, "\(all.filter { $0 }.count) of \(all.count)")
    }

    /// Three rounds of changing weather: snow comes, goes and comes back; there are icicles and frost; the picture never stands still for long.
    static func life() {
        while !(Climate.at(Date(timeIntervalSinceNow: Scene.shift), .natural).R < 0.02 && Climate.at(Date(timeIntervalSinceNow: Scene.shift + 60), .natural).R >= 0.02) { Scene.shift += 60 }
        let r = Run(nil); var depth: [Float] = [], ice: Float = 0, frost: Float = 0, last = r.look, still = 0, longest = 0, drops = 0, lumps = 0
        for _ in 0..<300 { r.go(0.6, hurry: 100) { _ in drops = max(drops, r.s.drops.count); lumps = max(lumps, r.s.lumps.count) }                       // one minute of weather
            let l = r.look; var d: Float = 99; if l.count == last.count { d = zip(l, last).reduce(0) { $0 + abs($1.0 - $1.1) } / Float(l.count) }
            still = d < 0.03 ? still + 1 : 0; longest = max(longest, still); last = l
            depth.append((r.s.banks[101]?.h.reduce(0, +) ?? 0) / Float(r.s.banks[101]?.h.count ?? 1)); ice = max(ice, r.s.eaves.values.flatMap { $0 }.map(\.ice).max() ?? 0); frost = max(frost, r.s.frost.values.flatMap { $0 }.map(\.len).max() ?? 0) }
        var ups = 0, high = false; let top = depth.max()!; for d in depth { if !high, d > top * 0.6 { high = true; ups += 1 } else if high, d < top * 0.4 { high = false } }
        check("three rounds: snow comes, goes and comes back", ups >= 2, "\(ups) times deep, deepest mean \(f("%.1f", top)), least after that \(f("%.1f", depth[depth.firstIndex(of: top)!...].min()!))")
        check("three rounds: melt water drips and freezes", ice > 6 && drops > 0, f("icicles up to %.1f points, %d drops at once", ice, drops)); check("three rounds: frost grows", frost > 5, f("%.1f points", frost))
        check("three rounds: never the same picture for long", longest <= 8, "at most \(longest) minutes without a visible change"); check("three rounds: all numbers are sound", r.sound)
    }

    /// How far one or two columns stand above what is beside them.
    static func spike(_ r: Run) -> Float { r.s.banks.values.map { b in let n = b.h.count; return b.h.indices.map { i in min(b.h[i] - (i < 2 ? 0 : b.h[i - 2]), b.h[i] - (i > n - 3 ? 0 : b.h[i + 2])) }.max() ?? 0 }.max() ?? 0 }

    /// Six hours of the same heavy snow: it must not fill up and stop.
    static func snowfall() {
        let r = Run(Climate(T: -4, R: 4, clear: 0)), L = Settings.shared.depth.limit; var falls = 0, before = r.deepest, most: Float = 0, peak: Float = 0, peaks = [Float](repeating: 0, count: 6), needle: Float = 0, sharp: Float = 0, total: [Float] = [], quiet = 0, longest = 0, was = 0
        for m in 0..<360 { r.go(1.5, hurry: 40); peaks[m / 60] = max(peaks[m / 60], r.deepest); most = max(most, min(before, r.deepest)); peak = max(peak, r.deepest); let now = spike(r); needle = max(needle, min(now, sharp)); sharp = now; total.append(r.snow(100) + r.snow(101) + r.snow(102)); if r.s.lumps.count > was { falls += 1; quiet = 0 } else { quiet += 1; longest = max(longest, quiet) }; was = r.s.lumps.count; before = r.deepest }
        let late = total.suffix(240), mean = late.reduce(0, +) / Float(late.count), swing = (late.max()! - late.min()!) / mean; _ = before
        check("six hours of heavy snow: it keeps letting go", falls > 12 && longest < 45, "\(falls) falls, at most \(longest) minutes between two"); check("six hours of heavy snow: it never runs away", peaks[5] < peaks[1...3].max()! * 1.4 && peak < L * 3.5, "deepest place in each hour: " + peaks.map { f("%.0f", $0) }.joined(separator: " ")); check("six hours of heavy snow: no needles that stay", needle < L * 0.45, f("sharpest %.0f points", needle)); check("six hours of heavy snow: it never settles at one height", swing > 0.12, f("swings by %.0f %%", swing * 100))
    }

    /// The snow gives way at its own pace, one place every half minute or so. Hurried forty times, falls come rarer than in life; hurried eight times, as often as in life. So this is where depths are measured.
    static func depths() {
        let r = Run(Climate(T: -4, R: 4, clear: 0)), L = Settings.shared.depth.limit; var before: [Int: Float] = [:], most: Float = 0, peak: Float = 0
        for _ in 0..<60 { r.go(7.5, hurry: 8); for (id, b) in r.s.banks { let d = b.h.max() ?? 0; most = max(most, min(d, before[id] ?? d)); peak = max(peak, d); before[id] = d } }
        check("an hour of heavy snow: it stays in bounds", most > L * 0.7 && most < L * 1.6 && peak < L * 2.4, f("deepest %.0f points for two minutes, %.0f for a moment, where %.0f is meant", most, peak, L))
    }

    /// The weather runs a hundred times faster (that is a button in the app), but a slide takes as long as ever. Snow must not pile up in the meantime, at any depth one can choose, and the pointer pushing it about must not build a tower.
    static func hurried() {
        for depth in Depth.allCases { Settings.shared.depth = depth; let r = Run(Climate(T: -1, R: 6, clear: 0)); var sum: Float = 0, n: Float = 0
            r.go(60, hurry: 100) { t in r.p.hand = V2(300 + 660 * Float(abs((t * 0.4).truncatingRemainder(dividingBy: 2) - 1)), t < 30 ? 536 : 722); if t > 15 { sum += r.deepest; n += 1 } }                 // the mean of the deepest place: one heap for a moment is life
            check("a hundred times faster, \(depth): nothing piles up", sum / n < depth.limit * 1.3 + 10 && r.sound, f("%.1f points at the deepest place on the average, where %.0f is meant", sum / n, depth.limit)) }
        Settings.shared.depth = .middle
    }

    /// The Dock is part of the world: snow reaches it past the windows above, grows back where it was wiped away, and what is shaken off a window arrives.
    static func shore() {
        let cover = [CGRect(x: 420, y: 300, width: 440, height: 260)]                                                          // over the middle of the Dock, which goes from 238 to 1042
        func mean(_ b: Bank, _ x: ClosedRange<Double>) -> Float { let i = Int((x.lowerBound - list.minX) / 2)...Int((x.upperBound - list.minX) / 2); return b.h[i].reduce(0, +) / Float(i.count) }
        var r = Run(Climate(T: -4, R: 4, clear: 0)); r.p.windows = wins(cover); r.s.falling = true; r.go(360, hurry: 1); var d = r.s.banks[Bank.dock]!
        let middle = mean(d, 480...800), open = (mean(d, 262...400) + mean(d, 880...1018)) / 2
        check("Dock: six minutes of snow reach its middle, under a window", middle > open * 0.55 && middle > 2, f("%.1f points in the middle, %.1f beside the window", middle, open))
        // Wiped clean, it comes back.
        r.p.sky?.R = 0; r.go(3) { t in r.p.hand = V2(230 + 820 * Float(abs((t * 0.8).truncatingRemainder(dividingBy: 2) - 1)), 722) }; r.p.hand = [-99, -99]; r.go(4); let wiped = d.area; r.p.sky?.R = 4; r.go(300); check("Dock: wiped clean, the snow grows back", d.area > wiped + 500 && mean(d, 480...800) > 1.6, f("%.0f after wiping, %.0f five minutes later", wiped, d.area))
        // Shaken off a window high above: a good part of it arrives.
        r = Run(); r.p.windows = wins(cover); r.fill(); r.go(1); Settings.shared.breeze = .calm; r.p.sky?.R = 0; r.s.falling = false; r.go(3); d = r.s.banks[Bank.dock]!; let had = r.snow(100), g0 = d.got; r.go(9) { t in var w = cover; w[0].origin.x += 46 * sin(t * 22) * Double(smooth(0, 0.15, Float(t)) * smooth(1.6, 1.35, Float(t))); r.p.windows = wins(w) }
        let went = had - r.snow(100), came = d.got - g0; check("Dock: snow shaken off a window high above arrives", went > had * 0.12 && came > went * 0.6, f("%.0f of %.0f went, %.0f came down on the Dock", went, had, came)); Settings.shared.breeze = .light
    }

    static func things() {
        // From the upper window to the next, and on to the Dock.
        var r = Run(); r.fill(); r.go(1); Settings.shared.breeze = .calm
        r.p.sky?.R = 0; r.s.falling = false; r.s.flakes = []; var fly: Float { r.s.lumps.reduce(0) { $0 + $1.load * $1.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 } } + r.s.dust.reduce(0) { $0 + $1.area } }
        for (k, name) in ["first window: its snow comes down on the second", "second: it goes on to the third", "third: the Dock has it"].enumerated() { let to = k < 2 ? 101 + k : Bank.dock
            let a = r.snow(100 + k), b = r.s.banks[to]!.got, all = [100, 101, 102, Bank.dock].reduce(Float(0)) { $0 + r.snow($1) } + fly, gone = r.s.faded + r.s.below, f0 = r.s.faded; var most: Float = 0
            r.go(4) { t in var w = desk; w[k].origin.x += 46 * sin(t * 22) * Double(smooth(0, 0.15, Float(t)) * smooth(1.6, 1.35, Float(t))); r.p.windows = wins(w); most = r.s.banks[to]!.got }
            let now = [100, 101, 102, Bank.dock].reduce(Float(0)) { $0 + r.snow($1) } + fly, out = r.s.faded + r.s.below - gone, went = a - r.snow(100 + k)
            check("shake the \(name)", went > a * 0.12 && most - b > went * 0.25, f("%.0f of %.0f went, %.0f came down on the next", went, a, most - b)); check("  and every bit of it is accounted for", abs(all - now - out) < all * 0.02 && r.s.faded - f0 < went * 0.6, f("%.0f before, %.0f after, %.0f left the desk, %.0f of it as powder", all, now, out, r.s.faded - f0)) }

        // The Dock grows under the pointer. No windows here: their snow would come down on it in the middle of the measurement.
        r = Run(); r.p.windows = []; r.fill(); r.p.sky?.R = 0; r.s.falling = false; r.go(60); let q = r.snow(Bank.dock), g0 = r.s.banks[Bank.dock]!.got, h0 = r.s.banks[Bank.dock]!.h
        func point(_ x: Double, _ k: Double) { r.p.dock = dock(x, k); r.p.hand = [Float(x), 770] }
        r.go(0.3) { point(500, min(1, $0 * 4)) }; r.go(0.5); let up = r.s.banks[Bank.dock]!.base.max()!; r.go(3) { point(500 + 70 * $0, 1) }; r.go(0.6); let held = r.s.banks[Bank.dock]!.h; r.go(8); let after = r.s.banks[Bank.dock]!.h
        check("Dock: the snow rides up on the icon", up > 12, f("%.0f points", up)); check("Dock: while the pointer rests, the snow rests", zip(held, after).map { abs($0 - $1) }.max()! < 1.6, f("%.2f points at most", zip(held, after).map { abs($0 - $1) }.max()!))
        // One support and one set of columns. A clean slot may stay clean.
        var mismatch: Float = 0, seen = 0, one = true, riding = false
        for k in 0..<12 {
            r.go(0.1) { _ in point(500 + 19 * Double(k), 1) }
            let d = r.s.banks[Bank.dock]!, l = r.s.shelf(d)
            let p = r.s.pictures([l]).under
            one = one && p.banks.count == 1 && p.columns.count == Int(l.w/2)+1
            for (j,c) in p.columns.enumerated() {
                let x = l.o.x + Float(j*2)
                guard let top = l.top(x) else { continue }
                let inset = min(x - l.o.x, l.o.x + l.w - x)
                let height = renderedDockHeight(c, inset: inset, radius: d.radius)
                mismatch = max(mismatch, abs(l.o.y - top.y - height))
                if c.a.x > 1 {
                    seen += 1
                    let support = l.contactAt(x).height
                    if support > 5 && c.a.w <= support+0.3 && c.a.w+c.a.x > support { riding = true }
                }
            }
        }
        check("Dock: one snow profile and one contact surface", one && seen>2000 && riding && mismatch<0.01, f("%.4f points", mismatch))
        r.go(0.3) { point(710, max(0, 1 - $0 * 4)) }; r.p.dock = dock(0, 0); r.p.hand = [-99, -99]; r.go(2); let b = r.s.banks[Bank.dock]!
        let teeth = (1..<(b.h.count - 1)).filter { max(min(b.h[$0] - b.h[$0 - 1], b.h[$0] - b.h[$0 + 1]), min(b.h[$0 - 1] - b.h[$0], b.h[$0 + 1] - b.h[$0])) > 0.45 }.count
        check("Dock: no saw teeth in the snow", teeth <= 2, "\(teeth) of \(b.h.count) columns stand or lie alone")
        check("Dock: flat again afterwards", b.base.allSatisfy { abs($0) < 0.01 }); check("Dock: the pointer has left its mark", zip(h0, b.h).map { abs($0 - $1) }.max()! > 1.2, f("%.1f points", zip(h0, b.h).map { abs($0 - $1) }.max()!)); check("Dock: most of the snow is still there", b.area - b.got + g0 > q * 0.6 && b.area - b.got + g0 < q * 1.06, f("%.0f -> %.0f, of it %.0f new", q, b.area, b.got - g0))

        // A quick swipe: every bit leaves at the angle at which it met the finger, so the snow fans out. It must not fly off as one bar.
        r = Run(); r.fill(); r.p.sky?.R = 0; r.s.falling = false; r.go(2); r.p.hand = [860, 321]; r.go(0.2); r.go(0.22) { r.p.hand = [860 - 420 * Float($0 / 0.22), 321] }; r.go(0.03)
        let bits = r.s.lumps.filter { $0.wait <= 0 && $0.p.y < 326 }.map { ($0.p, $0.v, $0.load * $0.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 }) } + r.s.dust.filter { $0.p.y < 326 }.map { ($0.p, $0.v, $0.area) }, sum = max(1, bits.reduce(0) { $0 + $1.2 })
        func spread(_ v: (V2, V2) -> Float) -> Float { let m = bits.reduce(0) { $0 + v($1.0, $1.1) * $1.2 } / sum; return (bits.reduce(0) { let d = v($1.0, $1.1) - m; return $0 + d * d * $1.2 } / sum).squareRoot() }
        let high = spread { p, _ in p.y }, quick = spread { _, v in length(v) } / max(1, bits.reduce(0) { $0 + length($1.1) * $1.2 } / sum)
        check("swipe: the snow fans out", sum > 200 && high > 9 && quick > 0.2, f("%.0f thrown, heights spread by %.1f points, speeds by %.0f %%", sum, high, quick * 100))

        // The air can only hold so much powder; what does not fit is carried off, and counted.
        r = Run(); r.fill(); r.p.sky?.R = 0; r.s.falling = false; r.go(1); r.s.flakes = []; r.s.dust = (0..<5000).map { _ in Dust(p: [640, 60], v: .zero, size: 0.5, fall: 0, tau: 1, life: 60) }; let lying = { [100, 101, 102, Bank.dock].reduce(Float(0)) { $0 + r.snow($1) } + fly + r.s.faded + r.s.below }, before = lying(); r.s.squall = 170; var crowd = 0; r.go(3) { _ in crowd = max(crowd, r.s.dust.count) }; r.s.squall = 0
        check("the air is full of powder: it takes no more, and nothing gets lost", crowd <= 5000 && abs(lying() - before) < before * 0.005, f("%d grains, off by %.1f of %.0f", crowd, lying() - before, before))
        // Nothing begins to slide on the window somebody is typing in, and the wait gives the screen no work. Afterwards it does.
        r = Run(Climate(T: -4, R: 0, clear: 0)); r.s.falling = false; r.p.typing = true; r.go(3); let heavy = r.s.banks[100]!; for i in heavy.h.indices { heavy.h[i] = 34; heavy.den[i] = 240; heavy.bond[i] = 1 }; var began = 0; r.go(12, hurry: 8) { _ in began = max(began, heavy.slides.count) }; r.go(2); r.s.dust = []; r.s.lumps = []; r.go(0.1)
        check("somebody is typing: what is too heavy waits, and there is nothing to draw", r.s.ahead == 100 && began == 0 && heavy.overload(-4) != nil && !r.s.stirs(r.s.banks.values.map(r.s.shelf))); r.p.typing = false; r.go(20, hurry: 8) { _ in began = max(began, heavy.slides.count) }; check("nobody is typing any more: it lets go", began > 0)
        r = Run(Climate(T: -4, R: 0, clear: 0)); r.p.typing = true; r.go(3); r.s.dust = [Dust(p: [-300, 100], life: 9)]; check("powder beyond the edge of the screen: nothing to draw", !r.s.stirs(r.s.banks.values.map(r.s.shelf))); r.s.dust = [Dust(p: [300, 100], life: 9)]; check("powder on the screen: it is drawn", r.s.stirs(r.s.banks.values.map(r.s.shelf)))

        // A window that is closed drops its snow, and leaves nothing behind.
        r = Run(); r.fill(); let n1 = r.s.banks[101]!.got, gone = r.snow(100); var got: Float = 0; r.p.windows = Array(wins(desk).dropFirst()); r.go(3) { _ in got = r.s.banks[101]!.got - n1 }; check("a closed window drops its snow on the next", r.s.banks[100] == nil && got > gone * 0.3, f("%.0f of %.0f", got, gone))
        // Asleep for a night: other snow, no avalanche on waking.
        r.t += 8 * 3600; r.go(0.1); check("after a night asleep: changed, in bounds, and quiet", r.sound && r.deepest < 24 && r.s.lumps.isEmpty, f("deepest %.0f", r.deepest))
        // Switched off, everything melts and nothing is left to compute: the icicles too, however long.
        r.s.eaves[102] = (1..<9).map { Drip(x: Float($0) * 44, size: 1, ice: 5 + Float($0)) }; r.s.tanks[102] = 400
        Settings.shared.snowing = false; r.s.falling = false; var s = 0; while !r.s.bare, s < 120 { r.go(1); s += 1 }; check("switched off: melted, dripped and gone", s < 75 && r.s.bare, "\(s) seconds"); Settings.shared.snowing = true; Settings.shared.breeze = .light
    }

    /// Windows appear, vanish, jump, shrink to nothing and stand far outside; the pointer runs wild; the Dock comes and goes; the look changes.
    /// Two displays side by side, one list of windows: a window and its snow go from one to the other.
    static func displays() {
        let sky = Climate(T: -4, R: 0, clear: 0), a = Pretend(), b = Pretend(); for (p, x) in [(a, 0.0), (b, 1280)] { p.sky = sky; p.left = x; p.linked = true; p.typing = true }        // typing: nothing falls by itself
        var win = CGRect(x: 700, y: 300, width: 420, height: 180), low: CGRect?, t = 5000.0, first = true
        let A = Scene(a, width: 1280, height: 800, scale: 2), B = Scene(b, width: 1280, height: 800, scale: 2)
        func go(_ n: Int, _ e: (Int) -> Void = { _ in }) { for i in 0..<n { e(i); a.windows = [Win(id: 7, rect: win, layer: 0)] + (low.map { [Win(id: 8, rect: $0, layer: 0)] } ?? []); b.windows = a.windows; for s in first ? [A, B] : [B, A] { s.step(1 / 60, t) }; t += 1 / 60 } }
        func drag(_ x: Double) { let from = win.minX, n = Int(abs(x - from) / 2); go(n) { i in win.origin.x = from + (x - from) * Double(smooth(0, Float(n - 1), Float(i))) } }
        func lay(_ d: Bank) { for i in d.h.indices { d.h[i] = 5; d.den[i] = 200; d.bond[i] = 0.9; d.sink[i] = 0 }; for i in 60..<100 { d.h[i] = 1 }; d.awake = 1 }
        for order in [true, false] { first = order; let name = order ? "" : ", asked the other way round"
            drag(700); go(60); lay(A.banks[7]!); go(30); let was = A.banks[7]!.area; drag(1500); go(30)
            let e = B.banks[7]; check("dragged to the other display: its snow goes along" + name, e != nil && abs(e!.area - was) < was * 0.05 && A.banks[7] == nil, f("%.0f before, %.0f after", was, e?.area ?? -1))
            check("  and so does the groove in it" + name, e != nil && e!.h[72..<88].reduce(0, +) / 16 < 2.5 && e!.h[110..<150].reduce(0, +) / 40 > 4, f("%.1f points deep there, %.1f beside it", (e?.h[72..<88].reduce(0, +) ?? -16) / 16, (e?.h[110..<150].reduce(0, +) ?? -40) / 40))
            // Half on one, half on the other: one bank, which both show, and which grows older once and not twice.
            drag(1070); go(60); let one = A.banks[7] != nil && A.banks[7] === B.banks[7]; func age() -> Float { for s in [A, B] { s.hurry = 60 }; let d = A.banks[7]!; d.den = d.den.map { _ in 150 }; go(120); for s in [A, B] { s.hurry = 1 }; return d.den[130] - 150 }; let shared = age()
            drag(700); go(60); let alone = age(); check("across both displays: one snow, not two" + name, one && shared > 0.5 && abs(shared - alone) < alone * 0.2, f("packs by %.2f there, by %.2f on one display", shared, alone))
            // Put on the other display by a key: too sudden, the snow stays behind and falls.
            let full = A.banks[7]!.area; go(2) { _ in win.origin.x = 1700 }; let air = A.lumps.reduce(0) { $0 + $1.load * $1.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 } } + A.dust.reduce(0) { $0 + $1.area }
            check("put on the other display at once: the snow stays behind" + name, full > 500 && B.banks[7] != nil && B.banks[7]!.area < 5 && A.banks[7] == nil && air > full * 0.5, f("%.0f lay there, %.0f is in the air", full, air)); go(200) }
        // It snows as much on a window that lies across both as on any other; also when the display with more of it is out of sight.
        func gain(_ x: Double) -> Float { drag(x); go(60); for d in [A.banks[7] ?? B.banks[7]!] { for i in d.h.indices { d.h[i] = 1 } }; for p in [a, b] { p.sky!.R = 2 }; for s in [A, B] { s.hurry = 60 }; let d = A.banks[7] ?? B.banks[7]!, was = d.area; go(150); for p in [a, b] { p.sky!.R = 0 }; for s in [A, B] { s.hurry = 1 }; return d.area - was }
        let whole = gain(700), half = gain(1070); check("across both displays: no more snow than elsewhere", whole > 500 && half > whole * 0.75 && half < whole * 1.25, f("%.0f there, %.0f on one display", half, whole))
        b.hidden = true; let dark = gain(1120); b.hidden = false; check("the display with more of it is out of sight: the other one looks after it", dark > whole * 0.75 && dark < whole * 1.25, f("%.0f, otherwise %.0f", dark, whole))
        // Shaken across the edge, its snow comes down on a window that only the other display has.
        drag(1070); lay(A.banks[7]!); low = CGRect(x: 1300, y: 560, width: 260, height: 100); go(30); let full = A.banks[7]!.area, at0 = B.banks[8]!.got; go(390); let got = B.banks[8]!.got, still = got - at0; go(150) { i in win.origin.x = 1070 + (i < 90 ? 46 * sin(Double(i) / 90 * 10 * .pi) : 0) }; go(240)
        check("shaken across the edge: it comes down on the other display too", B.banks[8]!.got - got > still * 4 + 10 && A.lumps.allSatisfy { $0.p.x <= 1281 }, f("%.0f of %.0f, unshaken %.0f", B.banks[8]!.got - got, full, still)); low = nil; go(200)
        // A piece that has begun to come loose while the window goes over: it falls there, or is whole again.
        drag(1070); lay(A.banks[7]!); for (p, s) in [(a, A), (b, B)] { p.typing = false; s.banks[7]?.level() }; A.banks[7]!.slides = [Slide(at: 50, left: 12, right: 12, deep: 5, time: 2)]; A.eaves[7] = [Drip(x: 60, size: 1, ice: 8)]; B.eaves[7] = nil; go(30); drag(1400); let ice = B.eaves[7]?.first?.ice ?? 0; go(120); for p in [a, b] { p.typing = true }
        check("a piece coming loose, an icicle: they go along", ice > 7 && A.banks[7] == nil && (B.banks[7]!.sink.max()! == 0 || !B.banks[7]!.slides.isEmpty), f("icicle %.1f, sunk %.1f", ice, B.banks[7]!.sink.max()!))
        // Displays with separate Spaces show a window on one of them only: no snow in the air on the other, and none lost on the way.
        drag(700); go(200); for p in [a, b] { p.apart = true }; lay(A.banks[7]!); go(10); let had = A.banks[7]!.area; var both = 0; for x in stride(from: 700.0, through: 1500, by: 50) { drag(x); if A.banks[7] != nil && B.banks[7] != nil || A.banks[7] == nil && B.banks[7] == nil { both += 1 } }
        check("separate Spaces: the snow is where the window is shown", both == 0 && A.banks[7] == nil && abs((B.banks[7]?.area ?? 0) - had) < had * 0.06, f("%.0f before, %.0f after, %d times on both or none", had, B.banks[7]?.area ?? -1, both)); for p in [a, b] { p.apart = false }
        // An icicle on the far half of a window that lies across both is drawn there.
        for order in [true, false] { first = order; drag(1000); go(5); let own = A.eaves[7] == nil && B.eaves[7] != nil ? B : A; A.eaves[7] = nil; B.eaves[7] = nil; own.eaves[7] = [Drip(x: 350, size: 1, ice: 9), Drip(x: 60, size: 1, ice: 9)]; go(2); let c = B.pictures(B.banks.values.map(B.shelf)).front.cones; check("across both displays: icicles on both halves", c.contains { abs($0.p.x - 70) < 1 }, "\(c.count) cones on the right"); A.eaves[7] = nil; B.eaves[7] = nil }
        // One display is out of sight for long, the other goes on: when both are there again, nothing has fallen twice.
        first = true; drag(1100); lay(A.banks[7]!); let amount = Settings.shared.amount; cold(.light); for i in A.banks[7]!.h.indices { A.banks[7]!.h[i] = 1 }; b.hidden = true; for _ in 0..<3 { go(2); t += 600 }; go(2); let left = A.banks[7]!.area; b.hidden = false; go(3); check("one display out of sight for long: the weather is not made up twice", left > 500 && abs(A.banks[7]!.area - left) < left * 0.05, f("%.0f before, %.0f after", left, A.banks[7]!.area)); Settings.shared.amount = amount; Scene.shift = 0
        // Separate Spaces: at even speed nothing pulls at the snow while the window goes over.
        for order in [true, false] { first = order; drag(700); go(90); for p in [a, b] { p.apart = true; p.late = 0.033 }; go(5); var pull: Float = 0, lead: [Float] = []; go(120) { i in win.origin.x = 770 + 5 * Double(i); if i > 30, let d = A.banks[7] ?? B.banks[7] { pull = max(pull, length(d.pull)); lead.append((A.banks[7] == nil ? B : A).ahead(d).x) } }; for p in [a, b] { p.apart = false; p.late = 0 }
            check("separate Spaces: an even drag stays even" + (order ? "" : ", asked the other way round"), pull < 400 && lead.min()! > 9 && lead.max()! < 11, f("pull %.0f, %.1f to %.1f points ahead", pull, lead.min() ?? 0, lead.max() ?? 0)) }
        // The displays are arranged anew, in either order: ice, water and all; and a piece that was coming loose lies flat again.
        for order in [true, false] { let P = Pretend(), Q = Pretend(); for (p, x) in [(P, 0.0), (Q, 1280)] { p.sky = sky; p.left = x; p.linked = true; p.typing = true; p.windows = [Win(id: 17, rect: CGRect(x: 1000, y: 300, width: 420, height: 180), layer: 0)] }
            let L = Scene(P, width: 1280, height: 800, scale: 2), R = Scene(Q, width: 1280, height: 800, scale: 2); for _ in 0..<4 { for s in [L, R] { s.step(1 / 60, t) }; t += 1 / 60 }; let d = L.banks[17]!; lay(d); L.eaves[17] = [Drip(x: 60, size: 1, ice: 8)]; L.tanks[17] = 280; d.slides = [Slide(at: 62, left: 8, right: 8, deep: 4, time: 2)]; d.sink[60] = 1.3
            for s in order ? [L, R] : [R, L] { s.handOver() }; L.close(); R.close(); let N = Scene(P, width: 1280, height: 800, scale: 2); N.step(1 / 60, t); check("displays arranged anew: ice and water too" + (order ? "" : ", the other way round"), (N.eaves[17]?.first?.ice ?? 0) > 7 && (N.tanks[17] ?? 0) > 200 && N.banks[17]!.sink.max()! == 0, f("ice %.1f, water %.0f, sunk %.1f", N.eaves[17]?.first?.ice ?? 0, N.tanks[17] ?? 0, N.banks[17]!.sink.max()!)); N.close(); Scene.forget() }
        // It comes back somewhere else and a little narrower: only what lost its ledge is gone.
        do { let P = Pretend(); P.sky = sky; P.linked = true; P.typing = true; P.windows = [Win(id: 18, rect: CGRect(x: 750, y: 300, width: 420, height: 180), layer: 0)]; let L = Scene(P, width: 1280, height: 800, scale: 2); L.step(1 / 60, t); lay(L.banks[18]!); let had = L.banks[18]!.area; L.handOver(); L.close(); P.windows = [Win(id: 18, rect: CGRect(x: 50, y: 300, width: 418, height: 180), layer: 0)]
            let N = Scene(P, width: 1280, height: 800, scale: 2); N.step(1 / 60, t + 1 / 60); check("back in another place, two points narrower: the snow is there", N.banks[18]!.area > had * 0.97, f("%.0f before, %.0f after", had, N.banks[18]!.area)); N.close(); Scene.forget() }
        // The displays are arranged anew.
        drag(1700); let d = B.banks[7]!; lay(d); let was = d.area; B.handOver(); A.close(); B.close(); let C = Scene(b, width: 1280, height: 800, scale: 2); C.step(1 / 60, t)
        check("displays arranged anew: the snow is still there", was > 1000 && abs((C.banks[7]?.area ?? 0) - was) < was * 0.02, f("%.0f before, %.0f after", was, C.banks[7]?.area ?? -1)); C.close(); Scene.forget()
    }

    /// The weather that is made up for the time nobody looked goes by the date, and has mild spells. This finds a date before which it was cold for an hour.
    static func cold(_ a: Amount) { Settings.shared.amount = a; Scene.shift = 0; while (0...12).contains(where: { Climate.at(Date(timeIntervalSinceNow: Scene.shift - Double($0) * 300 + 60), a).T > -2 }) { Scene.shift += 300 } }

    /// Away and back again: displays that are arranged anew at once, a display that was out of sight, things that arrive one after the other, a window made narrower point by point.
    static func returns() {
        typealias Two = (P: Pretend, Q: Pretend, L: Scene, R: Scene)
        func pair(_ w: [Win], apart: Bool = true, swapped: Bool = false) -> Two { let sky = Climate(T: -4, R: 0, clear: 0), P = Pretend(), Q = Pretend(); for (p, x) in [(P, swapped ? 1280.0 : 0), (Q, swapped ? 0 : 1280)] { p.sky = sky; p.left = x; p.linked = true; p.typing = true; p.apart = apart; p.windows = w }; let two = (P, Q, Scene(P, width: 1280, height: 800, scale: 2), Scene(Q, width: 1280, height: 800, scale: 2)); return two }
        func at(_ x: Double, _ w: Double = 420) -> [Win] { [Win(id: 7, rect: CGRect(x: x, y: 300, width: w, height: 180), layer: 0)] }
        func air(_ s: Scene) -> Float { s.lumps.reduce(0) { $0 + $1.load * $1.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 } } + s.dust.reduce(0) { $0 + $1.area } }
        func lay(_ d: Bank) { for i in d.h.indices { d.h[i] = 5; d.den[i] = 200; d.bond[i] = 0.9 } }
        func close(_ s: Scene...) { s.forEach { $0.close() }; Scene.forget() }
        // The main display changes: a tenth of a second later every window has another place, and has not moved.
        for (wide, name) in [(420.0, ""), (418, ", two points narrower")] { let a = pair(at(1500)); for k in 0..<3 { for s in [a.L, a.R] { s.falling = false; s.step(1 / 60, 100 + Double(k) / 60) } }; lay(a.R.banks[7]!); let had = a.R.banks[7]!.area; a.L.handOver(); a.R.handOver(); a.L.close(); a.R.close()
            let b = pair(at(220, wide), swapped: true); for k in 0..<3 { for s in [b.L, b.R] { s.falling = false; s.step(1 / 60, 100.1 + Double(k) / 60) } }; let now = b.R.banks[7]?.area ?? 0; check("arranged anew at once: nothing falls" + name, now > had * 0.97 && air(b.R) < had * 0.03, f("%.0f before, %.0f after", had, now)); close(b.L, b.R) }
        // One grain after the other goes over the edge: none waits for the last.
        for turn in [true, false] { let a = pair([]); for s in [a.L, a.R] { s.falling = false; s.step(1 / 60, 100) }; var most = 0; for k in 1...6 { a.L.dust.append(Dust(p: [1279, 250], v: [180, 0], fall: 0, tau: 9e9, life: 9)); for s in turn ? [a.L, a.R] : [a.R, a.L] { s.step(1 / 60, 100 + Double(k) / 60) }; most = max(most, a.R.dust.count) }
            check("one after the other over the edge: each goes on at once" + (turn ? "" : ", asked the other way round"), a.R.dust.count >= 5 && a.R.dust.map(\.p.x).max()! > 9, f("%.0f there, the first at %.1f", Float(a.R.dust.count), a.R.dust.map(\.p.x).max() ?? -1))
            a.L.dust = [Dust(p: [1279, 250], v: [180, 0], fall: 0, tau: 9e9, life: 9)]; a.R.dust = []; a.L.step(1 / 60, 101); check("  a display with nothing on it wakes up for it", !a.R.bare); close(a.L, a.R) }
        do { let a = pair([]); for s in [a.L, a.R] { s.falling = false; s.step(1 / 60, 100) }; for _ in 0..<5000 { a.L.add(Dust(p: [1279, 250], v: [180, 0], fall: 0, tau: 9e9, life: 9, area: 1)); a.R.add(Dust(p: [300, 250], v: .zero, fall: 0, tau: 9e9, life: 9, area: 1)) }
            for k in 1...3 { for s in [a.L, a.R] { s.step(1 / 60, 100 + Double(k) / 60) } }; check("a cloud goes over into full air: what finds no room is counted", a.R.dust.count <= 5000 && abs(air(a.L) + air(a.R) + a.L.faded + a.R.faded - 10000) < 100, f("%.0f in the air, %.0f faded", Float(a.R.dust.count), a.R.faded)); close(a.L, a.R) }
        // Out of sight for a quarter of an hour and more: the weather is made up once, by whoever looks after the snow next.
        let amount = Settings.shared.amount; cold(.light)
        do { let a = pair(at(300), apart: false); a.L.step(1 / 60, 3000); a.R.step(1 / 60, 3000); a.L.handOver(); a.L.close(); a.R.close(); var area: [Float] = []; for k in 0..<3 { let b = pair(at(300), apart: false); b.L.step(1 / 60, 3901 + Double(k) / 60); area.append(b.L.banks[7]!.area); b.L.handOver(); b.L.close(); b.R.close() }
            check("back after long, and arranged anew at once: made up once", area[0] > 100 && abs(area[2] - area[0]) < area[0] * 0.03, area.map { f("%.0f", $0) }.joined(separator: ", ")); Scene.forget() }
        do { let a = pair(at(1070)); func go(_ n: Int, _ s: [Scene], _ t: Double) { for k in 0..<n { s.forEach { $0.step(1 / 60, t + Double(k) / 60) } } }; go(3, [a.L, a.R], 3000); a.P.hidden = true; go(3, [a.R], 3300); go(3, [a.R], 3600); go(3, [a.R], 3901); for p in [a.P, a.Q] { p.windows = at(1075) }; go(3, [a.R], 3902); let there = a.R.banks[7]?.area ?? 0; a.P.hidden = false; for p in [a.P, a.Q] { p.windows = at(1070) }; go(3, [a.L, a.R], 3903); let back = a.L.banks[7]?.area ?? a.R.banks[7]?.area ?? 0
            check("it goes to the display that was in sight, and back: made up once", there > 100 && abs(back - there) < there * 0.03, f("%.0f there, %.0f back", there, back)); close(a.L, a.R) }
        Settings.shared.amount = amount; Scene.shift = 0
        // What falls off while nobody looks is on the ground when somebody looks again, and it is counted; what was coming loose lies flat.
        do { let a = pair(at(1040)); for s in [a.L, a.R] { s.falling = false }; for k in 0..<3 { for s in [a.L, a.R] { s.step(1 / 60, 3000 + Double(k) / 60) } }; lay(a.L.banks[7]!); let had = a.L.banks[7]!.area; a.P.windows = at(1040, 210); a.Q.windows = at(1040, 210); a.L.step(1 / 60, 3950); check("made narrower while nobody looked: nothing falls, nothing is lost", a.L.lumps.isEmpty && abs(a.L.faded - had / 2) < had * 0.03, f("%.0f lay there, %.0f of it is on the ground", had, a.L.faded)); close(a.L, a.R) }
        do { let a = pair(at(1050), apart: false); func go(_ s: [Scene], _ t: Double) { for k in 0..<3 { s.forEach { $0.falling = false; $0.step(1 / 60, t + Double(k) / 60) } } }; go([a.L, a.R], 3000); let d = a.L.banks[7]!; lay(d); d.slides = [Slide(at: 65, left: 5, right: 5, deep: 4, time: 2)]; for i in 60..<70 { d.sink[i] = 1.3 }; for p in [a.P, a.Q] { p.windows = at(1100) }; a.P.hidden = true; go([a.R], 3300); go([a.R], 3600); go([a.R], 3950); a.P.hidden = false; go([a.L, a.R], 3951)
            check("a slide on a display that was out of sight: it lies flat again", d.sink.max()! == 0 && d.slides.isEmpty, f("sunk %.1f", d.sink.max()!)); close(a.L, a.R) }
        // The left edge goes in one point at a time: what lies there, hangs there or sticks there stays where it is on the screen.
        for step in [1.0, 2, 0.5] { let r = Run(Climate(T: -4, R: 0, clear: 0)); r.p.dock = nil; r.s.falling = false; r.p.windows = [Win(id: 3, rect: CGRect(x: 200, y: 300, width: 420, height: 200), layer: 0)]; r.go(0.1); let d = r.s.banks[3]!; lay(d); d.bond = d.bond.map { _ in 1 }; for i in 90..<100 { d.h[i] = 1 }; r.s.eaves[3] = [Drip(x: 200, size: 1, ice: 8)]; r.s.rests = [Rest(bank: 3, x: 200, spot: Spot())]; r.s.icicles = [Icicle(p: [400, 300], v: .zero, a: 0, w: 0, len: 9, bank: 3, x: 200)]
            let way = Float(60 * step); for k in 1...60 { r.p.windows = [Win(id: 3, rect: CGRect(x: 200 + step * Double(k), y: 300, width: 420 - step * Double(k), height: 200), layer: 0)]; r.go(1 / 60) }
            let low = d.h.indices.filter { d.h[$0] < 2.5 && $0 > 20 && $0 < d.h.count - 20 }, groove = Float(low.reduce(0, +)) / Float(max(1, low.count)) * 2 + way, all = [groove - 189, (r.s.eaves[3]?.first?.x ?? -99) + way - 200, (r.s.rests.first?.x ?? -99) + way - 200, (r.s.icicles.first?.x ?? -99) + way - 200]
            check(f("made narrower from the left, %.1f points at a time: everything keeps its place", step), all.allSatisfy { abs($0) <= 2 }, all.map { f("%.1f", $0) }.joined(separator: ", ")) }
        // Where a window will be when the picture is seen decides what is drawn. What falls goes by where it is.
        var out: [(Float, [Bool])] = []; for late in [Float(0), 0.033] { let r = Run(Climate(T: -4, R: 0, clear: 0)); r.p.dock = nil; r.s.falling = false; r.p.late = late; func w(_ k: Int) { r.p.windows = [Win(id: 1, rect: CGRect(x: 400 - 5 * Double(20 - k), y: 200, width: 200, height: 300), layer: 0), Win(id: 2, rect: CGRect(x: 200, y: 300, width: 700, height: 100), layer: 0)] }
            w(0); r.go(0.1); let d = r.s.banks[2]!; lay(d); d.h = d.h.map { _ in 8 }; r.s.eaves[2] = [Drip(x: 206, size: 1, ice: 5), Drip(x: 406, size: 1, ice: 5)]; for k in 1...20 { w(k); r.go(1 / 60) }; r.s.lumps = []; r.s.dust = []; r.s.release(r.s.shelf(d), .zero, part: 201..<205, leave: 1); out.append((air(r.s), r.s.eaves[2]!.map(\.shut))) }
        check("a window goes past in front: what falls does not depend on what is drawn", out[0].0 > 20 && abs(out[0].0 - out[1].0) < 1 && out[0].1 == out[1].1 && out[0].1 == [true, false], f("%.0f and %.0f in the air", out[0].0, out[1].0))
        do { let r = Run(Climate(T: -8, R: 0, clear: 1)); r.go(6, hurry: 200); let d = r.s.banks[100]!, l = r.s.shelf(d), n = r.s.drawFrost([l]).count; d.seen = d.seen.map { _ in 1.5 }; d.open = d.open.map { _ in false }; let m = r.s.drawFrost([l]).count; check("frost is drawn where it will be seen", n > 20 && m >= n, "\(n) twigs, \(m)") }
        // A slit between two windows in front: powder flies up in the slit and nowhere else.
        do { let r = Run(Climate(T: -4, R: 0, clear: 0)); r.p.dock = nil; r.s.falling = false; r.p.windows = [Win(id: 1, rect: CGRect(x: 100, y: 200, width: 400, height: 300), layer: 0), Win(id: 2, rect: CGRect(x: 512, y: 200, width: 500, height: 300), layer: 0), Win(id: 3, rect: CGRect(x: 200, y: 300, width: 600, height: 200), layer: 0)]; r.go(0.1); let d = r.s.banks[3]!; var n = 0, off = 0; r.s.squall = 260
            for _ in 0..<400 { for i in d.h.indices { d.h[i] = 8; d.den[i] = 120; d.bond[i] = 0.1 }; r.s.dust = []; r.go(1 / 60); for g in r.s.dust where g.fall < 41 { n += 1; let x = g.p.x - g.v.x / 60; if x < 497 || x > 515 { off += 1 } } }; r.s.squall = 0; check("a slit between two windows: powder flies up in the slit only", n > 20 && off == 0, "\(n) grains, \(off) beside it") }
    }

    /// Where another window lies in front, the snow ends at its edge: not beside it, not over it.
    static func seams() {
        // What flies over the edge moves once in a frame, whichever display has its turn first; and one display may stand above the other.
        for (name, x, y, from, v) in [("beside", 1280.0, 0.0, V2(1279, 250), V2(180, 0)), ("below", 0, 800, V2(600, 798), V2(0, 560)), ("above", 0, -800, V2(600, 1), V2(0, -180))] { var end: [V2] = []
            for turn in [true, false] { let P = Pretend(), Q = Pretend(); for p in [P, Q] { p.sky = Climate(T: -4, R: 0, clear: 0); p.linked = true; p.calm = true }; Q.left = x; Q.top = y; let L = Scene(P, width: 1280, height: 800, scale: 2), R = Scene(Q, width: 1280, height: 800, scale: 2); for s in [L, R] { s.falling = false; s.step(1 / 30, 9000) }
                L.dust = [Dust(p: from, v: v, fall: v.y, tau: 9e9, life: 9)]; if v.y > 0 { L.drops = [Drop(p: from, v: v)] }; for k in 1...3 { for s in turn ? [L, R] : [R, L] { s.step(1 / 30, 9000 + Double(k) / 30) } }
                end.append(R.dust.first.map { $0.p + V2(Float(x), Float(y)) } ?? [-1, -1]); if v.y > 0, R.drops.count != 1 { end.append([-2, -2]) }; L.close(); R.close() }
            check("over the edge to a display \(name): it gets there, and moves once a frame", end.count == 2 && end.allSatisfy { abs(length($0 - from) - length(v) * 0.1) < length(v) / 60 }, end.map { f("%.1f,%.1f", $0.x, $0.y) }.joined(separator: "  ")) }
        let r = Run(Climate(T: -4, R: 0, clear: 0)); r.p.dock = nil; var worst: Float = 0
        for x in stride(from: 400.0, to: 404, by: 0.5) { r.p.windows = [Win(id: 1, rect: CGRect(x: x, y: 200, width: 220, height: 200), layer: 0), Win(id: 2, rect: CGRect(x: 200, y: 300, width: 700, height: 200), layer: 0)]; r.go(0.1)
            let d = r.s.banks[2]!; for (edge, way) in [(Float(x) - 200, Float(-1)), (Float(x) + 20, 1)] { // where the drawn value crosses one half
                var at: Float = -99; for i in 1..<d.h.count { let a = d.seen[i - 1] - 0.5, b = d.seen[i] - 0.5; if a * b <= 0, a != b, (b - a) * way > 0 { at = (Float(i - 1) + a / (a - b)) * 2 } }; worst = max(worst, abs(at - edge)) } }
        check("snow behind a window ends exactly at its edge", worst < 0.1, f("off by %.2f points at most", worst))
        // The ends of a ledge are watched like the rest of it.
        for end in [0, 1] { let b = Bank(9, CGRect(x: 0, y: 0, width: 400, height: 100), radius: 18, limit: 20), n = b.h.count; for i in 0..<n { b.h[i] = 2; b.den[i] = 200 }; for i in 0..<5 { b.h[end == 0 ? i : n - 1 - i] = 30 }
            let p = b.overload(-4)?.slide; check(end == 0 ? "a heap at the very left end lets go" : "a heap at the very right end lets go", p.map { $0.side == (end == 0 ? -1 : 1) || abs($0.at - Float(end == 0 ? 0 : n - 1)) < 6 } == true, p.map { "from column \(Int($0.at)) to side \($0.side)" } ?? "nothing gives way") }
        // Two windows in front leave a gap: only what lies in the gap can fall, and it can.
        let g = Bank(9, CGRect(x: 0, y: 0, width: 400, height: 100), radius: 18, limit: 20); for i in g.h.indices { g.h[i] = 40; g.den[i] = 200; g.open[i] = (99...100).contains(i) }
        check("a narrow gap between two windows in front: nothing behind them is touched", (0..<40).allSatisfy { _ in g.overload(-4).map { $0.slide.side == 0 && $0.slide.at - $0.slide.left >= 98 && $0.slide.at + $0.slide.right <= 101 } == true })
        // Made narrow so that every place where it dripped is gone: it finds new ones.
        let n = Run(Climate(T: 3, R: 0, clear: 0)); n.p.dock = nil; n.p.windows = [Win(id: 3, rect: CGRect(x: 200, y: 300, width: 700, height: 200), layer: 0)]; n.go(0.1); for i in n.s.banks[3]!.h.indices { n.s.banks[3]!.h[i] = 9 }
        n.s.eaves[3] = [Drip(x: 660, size: 1)]; n.p.windows = [Win(id: 3, rect: CGRect(x: 200, y: 300, width: 500, height: 200), layer: 0)]; n.go(0.1); var drops = 0; n.go(6, hurry: 30) { _ in drops = max(drops, n.s.drops.count) }
        check("made narrower: it goes on dripping", !(n.s.eaves[3]?.isEmpty ?? false) && drops > 0, "\(drops) drops at once")
        // A window that is made wider one point at a time keeps one column for every two points.
        for i in 0..<61 { r.p.windows[1] = Win(id: 2, rect: CGRect(x: 200, y: 300, width: 700 + Double(i), height: 200), layer: 0); r.go(0.02) }
        check("resized one point at a time: the snow keeps the width of the window", r.s.banks[2]!.h.count == Bank.columns(760), "\(r.s.banks[2]!.h.count) columns")
    }

    static func wild() {
        let r = Run(); r.go(4, hurry: 220); var w = wins(desk), id = 200, most = 0
        for k in 0..<600 { let i = Int.random(in: 0..<max(1, w.count))
            switch Int.random(in: 0..<9) {
            case 0 where w.count < 24: id += 1; w.insert(Win(id: id, rect: CGRect(x: .random(in: -900...1500), y: .random(in: -300...900), width: .random(in: 1...2600), height: .random(in: 1...1400)), layer: 0), at: 0)
            case 1: if !w.isEmpty { w.remove(at: i) }
            case 2, 3: if !w.isEmpty { w[i] = Win(id: w[i].id, rect: w[i].rect.offsetBy(dx: .random(in: -300...300), dy: .random(in: -200...200)), layer: 0) }
            case 4: if !w.isEmpty { let o = w[i].rect; w[i] = Win(id: w[i].id, rect: CGRect(x: o.minX, y: o.minY, width: max(1, o.width + .random(in: -500...500)), height: max(1, o.height + .random(in: -300...300))), layer: 0) }
            case 5: r.p.dock = Bool.random() ? nil : dock(.random(in: 0...1280), .random(in: 0...1))
            case 6: r.p.sky = Climate(T: .random(in: -12...8), R: .random(in: 0...6), clear: .random(in: 0...1)); r.s.squall = .random(in: -200...200)
            case 7: r.s.shakeOff(); r.s.hop(Double(list.minX + 60)...Double(list.minX + 120))
            default: Settings.shared.look = Look.allCases.randomElement()!; r.s.falling.toggle() }
            r.p.windows = w; let a = V2(rnd(-200, 1500), rnd(-200, 1000)), b = V2(rnd(-200, 1500), rnd(-200, 1000)); r.go(0.12, hurry: k % 40 < 4 ? 100 : 1) { t in r.p.hand = a + (b - a) * Float(t / 0.12) }
            _ = r.s.pictures(r.s.banks.values.map(r.s.shelf)); most = max(most, r.s.dust.count + r.s.lumps.count * 30); if !r.sound { break } }
        check("wild: 600 random changes, all numbers sound", r.sound); check("wild: what flies about stays bounded", most < 40_000, "\(most) grains")
        r.p.windows = []; r.p.dock = nil; r.p.sky = Climate(T: -4, R: 0, clear: 0); r.s.falling = false; r.p.hand = [-99, -99]; r.go(9); check("wild: with every window gone, nothing hangs in the air", r.s.banks.isEmpty && r.s.lumps.isEmpty && r.s.icicles.isEmpty && r.s.shards.isEmpty && r.s.cracksEmpty, "\(r.s.banks.count) banks, \(r.s.lumps.count) lumps")
    }
}
extension Scene { var cracksEmpty: Bool { eaves.isEmpty && frost.isEmpty && rests.isEmpty } }
