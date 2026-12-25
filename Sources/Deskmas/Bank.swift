// Snow lying on one ledge, in columns two points wide. Each column knows how deep it is, how dense, and how well its grains hold together.
//   Weight packs it (Jordan 1991); lying still knits it together; being moved breaks the bonds again. Strength follows density and bonds,
//   and strength decides everything one can see: how steep a cut stands, what hangs on when the window jerks, how big the pieces are.
//   Shaken snow slides as a thin avalanche (Savage & Hutter 1989). A tool that passes moves snow by the way it goes, not by its speed: when it stops, the snow stops.
// Moving, breaking and falling neither make nor lose snow. Amounts that leave a bank are given as fresh snow of 120 kg/m³.
import CoreGraphics
import simd

let gravity: Float = 1500                                           // points per second squared; the desk is a small world and falls a little slowly
struct Spill { var x: Float, area: Float, vel: V2, lip = false, blown = false, tool: V2? = nil, size = V2(), low: Float = 0 }    // snow that has just left: over an end, over the front edge, lifted by the wind, or thrown by a tool that is at `tool`; size: how wide and tall a piece was; low: how far below the edge it hung

final class Bank {
    static let dock = -1, fresh: Float = 120, packed: Float = 450
    static var fine: Float = 0.45                                               // how much of what comes off is powder rather than lumps, from 0 to 1: the user's choice
    let id: Int, radius: Float, seed: Float
    var rect: CGRect
    var h: [Float], den: [Float], bond: [Float], u: [Float], lip: [Float]       // depth, density in kg/m³, bonds 0 ... 1, speed, overhang
    var base: [Float], sink: [Float]                                            // how far the ledge itself stands up here: icons of the Dock that grow; how far the snow has already slid down over the front
    var stands: [Stand]?                                                        // the houses and firs on it (Village.swift)
    var slides: [Slide] = [], glide: [Float]                                    // what is giving way at the moment, and how fast it runs along the ledge there
    var open: [Bool], seen: [Float]                                             // no window in front of this column; and how far it is from the edge of one, in columns: 0.5 is on the edge
    var lines: [[Float]] = []                                                   // where the surface was when the weather changed, oldest first
    var lean: Float = 0, slip: Float = 0, vel = V2(), aim = V2(), still = 9, pull = V2(), awake: Float = 1, jolt: Float = 0, melt: Float = 0, followed = 0.0, lived = 0.0, asked = -1.0, owner: ObjectIdentifier?, looked = 0.0, at = 0.0, got: Float = 0                          // looked: when its place last changed or was seen to rest; at: how far its weather has got, on the clock that also runs during sleep; got: all lumps and powder that ever came down here
    var wet: Float = 0, crust: [Float]                                            // water between the grains, 0 ... 1; and how much of the surface froze over after a thaw
    private var skew: Float = 0; private(set) var shifted: Float = 0                  // how much of a change of the left edge is still owed, less than a column; how far the last change of width moved the snow along the ledge
    var limit: Float { didSet { if limit != oldValue { awake = max(awake, 0.1) } } }        // about how deep it gets before it lets go
    private var leanV: Float = 0, m: [Float], q: [Float], md: [Float], mb: [Float], mc: [Float], over: [Float] = [0, 0], veil: Float = 0, run = 0.0; var crumbs: Float = 0; fileprivate var shelter: [Float]
    var broken: [Float]                                                         // 1 where the snow is moving or has just moved, back to 0 within a few seconds: such snow holds no face
    private var dirty: ClosedRange<Int>?, cut = false, late: Float = 0, beat = 0

    static func columns(_ width: Double) -> Int { max(2, Int(width / 2) + 1) }
    init(_ id: Int, _ r: CGRect, radius: Float, limit: Float) {
        self.id = id; rect = r; self.radius = radius; self.limit = limit; seed = Float((id &* 7919) % 977) / 13
        let n = Bank.columns(r.width), z = [Float](repeating: 0, count: n)
        h = z; u = z; lip = z; base = z; sink = z; glide = z; broken = z; m = z; q = z; md = z; mb = z; mc = z; crust = z; den = .init(repeating: Bank.fresh, count: n); bond = z
        open = .init(repeating: true, count: n); seen = .init(repeating: 1, count: n); shelter = Bank.swell(n, id)
    }
    /// All the snow that lies here, as fresh snow.
    var area: Float { var s: Float = 0; for i in h.indices { s += h[i] * den[i] }; return s * 2 / Bank.fresh + over[0] + over[1] + crumbs + veil }
    /// How high the surface is above the ledge. Icons lift it, and snow that hangs over the front has sunk.
    @inline(__always) func top(_ i: Int) -> Float { h[i] + base[i] - sink[i] }
    func column(_ x: Float) -> Int { max(0, min(h.count - 1, Int(max(-9, min(Float(h.count), x / 2))))) }

