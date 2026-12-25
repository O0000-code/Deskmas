// Does lying snow behave like snow?   tests/run.sh
import CoreGraphics
import Foundation
import simd

var bad = 0
func check(_ t: String, _ ok: Bool, _ d: String = "") { print(ok ? "ok  " : "FAIL", t, d); if !ok { bad += 1 } }
func f(_ s: String, _ a: CVarArg...) -> String { String(format: s, arguments: a) }
srand48(7)
let calm: (Float) -> Float = { _ in 0 }
func full(_ w: Double, _ depth: Float = 15, minutes: Int = 4, id: Int = 5) -> Bank {
    let b = Bank(id, CGRect(x: 0, y: 0, width: w, height: 300), radius: 18, limit: 21)
    while (b.h.max() ?? 0) < depth { for _ in 0..<Int(w / 4) { b.land(Float(drand48() * w), 1.3) }; _ = b.step(1 / 60, -4, hurry: 20, calm) }
    for _ in 0..<(minutes * 60) { _ = b.step(1 / 60, -4, hurry: 60, calm) }; return b
}

// Shaking a window: nothing is made or lost, and no saw teeth are left.
for (name, w, shake) in [("gentle", 620.0, Float(900)), ("hard", 620, 9000), ("narrow", 200, 5000), ("wide", 1700, 7000)] {
    let b = full(w); var out: Float = 0; let start = b.area
    for k in 0..<360 { let t = Float(k) / 60; b.pull = k < 240 ? [shake * sin(t * 21), 0] : .zero; out += b.step(1 / 60, -4) { _ in 40 * sin(t) }.reduce(Float(0)) { $0 + $1.area } }
    let h = b.h, tip = (6..<(h.count - 6)).map { h[$0] * 2 - h[$0 - 6] - h[$0 + 6] }.max()!
    check("\(name): nothing is made or lost", abs(start - out - b.area) < start * 0.004, f("%.0f = %.0f left + %.0f fallen, off by %.2f %%", start, b.area, out, 100 * (start - out - b.area) / start))
    check("\(name): finite, not negative", h.allSatisfy { $0.isFinite && $0 >= 0 } && b.lip.allSatisfy(\.isFinite) && b.den.allSatisfy { $0 > 50 && $0 < 460 }, f("density %.0f ... %.0f", b.den.min()!, b.den.max()!))
    if name != "gentle" { check("\(name): no sharp ridges", tip < 9, f("sharpest %.1f", tip)) }
}

// The pointer draws a groove.
do { let b = full(600), start = b.area, was = b.h; var out: Float = 0
    for k in 0..<60 { out += b.plough([200 + Float(k) * 3, 7], [203 + Float(k) * 3, 7], 7, speed: 180).reduce(Float(0)) { $0 + $1.area }; out += b.step(1 / 60, -4, calm).reduce(Float(0)) { $0 + $1.area } }
    let cut = b.h, depth = was[110..<180].reduce(0, +) / 70 - cut[110..<180].reduce(0, +) / 70, heap = cut[190..<205].max()! - was[190..<205].max()!
    check("groove: nothing is made or lost", abs(start - out - b.area) < start * 0.004, f("%.0f = %.0f + %.0f", start, b.area, out))
    check("groove: deep behind the pointer", depth > 7, f("%.1f points", depth)); check("groove: a heap in front of it", heap > 1.5, f("%.1f points higher", heap)); check("groove: some of it fell over the edge", out > start * 0.03, f("%.0f %%", 100 * out / start))
    var last = b.h, still = 0; for k in 0..<60 { _ = b.step(1 / 60, -4, calm); let d = zip(last, b.h).map { abs($0 - $1) }.max()!; if d > 0.15 { still = k + 1 }; last = b.h }
    check("groove: when the pointer stops, its walls lean over within a second, and that is all", still <= 60, "\(still) frames")
    for _ in 0..<540 { _ = b.step(1 / 60, -4, calm) }
    let kept = (was[110..<180].reduce(0, +) - b.h[110..<180].reduce(0, +)) / 70 / depth; check("groove: still there after ten seconds", kept > 0.9, f("%.0f %%", 100 * kept))
    let wall = (95..<115).map { b.h[$0] - b.h[$0 + 3] }.max()!; check("groove: its wall stands", wall > 4, f("falls %.1f points within 6", wall))
    for _ in 0..<(60 * 60) { for _ in 0..<3 { b.land(Float(drand48() * 600), 1.3) }; _ = b.step(1 / 60, -4, hurry: 6, calm) }
    check("groove: new snow fills it", b.h[120..<170].reduce(0, +) / 50 > cut[120..<170].reduce(0, +) / 50 + 3, f("%.1f -> %.1f", cut[120..<170].reduce(0, +) / 50, b.h[120..<170].reduce(0, +) / 50))
}
// Pressing: the second push goes less deep than the first.
do { let b = full(600), a = b.h[150]; for _ in 0..<10 { _ = b.plough([300, 24], [300, a - 5], 7, speed: 60) }; let first = a - b.h[150], d1 = b.den[150]; _ = b.plough([300, 24], [300, a - 5 - first], 7, speed: 60)
    check("press: leaves a dent of denser snow", first > 2 && d1 > 190, f("%.1f points, %.0f kg/m³", first, d1)) }

