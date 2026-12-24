// Wintering in: a few houses and firs on every window, and a small town along the Dock, whatever the snow looks like, and also when there is none. They stand on the ledge; the snow lies on their roofs and buries their feet.
// village.metal draws them.
import simd

/// The same layout as in village.metal.
struct Home { var p = V2(), clip = V2(), size: Float = 2.6, kind: Float = 0, cap: Float = 0, lit: Float = 1, seed: Float = 0, far: Float = 0, up: Float = 0, alpha: Float = 1 }

/// One thing that stands on a ledge: how far along it, how much snow lies on it, how far it has come out of the ground, and how high the snow around it has lifted it.
struct Stand { enum Kind: Float { case cottage, church, fir, tree, lamp, town, hall, snowman }
    let kind: Kind, size: Float, seed: Float, far: Float, late: Float; var x: Float, cap: Float = 0, up: Float = 0, lift: Float = 0
    /// How far it reaches to the left and right, and how high, in points.
    var reach: (l: Float, r: Float, h: Float) { let s = abs(size), a: (Float, Float, Float) = kind == .town ? (2.8, 2.8, 14) : kind == .hall ? (6, 6, 19) : kind == .snowman ? (2.6, 2.6, 8) : kind == .cottage ? (6, 11.6, 11) : kind == .church ? (3.4, 11.6, 22) : kind == .lamp ? (3, 3, 14) : (4.4, 4.4, 12); return size < 0 ? (a.1 * s, a.0 * s, a.2 * s) : (a.0 * s, a.1 * s, a.2 * s) }
}

extension Scene {
    /// A hamlet to every seven hundred points or so, off the middle, no two alike.
    private func settle(_ d: Bank) -> [Stand] {
        let w = Float(d.rect.width), n = max(1, Int((w / 720).rounded())); if w < 230 { return [] }
        func r(_ k: Int) -> Float { Float(noise(Double(k) * 1.37 + 0.5, d.id &* 31 &+ 7) * 0.5 + 0.5) }                                  // the same window always has the same houses
        var all: [Stand] = [], first = true
        for v in 0..<n { let k = v * 40, flip: Float = r(k) < 0.5 ? -1 : 1, mid = n == 1 ? w * (r(k + 1) < 0.5 ? 0.31 + 0.07 * r(k + 2) : 0.69 - 0.07 * r(k + 2)) : w * (Float(v) + 0.32 + 0.36 * r(k + 2)) / Float(n), small = w < 420, church = !small && w > 560 && first && r(k + 3) < 0.6; if church { first = false }
            func add(_ kind: Stand.Kind, _ at: Float, _ size: Float, far: Float = 0, turn: Float = 1, _ i: Int) { all.append(Stand(kind: kind, size: size * (kind == .cottage || kind == .church ? flip * turn : 1), seed: r(k + 4 + i), far: far, late: abs(at) / 160 + 0.25 * r(k + 20 + i), x: mid + flip * (at + (r(k + 12 + i) - 0.5) * 5))) }
            // From the back to the front: pale firs, then the houses, then what stands before them.
            for (i, x) in ([-74, -34, 24, 72, 112] as [Float]).enumerated() where !small || i == 1 || i == 2 { add(.fir, x + (r(k + 30 + i) - 0.5) * 16, 1.25 + 0.55 * r(k + 34 + i), far: 0.62 + 0.2 * r(k + 33 + i), i) }
            if church { add(.church, 58, 1.62, 5) } else if !small { add(.cottage, 74, 2.05, turn: -1, 5) }
            // Now and then there is no house at all on a small window, only a clearing with a snowman; and on a larger one he may stand beside the house.
            if small, r(k + 28) < 0.45 { add(.fir, -30, 2.3 + 0.35 * r(k + 9), 6); add(.fir, -44, 1.7, far: 0.2, 7); add(.snowman, -6, 1.7, 9); add(.tree, 22, 2.4, 10); continue }; if !small, r(k + 28) < 0.5 { add(.snowman, 48, 1.55, 11) }
            add(.fir, -44, 2.35 + 0.35 * r(k + 9), 6); if !small { add(.fir, -60, 1.75, far: 0.18, 7); add(.fir, 104, 2.0 + 0.4 * r(k + 10), 8) }
            add(.cottage, -14, 2.55, 9); add(.tree, 34, 2.5, 10); if !small { add(.lamp, 22, 1.55, 11) } }
        return all.filter { $0.x - $0.reach.l > 20 && $0.x + $0.reach.r < w - 20 }
    }