    /// Along the ledge the cover is even, but for a very long swell. Its ends need no rule of their own: what lands within six points of one is gone, and a flake spreads six points around where it lies (`land`),
    /// so near an edge the cover rises almost upright and is level a few points further in, as in photographs and in the model of von Festenberg & Gumhold (2009).
    private static func swell(_ n: Int, _ id: Int) -> [Float] { (0..<n).map { let x = Double($0) * 2; return Float(max(0.6, min(1.05, 0.86 + 0.17 * noise(x / 210, id) + 0.05 * noise(x / 74, id + 1)))) } }

    // MARK: putting and taking
    @inline(__always) private func put(_ i: Int, _ v: Float, _ d: Float, _ b: Float) {
        let t = h[i] + v; guard t > 1e-5 else { return }; den[i] = (h[i] * den[i] + v * d) / t; bond[i] = (h[i] * bond[i] + v * b) / t; crust[i] *= h[i] < 0.05 ? 0 : max(0, 1 - v * 0.8); h[i] = t }
    func stir(_ a: Int, _ b: Int) { cut = true; touch(a - 2, b + 2) }
    private func touch(_ a: Int, _ b: Int) { let lo = max(0, min(h.count - 1, a)), hi = max(lo, min(h.count - 1, b)); dirty = dirty.map { min($0.lowerBound, lo)...max($0.upperBound, hi) } ?? lo...hi }
    /// These columns have been disturbed: for a few seconds they hold no wall.
    func loosen(_ a: Int, _ b: Int, _ v: Float) { let lo = max(0, a), hi = min(h.count - 1, b); if lo > hi { return }; for i in lo...hi { broken[i] = max(broken[i], v) }; touch(lo, hi) }
    /// How high a wall of this snow stands by itself, in points (a cohesive soil stands to 4c/ρg; strength grows with density).
    @inline(__always) private func stand(_ i: Int) -> Float { min(12, 40 * pow(den[i] / 250, 1.73) * bond[i]) }

    /// The window was made wider or narrower: the snow stays where it is, what lost its ledge falls.
    func resize(_ r: CGRect) -> [Spill] {
        level()
        let n = Bank.columns(r.width), want = Float(r.minX - rect.minX) / 2 + skew, o = Int(want.rounded()); skew = want - Float(o); shifted = -Float(o) * 2; var out: [Spill] = []          // moved one point at a time, the left edge goes past a column every second time
        for s in [0..<max(0, min(h.count, o)), min(h.count, max(0, n + o))..<h.count] { var sum: Float = 0; for i in s { sum += h[i] * den[i] / Bank.fresh * 2; if sum > 6 || i == s.upperBound - 1, sum > 0 { out.append(Spill(x: Float(i - o) * 2, area: sum, vel: .zero)); sum = 0 } } }
        func moved(_ a: [Float], _ e: Float) -> [Float] { (0..<n).map { let j = $0 + o; return j >= 0 && j < a.count ? a[j] : e } }
        h = moved(h, 0); u = moved(u, 0); lip = moved(lip, 0); den = moved(den, Bank.fresh); bond = moved(bond, 0); crust = moved(crust, 0); lines = lines.map { moved($0, 0) }
        base = .init(repeating: 0, count: n); sink = base; glide = base; broken = base; m = base; q = base; md = base; mb = base; mc = base; open = .init(repeating: true, count: n); seen = .init(repeating: 1, count: n)
        shelter = Bank.swell(n, id); rect = r; awake = 1; dirty = 0...(n - 1); return out
    }