// Left alone under steady snow it never comes to rest: it gets heavy, and parts of it let go.
do { let b = Bank(9, CGRect(x: 0, y: 0, width: 800, height: 300), radius: 18, limit: 21); var falls: [Int] = [], out: Float = 0, deepest: Float = 0
    for s in 0..<(90 * 60) { for _ in 0..<10 { b.land(Float(drand48() * 800), 1.0) }
        if b.slides.isEmpty { for _ in 0..<2 { _ = b.step(0.5, -4, calm) } } else { for _ in 0..<60 { out += b.step(1 / 60, -4, calm).reduce(Float(0)) { $0 + $1.area } } }
        deepest = max(deepest, b.h.max()!); if s % 20 == 0, b.slides.isEmpty, let o = b.overload(-4) { falls.append(s / 60); b.slides.append(o.slide) } }
    let gaps = zip(falls, falls.dropFirst()).map { $1 - $0 }.max() ?? 999; check("alive: it lets go again and again", falls.count > 4 && gaps < 30 && out > 500, "\(falls.count) falls in 90 minutes, longest wait \(gaps) minutes, first after \(falls.first ?? -1), deepest \(f("%.0f", deepest))") }

// However it gives way, over the front or along the ledge: bit by bit, nothing made or lost, and no upright wall is left where it was.
for (name, make) in [("over the front", { (k: Int) in Slide(at: Float(100 + k * 12), left: 40, right: 34, deep: 13, time: 2.2) }), ("along the ledge", { (k: Int) in Slide(at: 70, left: 0, right: 230, deep: Float(38 + k * 6), time: 4, side: 1) })] as [(String, (Int) -> Slide)] {
    var off: Float = 0, wall: Float = 0, block: Float = 0, least: Float = 1, parts = 999, high: Float = 0
    for k in 0..<5 { let b = full(600, 20, minutes: 20, id: 20 + k), start = b.area; var falls: [Float] = []; b.slides = [make(k)]
        for i in 0..<(60 * 9) { falls += b.step(1 / 60, -4, calm).map(\.area); if i % 6 == 0 { high = max(high, (14..<(b.h.count - 14)).map { abs(b.top($0) - b.top($0 - 1)) }.max()!) } }
        let all = falls.reduce(0, +); off = max(off, abs(start - all - b.area) / start); block = max(block, falls.max()! / all); least = min(least, all / start); parts = min(parts, falls.count)
        wall = max(wall, (14..<(b.h.count - 14)).map { abs(b.h[$0] - b.h[$0 - 1]) }.max()!); if !b.slides.isEmpty { wall = 99 } }
    check("\(name): nothing is made or lost", off < 0.006, f("off by %.2f %%", 100 * off)); check("\(name): it comes down bit by bit", parts > 20 && block < 0.33 && least > 0.02, "at least \(parts) pieces, the largest \(f("%.0f %% of all, at least %.0f %% of the snow falls", 100 * block, 100 * least))")
    check("\(name): no upright wall, neither while it moves nor after", wall < 3 && high < 5, f("steepest %.1f points between two columns, %.1f on the way", wall, high)) }