    /// Along the Dock there are no hamlets but a small town: a street of narrow houses around the town hall, a clearing at the edge of the wood, and the last houses of the street farther on.
    private func street(_ d: Bank) -> [Stand] {
        let w = Float(d.rect.width), flip: Float = 1; if w < 100 { return [] }; var all: [Stand] = [], n = 0
        func r(_ k: Int) -> Float { Float(noise(Double(k) * 1.71 + 0.5, 4711) * 0.5 + 0.5) }
        func add(_ kind: Stand.Kind, _ x: Float, _ size: Float, far: Float = 0) { n += 1; all.append(Stand(kind: kind, size: size, seed: r(n * 3) * 0.97 + 0.013 * Float(n), far: far, late: Float(n) * 0.05 + 0.3 * r(n * 3 + 1), x: x * flip)) }
        /// Houses wall to wall from x on; returns where the row ends.
        func row(_ x: Float, _ count: Int) -> Float { var x = x; for _ in 0..<count { let s = 1.72 + 0.16 * r(n * 5 + 2); add(.town, x + 2.6 * s, s); x += 5.1 * s }; return x }
        if w < 260 {
            add(.cottage, w / 2 - 5, 1.9)
            if w >= 140 { add(.fir, w / 2 - 27, 1.6); add(.lamp, w / 2 + 24, 1.2) }
            return all
        }
        let a = w * 0.17, b = w * 0.545, c = w * 0.83, many = w > 620
        for (i, x) in ([-66, -48, 58, 74] as [Float]).enumerated() { add(.fir, a + x, 1.3 + 0.5 * r(60 + i), far: 0.55 + 0.25 * r(70 + i)) }
        _ = row(a - 10 - 3 * 9, 3); add(.hall, a + 11, 1.6); _ = row(a + 22, many ? 3 : 2); add(.lamp, a - 34, 1.35); add(.tree, a + (many ? 58 : 48), 2.15)
        for (i, x) in ([-40, -27, -12, 6, 30, 45] as [Float]).enumerated() { let far: Float = i % 2 == 0 ? 0.62 : 0.12; add(.fir, b + x + (r(80 + i) - 0.5) * 6, 1.35 + 0.9 * (1 - far) + 0.4 * r(90 + i), far: far) }; add(.snowman, b + 18, 1.6)
        if many { add(.fir, c - 24, 1.5, far: 0.6); add(.fir, c + 34, 1.7, far: 0.5); let e = row(c - 14, 2); add(.cottage, e + 11, 1.75); add(.lamp, c - 19, 1.35) }
        // The centre of a long Dock used to show nothing but firs between the two streets.
        if many { add(.cottage, b - 57, 2.1) }
        return all.filter { $0.x - $0.reach.l > 24 && $0.x + $0.reach.r < w - 24 } }