    /// One flake. It rolls to the lowest place near by, so the surface stays even and a cut fills from its floor.
    func land(_ x: Float, _ area: Float) {
        var c = Int(x / 2); guard c > 2, c < h.count - 3, open[c] else { return }
        let k = shelter[c]; for d in [-3, 3, -2, 2, -1, 1] where top(c + d) < top(c) - 0.1 { c += d; if c < 3 || c > h.count - 4 { c = max(3, min(h.count - 4, c)) } }
        let a = area / 2 * (0.3 + k) * max(0, 1.35 - h[c] / (limit * 1.6)); for (d, w) in Bank.bump { put(c + d, a * w, 100, 0.12) }
    }
    private static let bump: [(Int, Float)] = [(-3, 0.05), (-2, 0.11), (-1, 0.2), (0, 0.28), (1, 0.2), (2, 0.11), (3, 0.05)]

    /// Powder comes to rest: all of it stays.
    func settle(_ x: Float, _ area: Float) {
        let c = column(x), v = area * Bank.fresh / 150 / 2; got += area; for (k, w) in [(-2, 0.1), (-1, 0.24), (0, 0.32), (1, 0.24), (2, 0.1)] as [(Int, Float)] { put(max(0, min(h.count - 1, c + k)), v * w, 150, 0.08) }
        touch(c - 3, c + 3)
    }

    /// A lump comes down: it dents what lies there, stays as a broken heap, and shakes the bank.
    func hit(_ x: Float, _ area: Float, _ v: V2, _ r: Float) {
        let n = h.count, c = column(x), w = max(2, Int(r / 2)); guard n > 4 else { return }          // what lands beside the end belongs to the same heap
        let lo = max(0, c - w), hi = min(n - 1, c + w); guard lo <= hi else { return }
        var s: Float = 0; for i in lo...hi { let t = Float(i - c) / Float(w + 1); s += 1 - t * t }
        got += area; let push = min(0.10, abs(v.y) / 9000)
        for i in lo...hi { let t = Float(i - c) / Float(w + 1), k = (1 - t * t) / max(s, 0.01)
            squeeze(i, h[i] * push * (1 - t * t)); put(i, area * Bank.fresh / 200 / 2 * k, 200, 0.05) }
        jolt = min(1, jolt + area * abs(v.y) / 260_000); loosen(lo - 7, hi + 7, 1)
    }
    /// Press a column down by v points: the same snow, denser. Returns how much gave way.
    @discardableResult private func squeeze(_ i: Int, _ v: Float) -> Float {
        let least = h[i] * den[i] / Bank.packed, g = max(0, min(v, h[i] - least)); guard g > 0, h[i] > g else { return 0 }
        den[i] *= h[i] / (h[i] - g); let f = (h[i] - g) / h[i]; for k in lines.indices { lines[k][i] *= f }; h[i] -= g; bond[i] = min(1, bond[i] + g * 0.05); return g
    }

