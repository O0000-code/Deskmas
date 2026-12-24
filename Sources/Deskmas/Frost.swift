// Hoar frost: feathers of ice with side branches at 60 degrees, which is the angle of the ice crystal. It grows when the sky is clear and the air cold.
import QuartzCore
import simd

struct Feather { var x: Float, tall: Float, len: Float = 0, foot: Float = 0, stems: [Stem] = [] }                    // foot: how high the snow stood where it began
struct Shard { var p = V2(), v = V2(), a: Float = 0, w: Float = 0, stems: [Stem] = [], tall: Float = 5, skip = 0 }

extension Scene {
    private func sow(_ d: Bank) -> [Feather] {
        var a: [Feather] = [], x: Float = 5, k = 0; let w = Float(d.rect.width)
        while x < w - 5 {
            func r(_ s: Int) -> Float { Float(noise(Double(k) * 1.37 + 0.5, d.id &+ s) + 1) / 2 }
            let stand = 0.45 + 0.55 * Float(noise(Double(x) / 74, d.id &+ 26) + 1), tall = 2.6 + 25 * pow(r(20), 2.2) * min(1.15, stand),        // thickets and clearings
                 lean = (r(21) - 0.5) * 1.4 + Float(noise(Double(x) / 60, d.id &+ 22)) * 0.5, up = V2(sin(lean), -cos(lean))
            var s = [Stem(a: .zero, b: up * tall, w: 0.42 + tall * 0.014, alpha: 0.95)], y: Float = 1.6, side: Float = r(23) > 0.5 ? 1 : -1
            while y < tall * 0.92 {
                let l = (tall - y) * 0.44 * (0.6 + 0.8 * r(24 + Int(y))), t = lean + side * .pi / 3, q = up * y, b = V2(sin(t), -cos(t))
                if l > 0.7 { s.append(Stem(a: q, b: q + b * l, w: 0.34, alpha: 0.8, rank: 1))
                    if l > 3.4 { for m in stride(from: Float(1.4), to: l * 0.85, by: 1.5) { let c = q + b * m; s.append(Stem(a: c, b: c + up * (l - m) * 0.42, w: 0.26, alpha: 0.62, rank: 2)) } } }
                side = -side; y += 0.95 }
            a.append(Feather(x: x, tall: tall, stems: s)); x += 1.5 + 4 * r(25); k += 1
        }
        return a
    }

    /// The tall ones take the vapour from their neighbours, so a few win (that is why frost looks like a forest and not like a lawn).
    func grow(_ d: Bank, _ dt: Float) {
        let cold = sky.clear * smooth(-2.5, -6, sky.T), warm = pref.snowing ? max(0, sky.T - 0.2) : 0
        if frost[d.id] == nil { if cold < 0.05 { return }; frost[d.id] = sow(d) }
        var f = frost[d.id]!; let tip = f.map(\.len), off = !pref.snowing; var left = false
        for i in f.indices {
            let c = d.column(f[i].x), snow = d.h[c]; f[i].foot = f[i].len < 0.05 ? snow : min(f[i].foot, snow)
            if off || warm > 0 { f[i].len = max(0, f[i].len - dt * (off ? 0.5 + f[i].tall * 0.06 : warm * hurry * (0.012 + f[i].tall * 0.0014))) }
            else if cold > 0 { let goal = f[i].tall * (snow > 2 ? 0.42 : 1)
                if goal > f[i].len { var shade: Float = 0; for j in max(0, i - 3)...min(f.count - 1, i + 3) where j != i { shade += max(0, tip[j] - f[i].len) / (1 + abs(f[j].x - f[i].x)) }
                    f[i].len += min(goal - f[i].len, dt * 0.12 * max(1, hurry) * cold * (0.5 + f[i].len * 0.10) / (1 + shade * 0.45)) } }
            else { f[i].len = max(0, f[i].len - dt * hurry * 0.004) }                                             // under cloud it slowly goes back into the air
            if snow > f[i].foot + f[i].len { f[i].len = 0 }                                                         // snowed under
            if f[i].len > 0.05 { left = true }
        }
        frost[d.id] = left || cold > 0.05 ? f : nil
    }

    /// The ledge got longer or shorter: feathers stay where they stand, those beyond the end snap, bare parts start to grow.
    func refit(_ d: Bank) {
        guard let had = frost[d.id] else { return }
        let dx = d.shifted, w = Float(d.rect.width), o = place(d); var keep: [Feather] = []
        for var f in had { f.x += dx; if f.x > 4, f.x < w - 4 { keep.append(f) } else if f.len > 1.4 { shed(f, o + [f.x, 4], .zero, d.id) } }
        let a = keep.first?.x ?? w, b = keep.last?.x ?? w
        frost[d.id] = (sow(d).filter { $0.x < a - 2 || $0.x > b + 2 } + keep).sorted { $0.x < $1.x }
    }