// Wind blows the crests down and fills the hollows. It must not pile level snow up into a row of even waves.
func waves(_ h: [Float]) -> Float { let r = 24, c = r..<(h.count - r); return (c.map { i in let d = h[i] - h[(i - r)...(i + r)].reduce(0, +) / Float(2 * r + 1); return d * d }.reduce(0, +) / Float(c.count)).squareRoot() }
for v in [Float(60), 150, 250] { let b = full(620, minutes: 1), start = b.area, was = waves(b.h); var out: Float = 0; for _ in 0..<600 { out += b.step(1 / 60, -4) { _ in -v }.reduce(Float(0)) { $0 + $1.area } }
    check(f("wind of %.0f for ten seconds: no row of waves", v), waves(b.h) < was + 1, f("%.1f -> %.1f points", was, waves(b.h))); check("  some of it blows away, most stays", b.area > start * 0.6 && (v < 100 || out > start * 0.005), f("%.0f %% left", 100 * b.area / start))
    check("  nothing is made or lost", abs(start - out - b.area) < start * 0.01, f("off by %.2f %%", 100 * (start - out - b.area) / start)) }
do { let b = full(620, minutes: 1); b.vel = [400, 0]; var blown: [Spill] = []; for _ in 0..<300 { blown += b.step(1 / 60, -4) { _ in -120 } }       // a window that moves to the right feels the wind from the right
    // The first position is on the donor. Relative to the moving window,
    // some of the powder must clear the trailing edge within a short flight.
    let crosses = blown.contains { $0.x + 0.2 * ($0.vel.x - b.vel.x) < 0 }
    let trails = blown.allSatisfy { $0.blown && $0.x >= 0 && $0.x <= 620 && $0.vel.x > 150 && $0.vel.x < 380 }
    check("wind: what blows off a moving window falls behind it", blown.count > 100 && crosses && trails,
          f("%.0f times, at %.0f to %.0f, the window at 400", Double(blown.count),
            blown.map(\.vel.x).min() ?? 0, blown.map(\.vel.x).max() ?? 0))
}
func blown(_ v: Float, _ b: Bank) -> Float { var s: Float = 0; for _ in 0..<300 { s += b.step(1 / 60, -4) { _ in v }.reduce(Float(0)) { $0 + ($1.blown ? $1.area : 0) } }; return s }
do { let gentle = blown(45, full(620, minutes: 1)), strong = full(620, minutes: 1), had = strong.area, s = blown(150, strong), soaked = full(620, minutes: 1); soaked.wet = 1; let w = blown(150, soaked)
    check("wind: a strong one lifts a veil of powder, a light one does not", gentle < s * 0.05 && s > had * 0.01 && s < had * 0.2, f("%.1f %% of the snow in five seconds, %.1f %% in a light one", 100 * s / had, 100 * gentle / had)); check("wind: wet snow stays where it is", w < s * 0.1, f("%.0f, dry %.0f", w, s)) }
do { let b = full(600, minutes: 1); for k in 0..<20 { _ = b.plough([250 + Float(k) * 3, 7], [253 + Float(k) * 3, 7], 7, speed: 180) }; let low = b.h[128..<150].reduce(0, +) / 22; for _ in 0..<1200 { _ = b.step(1 / 60, -4) { _ in 150 } }
    check("wind: a hollow fills", b.h[128..<150].reduce(0, +) / 22 > low + 1.5, f("%.1f -> %.1f points", low, b.h[128..<150].reduce(0, +) / 22)) }