    /// A blunt tool of radius r goes from a to b (x along the ledge, y up from it).
    /// Pressed down it packs the snow under it; pushed along it packs the snow ahead, then heaps it up, until pieces of the heap fall over the edge.
    func plough(_ a: V2, _ b: V2, _ r: Float, speed: Float) -> [Spill] {
        let n = h.count, way = length(b - a); guard n > 12, way > 0.05 else { return [] }
        let d = (b - a) / way, parts = max(1, Int(way / 2)), fast = smooth(500, 2400, speed), side = d.x < 0 ? -1 : 1; var out: [Spill] = []
        for s in 1...parts { let p = a + (b - a) * Float(s) / Float(parts), lo = max(0, Int(((p.x - r) / 2).rounded(.up))), hi = min(n - 1, Int(((p.x + r) / 2).rounded(.down))); guard lo <= hi else { continue }
            var took: Float = 0                                                                         // as volume of fresh snow
            for i in lo...hi { let dx = Float(i) * 2 - p.x, k = r * r - dx * dx; guard k > 0, h[i] > 0.05 else { continue }
                let y = k.squareRoot(), bottom = max(base[i], p.y - y); var c = min(base[i] + h[i], p.y + y) - bottom; guard c > 0 else { continue }
                if d.y < 0 { c -= squeeze(i, c * -d.y * (1 - smooth(140, 420, den[i]))) }
                c = min(c, h[i]); h[i] -= c; took += c * den[i] / Bank.fresh; bond[i] *= 0.85; crust[i] *= 0.3; cut = true }
            guard took > 0 else { continue }
            took *= 2; touch(lo - 14, hi + 14); loosen(lo - 8, hi + 8, 0.6)
            let c = Int(p.x / 2), up = max(0, d.y)
            // Thrown off when it goes fast or upwards; a little of what is pushed always goes over the front edge.
            let thrown = took * min(0.9, fast * 0.55 + up * 0.5 * (0.3 + fast)); crumbs += took * 0.10 * abs(d.x); var rest = took - thrown - took * 0.10 * abs(d.x)
            if thrown > 0 { out.append(Spill(x: p.x + d.x * r, area: thrown, vel: d * speed, tool: p)) }
            // Ahead of the tool: loose snow packs first, and what does not fit any more is heaped on top.
            let ends = abs(d.x) > 0.35 ? [side] : [-1, 1]
            for e in ends { let share = rest / Float(ends.count), near = e > 0 ? hi + 1 : lo - 1
                for j in 0..<7 { let i = near + e * j; guard i >= 0, i < n else { break }; squeeze(i, h[i] * 0.05 * abs(d.x) * (1 - smooth(150, 300, den[i]))); bond[i] *= 0.93 }
                for j in 0..<6 { let i = near + e * j, v = share * Float(6 - j) / 21; if i < 0 || i >= n { over[i < 0 ? 0 : 1] += v } else { put(i, v * Bank.fresh / 190 / 2, 190, 0.10) } } }
            rest = 0
            // A heap can only get so high: some way above the snow that lies ahead of it.
            let j = max(4, min(n - 5, c + side * (Int(r / 2) + 5))), tall = max(limit * 0.95 + 3, min(limit * 1.9, h[max(0, min(n - 1, j + side * 11))] + 7)); var lump: Float = 0
            for i in max(0, j - 5)...min(n - 1, j + 5) where h[i] > tall { let v = h[i] - tall * rnd(0.62, 0.8); lump += v * den[i] / Bank.fresh * 2; h[i] -= v; cut = true }
            if lump > 0 { crumbs += lump }
            if crumbs > .random(in: 16...60) { out.append(Spill(x: Float(j) * 2 + rnd(-5, 5), area: crumbs, vel: [d.x * min(speed, 500) * 0.14, 0], lip: true)); crumbs = 0 }
            for (k, x) in [(0, Float(-2)), (1, Float(n) * 2)] where over[k] > 14 { out.append(Spill(x: x, area: over[k], vel: d * min(speed, 700) * 0.3)); over[k] = 0 }
        }
        return out
    }

    // MARK: time
    /// `T` is the temperature; `thaw` 0 ... 1 melts everything within a minute; `hurry` makes the slow things go faster.
    func step(_ dt: Float, _ T: Float, thaw: Float = 0, hurry: Float = 1, _ wind: (Float) -> Float) -> [Spill] {
        let n = h.count
        late += dt; beat += 1; jolt *= 1 - min(1, dt * 0.8); if beat % 6 == 0 || thaw > 0 || hurry > 4 { age(late * hurry, T, thaw, late); if n > 24 { creep(late, T) }; late = 0 }
        guard n > 24 else { awake = 0; return [] }

        // The bank as a whole leans against the pull and comes back without bouncing.
        var out: [Spill] = []
        let k: Float = 95, goal = max(-7, min(7, -pull.x * 0.0045)); leanV += (k * (goal - lean) - 1.8 * k.squareRoot() * leanV) * dt; lean += leanV * dt
        if length(pull) > 60 { awake = 0.8 }
        slide(dt, &out)
        if awake > 0 { awake -= dt; for _ in 0..<2 { if !flow(dt / 2, &out) { break } } }
        if beat % 2 == 0 { drift(dt * 2, wind, &out) }
        // Snow creeps over the front edge under its own weight, further where it is loose.
        if beat % 4 == 0 { let grow = min(1, dt * 0.40 * max(1, hurry * 0.25))
            for i in 0..<n { let t = max(0, min(1, (h[i] - 4) / 9)) * Float(0.8 + 4.6 * max(0, noise(Double(i) / 9.5, id &+ 31) * 0.8 + 0.2)); if t != lip[i] { lip[i] += (t - lip[i]) * (t > lip[i] ? grow : min(1, dt * 24)) } } }
        if beat % 4 == 0 { for i in 0..<n where broken[i] > 0 { broken[i] = max(0, broken[i] - dt * 4 / 5) } }
        slump(); if cut { cut = false; for k in lines.indices { for i in 0..<n where lines[k][i] > h[i] { lines[k][i] = h[i] } } }
        return out
    }