    /// Frost is brittle: it snaps off at the foot and tumbles down as whole feathers.
    func snap(_ l: Shelf, _ v: V2, _ share: Float, _ part: ClosedRange<Float>? = nil) {
        guard var f = frost[l.d.id] else { return }
        for i in f.indices where f[i].len > 1.4 && part?.contains(f[i].x) != false && rnd(0, 1) < share * (0.35 + f[i].len / 12) { let c = l.d.column(f[i].x); if l.d.seen[c] > 0.5 { shed(f[i], [l.x(c), l.o.y - l.d.base[c] - f[i].foot + sag(l.d, f[i].x)], v, l.d.id) }; f[i].len = 0 }
        frost[l.d.id] = f
    }
    /// The longest feather gets too heavy for its foot.
    func tooLong(_ l: Shelf) -> Bool {
        guard var f = frost[l.d.id], let i = f.indices.max(by: { f[$0].len < f[$1].len }), f[i].len > 14 else { return false }; let c = l.d.column(f[i].x); guard l.d.seen[c] > 0.5 else { return false }
        shed(f[i], [l.x(c), l.o.y - l.d.base[c] - f[i].foot], .zero, l.d.id); f[i].len = 0; frost[l.d.id] = f; return true
    }
    private func shed(_ f: Feather, _ p: V2, _ v: V2, _ id: Int) {
        if f.len < 4.5 || shards.count > 700 { for _ in 0..<Int.random(in: 1...3) { puff(p + [rnd(-3, 3), rnd(-4, 0)], v + [rnd(-30, 30), rnd(-50, 30)], rnd(0.2, 1), area: 0) }; return }        // stubble only makes glittering dust
        let k = f.len / max(1, f.tall)
        shards.append(Shard(p: p, v: v + [rnd(-34, 34), rnd(-46, 0)], w: rnd(-7, 7), stems: f.stems.filter { length($0.a) <= f.tall * k }.map { Stem(a: $0.a * k, b: $0.b * k, w: $0.w, alpha: $0.alpha, rank: $0.rank) }, tall: f.len, skip: id))
    }

    func shatter(_ dt: Float, _ ledges: [Shelf]) {
        for i in shards.indices {
            var g = shards[i]; let y0 = g.p.y, rel = g.v - air.wind(g.p), V = length(rel), end = 250 + 14 * g.tall
            g.v = g.v - rel + rel / (1 + dt * gravity * V / (end * end)) + V2(0, gravity * dt); g.p += g.v * dt; g.a += g.w * dt; g.w += rnd(-30, 30) * dt
            if g.p.y > H + 30 { g.tall = 0 } else { for l in ledges where l.d.id != g.skip { guard let s = l.top(g.p.x), y0 <= s.y + 1, g.p.y > s.y else { continue }
                for _ in 0..<Int(2 + g.tall / 2) { puff([g.p.x, s.y], [rnd(-90, 90), -rnd(10, 130)], 0.5, area: 0) }; g.tall = 0; break } }
            shards[i] = g
        }
        shards.removeAll { $0.tall <= 0 }
    }

    func drawFrost(_ ledges: [Shelf], loose: Bool = true) -> [Stem] {
        var out: [Stem] = []; let t = Float(now.truncatingRemainder(dividingBy: 4096)), few: Float = pref.look.style == 5 ? 9 : 1.5, coarse = pref.look == .pixel        // the flat ways of drawing leave the finest twigs away, and pixels have room for only a few
        func shown(_ s: Stem) -> Bool { s.rank < few && (!coarse || s.rank < 0.5 || Int(length(s.a) / 0.95) % 7 < 2 && length(s.b - s.a) > 2.5) }
        for l in ledges { guard let f = frost[l.d.id] else { continue }; let sh = length(l.d.pull)
            for (n, i) in f.enumerated() where i.len > 0.5 {
                let c = l.d.column(i.x), clear = min(1, max(0, l.d.seen[c])); if clear < 0.02 { continue }
                let k = i.len / i.tall, p = V2(l.x(c), l.o.y - l.d.base[c] - i.foot + sag(l.d, i.x)), z = min(1, 0.55 + 0.45 * k), e = min(1, k * 1.15)
                let glint = pow(max(0, sin(i.x * 0.23 + l.o.x * 0.055 + l.o.y * 0.03 + Float(n) * 2.4)), 26)               // facets flash one after another as the window moves
                let sway = min(0.10, sh / 26000) * sin(t * 34 + i.x)                                                     // stiff: it only trembles
                for s in i.stems where shown(s) && length(s.a) <= i.tall * k && l.d.seen[l.d.column(i.x + s.b.x)] > 0.5 { let b = (s.a + (s.b - s.a) * e) * z
                    out.append(Stem(a: p + turned(s.a * z, sway), b: p + turned(b, sway), w: s.w * (1 + glint * 0.8), alpha: min(1, s.alpha * (0.86 + glint)) * clear, rank: s.rank)) } } }
        if loose { for g in shards { for s in g.stems where shown(s) { out.append(Stem(a: g.p + turned(s.a, g.a), b: g.p + turned(s.b, g.a), w: s.w, alpha: s.alpha, rank: s.rank)) } } }
        return out
    }
}