// Every column answers for itself: one loose spot does not carry off the frozen snow beside it. What is soaked or frozen through stays, whatever the wind. Behind another window there is no wind.
do { let b = full(420); for i in b.h.indices { b.h[i] = 8; b.den[i] = 180; b.bond[i] = 0.3; b.crust[i] = i == 150 ? 0 : 1 }; for _ in 0..<60 { _ = b.step(1 / 60, -4) { _ in -150 } }; check("wind: a loose spot goes, the frozen snow beside it stays", b.h[151] > 7.7 && b.h[153] > 7.9, f("%.2f and %.2f of 8 points", b.h[151], b.h[153]))
    let w = full(600, minutes: 1); w.wet = 1; let c = full(600, minutes: 1); for i in c.crust.indices { c.crust[i] = 1 }; let lay = w.area + c.area; var gone: Float = 0; for _ in 0..<300 { gone += (w.step(1 / 60, 0) { _ in 250 } + c.step(1 / 60, 0) { _ in 250 }).reduce(Float(0)) { $0 + $1.area } }; check("wind: a storm takes next to nothing from soaked or frozen snow", gone < lay * 0.005, f("%.0f of %.0f", gone, lay))
    let k = full(600, minutes: 1); for i in k.open.indices { k.open[i] = false }; var out = 0; for _ in 0..<300 { out += k.step(1 / 60, -4) { _ in 150 }.count }; check("wind: none behind another window", out == 0, "\(out) puffs") }
// The weather went on unseen. No snowfall, no more snow; some snowfall, no more than fell.
do { for (fell, den) in [(Float(0), Float(100)), (0, 300), (4, 100), (4, 300)] { let b = Bank(158, CGRect(x: 0, y: 0, width: 600, height: 300), radius: 18, limit: 20); for i in b.h.indices { b.h[i] = 8; b.den[i] = den }; let a = b.area; b.sleep(fallen: fell, thaw: 0); let more = b.area - a, most = fell * 170 / 120 * 602
    check(f("asleep, %.0f points fell on snow of %.0f kg", fell, den), more >= -a * 0.001 && more <= most * 1.05 + a * 0.001 && (fell == 0 || more > most * 0.5), f("%.0f more, %.0f fell", more, most)) } }
// An empty ledge does not soak and does not freeze; a slab that slides away takes its crust along.
do { let b = Bank(5, CGRect(x: 0, y: 0, width: 600, height: 300), radius: 18, limit: 20); for _ in 0..<36 { _ = b.step(1 / 60, 2, hurry: 100, calm) }; for _ in 0..<180 { _ = b.step(1 / 60, -7, hurry: 100, calm) }; check("crust: none on an empty ledge", b.wet < 0.01 && b.crust.max()! < 0.01, f("water %.2f, crust %.2f", b.wet, b.crust.max()!))
    let c = full(600); for i in c.crust.indices { c.crust[i] = 1 }; _ = c.clear(100..<140, keep: 1); for _ in 0..<30 { c.settle(240, 6) }; check("crust: where a slab has gone, fresh snow is soft", c.crust[104..<136].max()! < 0.05, f("%.2f", c.crust[104..<136].max()!)) }
// One column between two windows in front is enough to let go, wherever it is.
for i in [99, 100] { let b = Bank(7, CGRect(x: 0, y: 0, width: 420, height: 300), radius: 18, limit: 20); for k in b.h.indices { b.h[k] = 28; b.den[k] = 160; b.open[k] = k == i }; check("too heavy: seen through a gap of one column, at \(i)", b.overload(-4) != nil) }

// Near an end the cover rises almost upright and is soon level, thicker covers more steeply: no slope of its own (von Festenberg & Gumhold 2009). The mean of both ends of eight ledges.
do { var level: [Float] = [], tip: [Float] = [], steep: [Float] = []
    for depth in [Float(6), 14] { var p = [Float](repeating: 0, count: 16), deep: Float = 0
        for id in 3..<11 { let b = Bank(id, CGRect(x: 0, y: 0, width: 420, height: 300), radius: 18, limit: 40), n = b.h.count; func mid() -> Float { b.h[40..<(n - 40)].reduce(0, +) / Float(n - 80) }
            while mid() < depth { for _ in 0..<120 { b.land(Float(drand48() * 420), 1.3) }; _ = b.step(1 / 60, -4, hurry: 20, calm) }
            let m = mid(); deep += m / 8; for i in p.indices { p[i] += (b.h[i] + b.h[n - 1 - i]) / m / 16 } }
        level.append(p[4...8].reduce(0, +) / 5); tip.append(p[0]); steep.append((1..<9).map { p[$0] - p[$0 - 1] }.max()! * deep / 2) }
    check("edge: level again 8 points in", level.allSatisfy { $0 > 0.92 }, f("%.0f %% and %.0f %% of the depth", level[0] * 100, level[1] * 100)); check("edge: hardly any snow on the very end", tip.allSatisfy { $0 < 0.35 }, f("%.0f %% and %.0f %%", tip[0] * 100, tip[1] * 100))
    check("edge: a thicker cover has a steeper end", steep[1] > steep[0] * 1.25, f("%.2f and %.2f points up per point", steep[0], steep[1])) }