    /// The slow life of lying snow: it packs under its own weight, its grains knit together, and above freezing it turns wet, sinks and runs off.
    private func age(_ dt: Float, _ T: Float, _ thaw: Float, _ real: Float) {
        let s = dt * 60, cold = min(0, T), a = 2.777e-6 * exp(0.04 * cold), eta = 3.6e6 * exp(-0.08 * cold), heal = 1 - exp(-s / 9000), warm = max(0, T)
        // Water fills the pores within an hour or two of thaw. When the cold comes back it freezes at the surface: a crust that shines.
        if !h.contains(where: { $0 > 0.05 }) { wet = 0 } else if warm > 0 || thaw > 0 { let k = 1 - exp(-s / 5400 * max(min(1.5, warm), thaw * 12)); wet += (1 - wet) * k; for i in crust.indices { crust[i] *= 1 - k } }
        else if wet > 0.001, T < 0 { let ice = wet * (1 - exp(-s / 7200 * min(2, -T / 3))); wet -= ice; for i in crust.indices where h[i] > 0.05 { crust[i] = min(1, crust[i] + ice) } }
        for i in h.indices where h[i] > 0 {
            let p = den[i]; var e = (a * (p > 150 ? exp(-0.046 * (p - 150)) : 1) + 0.5 * h[i] * 0.02 * p * 9.81 / (eta * exp(0.021 * p))) * s
            if warm > 0 || thaw > 0 { e += (max(0.15 * warm, thaw * 6) * 1e-4) * s }                                    // wet snow packs fast, up to a point
            squeeze(i, h[i] * min(0.06, e) * (warm > 0 || thaw > 0 ? 1 - smooth(300, 420, p) : 1)); bond[i] += (1 - bond[i]) * heal
            if warm > 0 || thaw > 0 { let place = 0.7 + 0.6 * Float(noise(Double(i) / 23, id &+ 77) * 0.5 + 0.5)
                let v = min(h[i], (dt * warm * 0.0092 * Bank.fresh / p + real * thaw * (0.35 + 0.05 * limit)) * place); melt += v * den[i] / Bank.fresh * 2; h[i] -= v; cut = true; bond[i] = min(bond[i], 0.75) }
            else if T < -4, h[i] < 0.5 { h[i] = max(0, h[i] - dt * 0.0006); cut = true }
        }
    }
    /// Lying snow creeps: an upright face does not keep, it leans, sinks and turns into a slope within half a minute, faster when it is wet.
    private func creep(_ dt: Float, _ T: Float) {
        let k = min(0.24, dt * (0.32 + 1.6 * wet + 0.5 * smooth(0, 2, T))); var moved = false
        for i in 1..<h.count { let y = top(i) - top(i - 1), a = abs(y) - 1.1; if a > 0, abs(base[i] - base[i - 1]) < 0.5, sink[i] < 0.1 { trade(y > 0 ? i : i - 1, y > 0 ? i - 1 : i, a * k); moved = true } }
        // Behind another window nobody sees it: there the snow runs out in a long slope, so that no wall comes to light when that window is moved away.
        for _ in 0..<3 { for i in 1..<h.count where !(open[i] && open[i - 1]) { let y = top(i) - top(i - 1), a = abs(y) - 0.6; if a > 0 { trade(y > 0 ? i : i - 1, y > 0 ? i - 1 : i, a * 0.24); moved = true } } }
        if moved { cut = true }
    }
    /// The weather has changed: remember where the surface was.
    func mark() {
        if let l = lines.last { var gain: Float = 0; for i in h.indices { gain += h[i] - l[i] }; if gain / Float(h.count) < 1.1 { return } } else if (h.max() ?? 0) < 1.5 { return }
        lines.append(h); if lines.count > 7 { let thin = (1..<lines.count).min { a, b in layer(a) < layer(b) }!; lines.remove(at: thin - 1) }
    }
    private func layer(_ k: Int) -> Float { var s: Float = 0; for i in h.indices { s += lines[k][i] - lines[k - 1][i] }; return s }

    /// How much of what this ledge can carry lies on it, on the whole.
    var load: Float { var s: Float = 0; for i in h.indices { s += h[i] * den[i] }; return s / Bank.fresh / Float(h.count) / (limit * 1.32) }
    /// How much a spot can carry. Wet snow holds less; a blow makes it let go sooner.
    func hold(_ T: Float) -> Float { limit * 1.32 * (1 - 0.30 * smooth(0, 2, T)) * (1 - min(id == Bank.dock ? 0.15 : 0.4, jolt)) }
    /// How much of its strength one spot has used up: 1 is all of it.
    func strain(_ i: Int, _ hold: Float) -> Float { h[i] * den[i] / Bank.fresh * (1 + lip[i] / 7) / (hold * Float(0.92 + 0.34 * noise(Double(i) / 21, id &+ 55))) }