    /// They come out of the ground one after the other and go back into it when they are switched off. Snow gathers on them as it does everywhere, melts, and falls off when the window is shaken.
    func dwell(_ dt: Float, _ l: Shelf) {
        let d = l.d; if d.stands == nil { if !pref.village { return }; d.stands = d.id == Bank.dock ? street(d) : settle(d) }
        guard var all = d.stands else { return }; let room = Trim.shared.taken(d.id), jerk = length(d.pull), time = min(12, hurry), falls = falling && sky.R > 0.03
        for i in all.indices { var s = all[i]; let c = d.column(s.x), depth = d.h[c]
            let w = s.reach, here = pref.village && !room.contains { $0.overlaps((s.x - w.l)...(s.x + w.r)) }
            s.up = here ? min(1, s.up + dt * (calmed ? 9 : s.up == 0 && rnd(0, 1) > dt * 4 / (0.3 + s.late * 4) ? 0 : 1.1)) : max(0, s.up - dt * 1.6)
            let want = pref.look.craft == 2 ? depth : max(0, depth - 3.5) * 0.9; s.lift += (want - s.lift) * min(1, dt * 1.4)                 // deep snow lifts them a little, so that their windows stay above it; in clear snow one would see their feet
            if falls { s.cap = min(1, s.cap + dt * hurry * sky.R * 0.0011) }; if Scene.piling { s.cap = min(1, s.cap + dt * 0.16) }
            if sky.T > 0.3 { s.cap = max(0, s.cap - dt * time * 0.0022 * sky.T) }; if !pref.snowing { s.cap = max(0, s.cap - dt * 0.03) }
            if jerk > 900, s.cap > 0.12, rnd(0, 1) < dt * jerk / 260 { let t = s.cap * rnd(0.3, 0.7), wide = s.reach; s.cap -= t                    // a jerk throws it off the roof
                for _ in 0..<Int(5 + 26 * t) { puff([l.o.x + s.x + rnd(-wide.l, wide.r) * 0.8, l.o.y - s.lift - wide.h * rnd(0.3, 0.75)], d.vel * 0.5 + [rnd(-24, 24), -rnd(0, 40)], rnd(0.6, 1.3), area: 0) } }
            all[i] = s }
        d.stands = !pref.village && all.allSatisfy { $0.up <= 0 } ? nil : all
    }

    func drawHomes(_ ledges: [Shelf]) -> [Home] {
        var out: [Home] = []; let t = now, grid: Float = pref.look == .pixel ? 3 : 0                             // pixels keep to the grid of the snow, and houses made of them must be a little larger
        func snap(_ v: Float) -> Float { grid > 0 ? (v / grid).rounded() * grid : v }
        for l in ledges { guard let all = l.d.stands, !all.isEmpty else { continue }; let seen = l.d.seen, n = seen.count
            for s in all where s.up > 0 { let r = s.reach; var clip = V2(-1e6, 1e6), c = l.d.column(s.x); if c >= n { continue }
                // Only as far as no other window lies in front.
                if seen[c] <= 0.5 { let a = max(0, c - Int(r.l / 2)), b = min(n - 1, c + Int(r.r / 2)); guard let k = (a...b).first(where: { seen[$0] > 0.5 }) else { continue }; c = k }
                var k = c; let a = max(0, c - 60), b = min(n - 1, c + 60); while k > a, seen[k - 1] > 0.5 { k -= 1 }; if k > a { clip.x = l.o.x + (Float(k) - (seen[k] - 0.5)) * 2 }
                k = c; while k < b, seen[k + 1] > 0.5 { k += 1 }; if k < b { clip.y = l.o.x + (Float(k) + (seen[k] - 0.5)) * 2 }
                let on = Float(noise(t / 140 + Double(s.seed) * 90, 71) * 0.5 + 0.5), e = 1 - pow(1 - s.up, 3), lit = s.kind == .lamp ? 0.92 + 0.08 * Float(noise(t * 1.7, 72)) : s.kind == .tree ? Float((t / 60).truncatingRemainder(dividingBy: 1)) : smooth(0.10, 0.2, on)
                out.append(Home(p: [l.at == nil ? l.o.x + snap(s.x) : l.x(l.d.column(s.x)), l.o.y - snap(s.lift)], clip: clip, size: s.size * (grid > 0 ? 1.4 : 1), kind: s.kind.rawValue, cap: s.cap, lit: lit, seed: s.seed, far: s.far, up: e, alpha: 1)) } }
        return out
    }
}