do { let b = full(600); for i in 0..<120 { b.h[i] = 0 }; b.wet = 0.8; for i in b.crust.indices { b.crust[i] = 0 }; _ = b.step(1 / 60, -7, hurry: 100, calm); let bare = b.h.indices.filter { b.h[$0] < 0.05 }; check("crust: only where snow lies", bare.count > 60 && bare.allSatisfy { b.crust[$0] < 0.001 } && b.crust[250] > 0.01, f("%.0f bare places, %.2f on the snow", Float(bare.count), b.crust[250]))
    let c = full(600); for i in c.h.indices { c.h[i] = 0; c.crust[i] = 1 }; c.land(300, 1.3); check("crust: the first flake on a bare place is loose", zip(c.h, c.crust).allSatisfy { $0.0 < 0.0001 || $0.1 < 0.01 })
    let d = full(600); for i in d.crust.indices { d.crust[i] = 1 }; _ = d.scoop(150, 6, 10); check("crust: a scoop breaks it", d.crust[150] < 0.1 && d.crust[250] == 1, f("%.2f", d.crust[150])) }
// All of the old snow melts while the Mac sleeps, and then it snows: that snow is dry. Snow that slides takes its crust along and leaves none behind.
do { let b = full(600); for _ in 0..<36 { _ = b.step(1 / 60, 2, hurry: 100, calm) }; let was = b.wet; b.sleep(fallen: 4, thaw: 40); let wet = b.wet; for _ in 0..<180 { _ = b.step(1 / 60, -7, hurry: 100, calm) }; check("asleep: new snow does not inherit old water", was > 0.4 && wet == 0 && b.crust.max()! < 0.01, f("water %.2f, then %.2f, crust %.2f", was, wet, b.crust.max()!))
    let c = full(600); for i in c.h.indices { c.h[i] = 6; c.den[i] = i == 150 ? 300 : 120; c.crust[i] = i == 150 ? 1 : 0; c.u[i] = 600 }; c.awake = 1; _ = c.step(1 / 60, -4, calm); let k = c.crust.indices.max { c.crust[$0] < c.crust[$1] }!, heavy = c.den.indices.max { c.den[$0] < c.den[$1] }!; check("crust: it slides along with its snow", abs(k - heavy) <= 1 && c.crust[150] < 0.05 && heavy > 151, "crust at \(k), its snow at \(heavy)") }
// A long night of heavy snow leaves no more than the ledge can hold; a place far beyond the ends is one of the ends.
do { let b = full(600); b.sleep(fallen: 90, thaw: 0); check("asleep: never more than the ledge can hold", b.h.max()! <= b.limit, f("%.1f of %.0f points", b.h.max()!, b.limit)); check("a place far away is one of the ends", b.column(1e30) == b.h.count - 1 && b.column(-1e30) == 0 && b.column(.infinity) == b.h.count - 1) }
// Wet and frozen: a thaw fills the snow with water, the frost after it makes a crust, new snow hides the crust, a finger breaks it.
do { let b = full(600); check("wet: cold snow is dry", b.wet < 0.01 && b.crust.max()! < 0.01)
    for _ in 0..<36 { _ = b.step(1 / 60, 2, hurry: 100, calm) }; let wet = b.wet, soft = b.crust.max()!
    for _ in 0..<180 { _ = b.step(1 / 60, -7, hurry: 100, calm) }; let hard = b.crust[150]
    check("wet: a thaw of an hour soaks it", wet > 0.55 && wet < 0.8 && soft < 0.05, f("%.2f, %.1f points deep", wet, b.h[80])); check("crust: the frost after it freezes the surface", hard > 0.5 && b.wet < wet * 0.3, f("crust %.2f, water %.2f", hard, b.wet)); check("crust: never more ice than there was water", hard <= wet + 0.001)
    for _ in 0..<4 { _ = b.plough([200, 24], [200, b.h[100]], 7, speed: 60) }; check("crust: a finger breaks it", b.crust[100] < hard * 0.4 && b.crust[200] > hard * 0.9, f("%.2f, beside it %.2f", b.crust[100], b.crust[200]))
    for _ in 0..<60 { for _ in 0..<60 { b.land(Float(drand48() * 600), 1.3) }; _ = b.step(1 / 60, -4, calm) }; check("crust: new snow hides it", b.crust[150] < hard * 0.3, f("%.2f", b.crust[150])) }