    // MARK: motion
    /// One short step of the avalanche equations. Returns false when nothing moves.
    private func flow(_ e: Float, _ out: inout [Spill]) -> Bool {
        let n = h.count, load = max(0, gravity - pull.y), mu: Float = 1.15; var fast: Float = 0
        for i in 0..<n {
            let H = h[i]; if H < 0.06 { u[i] = 0; continue }; if glide[i] != 0 { u[i] = glide[i]; bond[i] *= 1 - e; fast = max(fast, abs(u[i])); continue }
            let L = i > 0 ? h[i - 1] : H * 0.2, R = i < n - 1 ? h[i + 1] : H * 0.2, slope = max(-2.4, min(2.4, (R - L) / 4)), drive = -pull.x - load * slope * (pull == .zero ? 0 : 1), hold = mu * load + 2600 / (H + 2) + load * min(1.6, stand(i) / (3 * H + 1))
            if abs(u[i]) < 6, abs(drive) < hold { u[i] = 0 } else { u[i] += drive * e; let f = hold * e; u[i] = abs(u[i]) <= f ? 0 : u[i] - (u[i] > 0 ? f : -f); let k = max(0, 1 - e * 9); bond[i] *= k; crust[i] *= k }
            if abs(u[i]) > 8 { broken[i] = 1 }; fast = max(fast, abs(u[i]))
        }
        if fast < 1 { return false }
        awake = max(awake, 0.25); cut = true
        var p = u[0]; for i in 1..<(n - 1) { let c = u[i]; if h[i] > 0.06 { u[i] += 0.32 * ((p + u[i + 1]) / 2 - c) }; p = c }       // snow sticks to its neighbours
        for i in 0..<n { m[i] = 0; q[i] = 0; md[i] = 0; mb[i] = 0; mc[i] = 0 }
        for i in 0..<n where h[i] > 0 {
            let x = Float(i) + max(-400, min(400, u[i] * e / 2)), a = Int(x.rounded(.down)), f = x - Float(a)
            for (j, w) in [(a, 1 - f), (a + 1, f)] where w > 0 { let g = h[i] * w
                if j >= 0, j < n { m[j] += g; q[j] += g * u[i]; md[j] += g * den[i]; mb[j] += g * bond[i]; mc[j] += g * crust[i]; continue }
                let s = j < 0 ? 0 : 1; over[s] += g * 2 * den[i] / Bank.fresh
                if over[s] > (slides.isEmpty ? .random(in: 10...46) : 1.5 + 30 * (1.1 - Bank.fine) * pow(rnd(0, 1), 2)) { out.append(Spill(x: s == 0 ? -2 : Float(n) * 2, area: over[s], vel: [u[i], 0] + vel)); over[s] = 0 } }
        }
        for i in 0..<n { h[i] = m[i]; if m[i] > 1e-6 { den[i] = md[i] / m[i]; bond[i] = mb[i] / m[i] }; crust[i] = m[i] < 0.05 ? 0 : mc[i] / m[i]; u[i] = m[i] > 0.02 ? q[i] / m[i] : 0 }
        if slides.isEmpty { slip += u[n / 2] * e }
        // What has just moved is rounded off; snow that kept still keeps its edges.
        for _ in 0..<3 { for i in 6..<(n - 7) where abs(u[i]) > 8 && abs(u[i + 1]) > 8 { let bend = h[i] + h[i + 1] - h[i - 5] - h[i + 6]; if bend > 3 { trade(i, i + 1, 0.24 * (h[i] - h[i + 1])) } else { trade(i, i + 1, 0.05 * (h[i] - h[i + 1])) } } }
        dirty = 0...(n - 1); return true
    }
    /// Move v points of snow from i to j (or back, when v is negative).
    @inline(__always) private func trade(_ i: Int, _ j: Int, _ v: Float) { if v > 0 { let g = min(v, h[i]); h[i] -= g; put(j, g, den[i], bond[i] * 0.5) } else if v < 0 { let g = min(-v, h[j]); h[j] -= g; put(i, g, den[j], bond[j] * 0.5) } }

    /// A gust leaves from its donor. Sample whole grains without storing
    /// fractions at the tip. Unsent snow stays here and mean erosion is unchanged.
    private func blowOff(_ source: Int, _ lifted: Float, _ weight: Float, _ speed: Float, _ out: inout [Spill]) {
        guard lifted > 0 else { return }
        let grain = min(h[source], max(lifted, rnd(0.5, 1.3) / weight))
        guard rnd(0, grain) <= lifted else { return }
        h[source] -= grain
        let velocity = V2(speed * 1.3 + vel.x, rnd(4, 40))
        out.append(Spill(x: Float(source * 2), area: grain * weight, vel: velocity, blown: true))
    }

    /// Wind lifts loose grains and carries them along in patches, the way a gust runs over a field: the surface moves in long low waves, and past the end the grains float off.
    /// Snow that has knitted together stays, and what is soaked or frozen stays in any wind. Behind another window there is none.
    /// What stands proud gives more, and a hollow lies out of the wind and fills; without that, level snow would pile itself up into a row of even waves.
    private func drift(_ dt: Float, _ wind: (Float) -> Float, _ out: inout [Spill]) {
        let n = h.count; run += Double(wind(Float(n)) * dt) * 0.55
        for x in stride(from: 0, to: n, by: 5) where h[x] >= 1.2 {
            let w = wind(Float(x) * 2) * Float(0.86 + 0.5 * noise((Double(x) * 2 - run) / 84, id &+ 17)), a = abs(w), least = (24 + 30 * bond[x]) * (1.14 - 0.3 * Bank.fine); if a < least { continue }
            var near: Float = 0; for k in [6, 12, 18, 24] { near += h[max(5, min(n - 6, x - k))] + h[max(5, min(n - 6, x + k))] }
            let s = w > 0 ? 1 : -1, before = x - 5 * s, lee = before >= 0 && before < n ? h[before] : 0, bare = min(1.5, max(0, 0.4 + (h[x] - lee) * 0.17 + (h[x] - near / 8) * 0.26)), much = pow((a - least) / 30, 1.5)
            let e = min(h[x] * 0.2, much / (1 + much / 7) * bare * dt * 0.9), j = x + s * Int.random(in: 4...16), end = s > 0 ? 1 : 0
            // A strong wind carries some of it off as a veil of powder close above the snow.
            let up = smooth(60, 150, a) * 0.26, shut = !open[end * (n - 1)]; var from = -1                        // from: a place in the open that has given some
            for offset in 0...4 where x + offset < n && open[x + offset] {
                let source = x + offset, target = j + offset
                let lifted = min(e, h[source]) * (1 - smooth(0.3, 0.8, max(wet, crust[source])))
                let escapes = !shut && !h.indices.contains(target)
                let weight = 2 * den[source] / Bank.fresh
                if escapes {
                    blowOff(source, lifted, weight, w, &out)
                    continue
                }
                h[source] -= lifted
                veil += lifted * up * weight
                if lifted * up > 0 { from = source }
                let carried = lifted * (1 - up)
                put(max(0, min(n - 1, target)), carried, den[source], 0.1)
            }
            cut = true; touch(min(x, j) - 2, max(x, j) + 6)
            if from >= 0, veil > .random(in: 0.2...0.9) { out.append(Spill(x: Float(from) * 2, area: veil, vel: [w * 0.7 + vel.x, rnd(6, 54)], blown: true)); veil = 0 }
        }
    }