// Fresh snow packs under its own weight; the amount stays the same.
do { let b = full(600, 18, minutes: 0), a = b.area, h0 = b.h[150], d0 = b.den[150]; for _ in 0..<(60 * 30) { _ = b.step(1 / 60, -4, hurry: 30, calm) }; check("packing: less deep, denser, the same snow", b.h[150] < h0 * 0.9 && b.den[150] > d0 * 1.1 && abs(b.area - a) < a * 0.01, f("%.1f -> %.1f points, %.0f -> %.0f kg/m³", h0, b.h[150], d0, b.den[150])) }

// A mild spell: what goes missing has become water.
do { let b = full(600), a = b.area; for _ in 0..<(60 * 60) { _ = b.step(1 / 60, 2, hurry: 5, calm) }; check("thaw: what is gone became water", b.melt > a * 0.1 && abs(a - b.area - b.melt) < a * 0.01, f("%.0f = %.0f + %.0f water", a, b.area, b.melt)) }

// An icon of the Dock grows under the snow and shrinks again.
do { let b = full(800, 14), a = b.area; var out: Float = 0; func rise(_ k: Float) { for i in b.base.indices { let x = Float(i) * 2; b.base[i] = x > 340 && x < 410 ? 14 * k : 0 } }
    for k in 0..<30 { rise(min(1, Float(k) / 8)); out += b.step(1 / 60, -4, calm).reduce(Float(0)) { $0 + $1.area } }; let on = b.h[175..<200].reduce(0, +) / 25, beside = b.h[163..<169].reduce(0, +) / 6
    for k in 0..<30 { rise(max(0, 1 - Float(k) / 8)); out += b.step(1 / 60, -4, calm).reduce(Float(0)) { $0 + $1.area } }
    check("Dock: snow rides up on the icon", on > 5, f("%.1f points on it, %.1f beside it", on, beside)); check("Dock: nothing is made or lost", abs(a - out - b.area) < a * 0.005, f("%.0f = %.0f + %.0f", a, b.area, out)) }

let r = full(400), a0 = r.area, sp = r.resize(CGRect(x: 100, y: 0, width: 200, height: 300)).reduce(Float(0)) { $0 + $1.area }
check("resize: what loses its ledge falls", abs(a0 - r.area - sp) < a0 * 0.01, f("%.0f = %.0f + %.0f", a0, r.area, sp))
for _ in 0..<(60 * 40) { _ = r.step(1 / 60, -4, thaw: 1, calm) }; check("melt away: gone after 40 s", (r.h.max() ?? 9) < 0.12, f("%.2f", r.h.max() ?? 9))
for w in [0.0, 1, 3, 40, 49, 60] { let t = Bank(1, CGRect(x: 0, y: 0, width: w, height: 80), radius: 18, limit: 21); t.land(1, 5); t.hit(1, 50, [90, 900], 26); _ = t.plough([-20, 3], [60, -4], 7, speed: 900); t.settle(1, 4); t.mark(); _ = t.overload(3); _ = t.trickle(3); t.slides = [Slide(at: 2, left: 4, right: 4, deep: 6, time: 1), Slide(at: 3, left: 0, right: 9, deep: 40, time: 2, side: 1)]; for _ in 0..<50 { _ = t.step(1 / 60, 3, hurry: 40) { _ in 200 } } }
print("ok   tiny ledges do not crash"); exit(bad == 0 ? 0 : 1)