    /// A face that is steeper than its snow can stand gives way at once. Knitted snow stands almost upright, broken snow lies at about 45 degrees.
    private func slump() {
        if beat % 8 == 0, dirty == nil { dirty = 0...(h.count - 1) }
        guard let r = dirty else { return }; dirty = nil; let n = h.count
        var lo = max(1, r.lowerBound), hi = min(n - 1, r.upperBound + 1); if lo > hi { return }
        // A ridge only a few points wide cannot stand, however well it has knitted together: nothing holds it from the side.
        func holds(_ i: Int) -> Float { let y = top(i) - 5, thin = (i < 3 || top(i - 3) < y) && (i > n - 4 || top(i + 3) < y); return thin ? 0 : stand(i) * (1 - min(1, broken[i] * 1.6)) }
        for _ in 0..<40 { var moved: Float = 0, a = n, b = 0
            for i in lo...hi { let y = top(i) - top(i - 1); if y > 1.6 { let d = min(h[i], (y - 1.6 - holds(i)) / 2); if d > 0 { trade(i, i - 1, d); moved = max(moved, d); a = min(a, i); b = max(b, i) } } }
            for i in stride(from: hi, through: lo, by: -1) { let y = top(i - 1) - top(i); if y > 1.6 { let d = min(h[i - 1], (y - 1.6 - holds(i - 1)) / 2); if d > 0 { trade(i - 1, i, d); moved = max(moved, d); a = min(a, i); b = max(b, i) } } }
            if moved < 0.04 { break }; cut = true; lo = max(1, a - 2); hi = min(n - 1, b + 2) }
        // One column alone is no ridge and no pit: grains without a neighbour roll into the next place. (An icon that shrinks leaves its shape behind in reverse.)
        for i in stride(from: max(1, r.lowerBound), to: min(n - 1, r.upperBound + 1), by: 1) { let y = top(i), a = y - top(i - 1), b = y - top(i + 1)
            if min(a, b) > 0.3 { let d = min(a, b) * 0.3; trade(i, i - 1, d); trade(i, i + 1, d); cut = true } else if max(a, b) < -0.3 { let d = max(a, b) * 0.3; trade(i, i - 1, d); trade(i, i + 1, d); cut = true } }
    }

    /// Take snow off some columns, down to `keep`. Returns it as fresh snow.
    func clear(_ part: Range<Int>, _ keep: (Int) -> Float) -> Float {
        var s: Float = 0; for i in part { let r = min(h[i], keep(i)); s += (h[i] - r) * den[i] / Bank.fresh * 2; if h[i] > r + 0.3 { crust[i] = 0; lip[i] = 0; u[i] = 0; bond[i] *= 0.6 }; h[i] = r; sink[i] = 0 }
        cut = true; return s
    }
}

extension Bank {
    /// Take the top of some columns, down to `keep`. Returns it as fresh snow.
    func clear(_ part: Range<Int>, keep: Float) -> Float { var s: Float = 0; for i in part where h[i] > keep { s += (h[i] - keep) * den[i] / Bank.fresh * 2; h[i] = keep; crust[i] = 0 }; return s }
    /// A small handful flies off: a shallow hollow, never one column alone, which would leave saw teeth. Returns it as fresh snow.
    func scoop(_ c: Int, _ deep: Float, _ w: Int) -> Float {
        var s: Float = 0; for i in max(0, c - w)...min(h.count - 1, c + w) { let t = Float(i - c) / Float(w + 1), g = min(h[i] * 0.8, deep * (1 - t * t) * (1 - t * t)); s += g * den[i] / Bank.fresh * 2; h[i] -= g; crust[i] *= max(0, 1 - g * 0.8) }
        cut = true; return s
    }
    /// A drop of water makes a small pit.
    func pit(_ c: Int) { for (d, w) in [(-1, 0.5), (0, 1), (1, 0.5)] as [(Int, Float)] { let i = c + d; if h.indices.contains(i) { squeeze(i, 0.7 * w) } } }
    /// Hours went by unseen.
    func sleep(fallen: Float, thaw: Float) {
        // Weather advances while asleep, but no pre-sleep impulse survives
        // to push the settled (or newly fallen) snow over the edge.
        level()
        jolt = 0
        for index in u.indices { u[index] = 0 }
        let n = h.count; for i in h.indices { h[i] = max(0, h[i] - thaw); if h[i] < 0.05 { crust[i] = 0 } }; if !h.contains(where: { $0 > 0.05 }) { wet = 0 }          // new snow does not inherit the water of snow that has gone
        if fallen > 0 {                                                               // hollows have filled more than crests, and no more has come than fell
            let share = h.indices.map { i -> Float in let near = (h[max(0, i - 12)] + h[max(0, i - 6)] + h[min(n - 1, i + 6)] + h[min(n - 1, i + 12)]) / 4; return max(0.3, 1 + (near - h[i]) / (fallen + 1)) * Float(0.85 + 0.15 * noise(Double(i) / 40, id &+ 5)) * shelter[i] }
            let k = fallen / max(0.01, share.reduce(0, +) / Float(n)); for i in h.indices { put(i, max(0, min(share[i] * k, limit * 0.92 - h[i])), 170, 0.8) } }
        lines = []; awake = max(awake, 0.1)
    }
}
