// Melt water. It runs off the snow, gathers at a few low places under the window and drips; when the cold comes back it freezes there into icicles.
import simd

/// A place under a window where water gathers.
struct Drip { var x: Float, size: Float, water: Float = 0, ice: Float = 0, swell: Float = 0, wait: Float = 0, shut = false, hid = false }          // shut: a window or the Dock is in the way; hid: it will be when the picture is seen
/// A drop on its way down, and an icicle that has broken off: in the air, or standing in the snow it fell into.
struct Drop { var p: V2, v = V2() }
struct Icicle { var p: V2, v: V2, a: Float, w: Float, len: Float, bank: Int? = nil, x: Float = 0, sunk: Float = 0 }

extension Scene {
    static let dropful: Float = 14                                      // fresh snow in one drop, as area

    func sites(_ d: Bank) -> [Drip] {
        var a: [Drip] = [], x: Float = 30, k = 0; let w = Float(d.rect.width)
        while x < w - 30 { let r = { (s: Int) in Float(noise(Double(k) * 1.31 + 0.4, d.id &+ s) + 1) / 2 }; a.append(Drip(x: x + r(41) * 34, size: 0.35 + 0.65 * r(42))); x += 40 + 120 * r(43); k += 1 }
        return a.filter { $0.x < w - 28 }
    }

    /// Water comes in from the snow above, freezes or falls.
    func drip(_ dt: Float, _ l: Shelf) {
        let d = l.d; if d.id == Bank.dock { d.melt = 0; return }                          // the Dock hangs just above the edge of the screen: its water is gone at once
        if d.melt > 0 || tanks[d.id] != nil, eaves[d.id] == nil { let s = sites(d); if !s.isEmpty { eaves[d.id] = s } }
        guard var e = eaves[d.id], !e.isEmpty else { d.melt = 0; tanks[d.id] = nil; return }
        let fresh = d.melt > 0; var tank = min(900, (tanks[d.id] ?? 0) + d.melt * 0.35); d.melt = 0                  // the rest dries on the way: back to the sky
        let out = tank * (!pref.snowing && tank < 3 ? 1 : min(1, dt * hurry / (pref.snowing ? 260 : 4))); tank -= out; tanks[d.id] = tank < (pref.snowing ? 1e-4 : 0.02) ? nil : tank                                    // it takes a while to seep through the snow
        let all = e.reduce(0) { $0 + $1.size }, y = l.o.y + Float(d.rect.height), frozen = pref.snowing ? max(0, -sky.T - 0.4) : 0, mild = max(pref.snowing ? 0 : 4, sky.T); var busy = tank > 0.02 || fresh
        for i in e.indices {
            e[i].water += out * e[i].size / all; e[i].wait -= dt
            if tank < 0.1, !fresh, e[i].ice <= 0 { e[i].water = max(0, e[i].water - dt * hurry * (pref.snowing ? 0.03 : 2.5)) }                    // the last of it dries
            if frozen > 0 { let room = max(0, 13 * (0.45 + 0.55 * e[i].size) - e[i].ice), g = min(e[i].water, dt * hurry * frozen * 0.16, room / 0.14); e[i].water -= g; e[i].ice += g * 0.14 }
            if mild > 0.2, e[i].ice > 0 { let g = min(e[i].ice, dt * (pref.snowing ? hurry * mild * 0.013 : 0.4)); e[i].ice -= g; e[i].water += g / 0.14 }
            e[i].swell += (min(1, e[i].water / Scene.dropful) - e[i].swell) * min(1, dt * 6)
            if e[i].water >= Scene.dropful, e[i].wait <= 0 { e[i].water = min(e[i].water - Scene.dropful, Scene.dropful * 3); e[i].wait = rnd(0.5, 0.9); e[i].swell = 0; if !e[i].shut, drops.count < 200 { drops.append(Drop(p: [l.o.x + e[i].x, y + e[i].ice + 2])) } }
            // A long icicle comes off now and then when it thaws.
            if mild > 0.6, e[i].ice > 6, !calmed, now - Scene.lastIce > 20 / Double(hurry), !(typing && d.id == ahead), rnd(0, 1) < dt * hurry * 0.004 { Scene.lastIce = now; snapOff(&e[i], l, .zero) }
            if e[i].water > 0.05 || e[i].ice > 0.05 { busy = true }
        }
        eaves[d.id] = busy ? e : nil
    }
    func snapOff(_ s: inout Drip, _ l: Shelf, _ v: V2) {
        if !s.shut { icicles.append(Icicle(p: [l.o.x + s.x, l.o.y + Float(l.d.rect.height)], v: v, a: 0, w: rnd(-0.5, 0.5) + v.x * 0.002, len: s.ice)) }; s.ice = 0
    }
    /// A jerk of the window, or a touch, breaks icicles.
    func rattle(_ l: Shelf, _ m: V2, _ touching: Bool) {
        guard var e = eaves[l.d.id] else { return }; let y = l.o.y + Float(l.d.rect.height), j = length(l.d.pull); var changed = false
        for i in e.indices where e[i].ice > 2.5 {
            if j > 3600, rnd(0, 1) < (j - 3600) / 50_000 { snapOff(&e[i], l, l.d.vel); changed = true }
            else if touching, !e[i].shut, abs(m.x - l.o.x - e[i].x) < 5, m.y > y - 1, m.y < y + e[i].ice + 3 { snapOff(&e[i], l, [max(-160, min(160, handV.x * 0.15)), 0]); changed = true } }
        if changed { eaves[l.d.id] = e }
    }

    func rain(_ dt: Float, _ ledges: [Shelf]) {
        drops.removeAll { d in
            var g = d; let y0 = g.p.y; g.v.y = min(560, g.v.y + gravity * dt); g.v.x += (air.wind(g.p).x * 0.5 - g.v.x) * min(1, dt * 2); g.p += g.v * dt
            if g.p.y > H + 8 + rim { return true }
            for l in ledges { guard let s = l.top(g.p.x), y0 <= s.y + 1, g.p.y > s.y else { continue }
                sound(.drip, g.p.x, l.d.h[s.column] > 0.8 ? rnd(0.12, 0.3) : rnd(0.3, 0.6))
                if l.d.h[s.column] > 0.8 { l.d.pit(s.column); if rnd(0, 1) < 0.5 { puff([g.p.x, s.y], [rnd(-30, 30), -rnd(30, 70)], 0.4, area: 0) } } else { for _ in 0..<3 { splash([g.p.x, s.y - 1]) } }
                return true }
            return false }
        for i in drops.indices { var g = drops[i]; g.v.y = min(560, g.v.y + gravity * dt); g.v.x += (air.wind(g.p).x * 0.5 - g.v.x) * min(1, dt * 2); g.p += g.v * dt; drops[i] = g }
        var next: [Icicle] = []
        for var c in icicles {
            if let b = c.bank { guard let l = ledges.first(where: { $0.d.id == b }) else { continue }                    // it stands in the snow and thaws there
                let k = min(l.d.h.count - 1, Int(c.x / 2)); c.len -= dt * hurry * (0.004 + max(pref.snowing ? 0 : 6, sky.T) * 0.03); if c.len < 1.5 || l.d.h[k] < 2 || abs(l.d.u[k]) > 20 { continue }
                c.p = [l.x(k), l.o.y - l.d.base[k] - l.d.h[k] + c.sunk]; next.append(c); continue }
            let y0 = c.p.y + c.len; c.v.y = min(620, c.v.y + gravity * dt); c.p += c.v * dt; c.a += c.w * dt; let tip = c.p + turned([0, c.len], c.a)
            if c.p.y > H + 20 + rim { continue }
            if let (l, s) = ledges.lazy.compactMap({ l in l.top(tip.x).map { (l, $0) } }).first(where: { y0 <= $0.1.y + 2 && tip.y > $0.1.y }) {
                let deep = l.d.h[s.column]
                sound(.icicle, tip.x, smooth(2, 26, c.len) * (deep > 6 ? 0.45 : 1))
                if deep > 6 { c.bank = l.d.id; c.x = Float(s.column) * 2; c.sunk = -c.len * 0.55; c.a += rnd(-0.16, 0.16); l.d.hit(c.x, 1, [0, 300], 5); next.append(c); for _ in 0..<3 { puff([tip.x, s.y], [rnd(-40, 40), -rnd(40, 90)], 0.6, area: 0.4) } }
                else { for _ in 0..<Int(3 + c.len / 2) { splash([tip.x + rnd(-2, 2), s.y - 2], ice: true) } }
                continue }
            next.append(c)
        }
        icicles = next
    }
    private func splash(_ p: V2, ice: Bool = false) {
        add(Dust(p: p, v: [rnd(-60, 60), -rnd(40, 120)], size: ice ? rnd(0.5, 1) : 0.5, fall: 420, tau: 0.5, life: ice ? 0.9 : 0.32, tone: ice ? 1 : 0.62, area: 0)) }

    func drawEaves(_ ledges: [Shelf]) -> (cones: [Cone], drops: [Spot]) {
        var c: [Cone] = [], s: [Spot] = []
        for l in ledges { guard let e = water(under: l.d) else { continue }; let y = l.o.y + Float(l.d.rect.height) - 0.5, sway = max(-0.12, min(0.12, -l.d.pull.x / 60_000))
            for i in e where !i.hid { let p = V2(l.o.x + i.x, y); if i.ice > 0.6 { c.append(Cone(p: p, d: turned([0, i.ice], sway), w: 0.55 + 0.40 * pow(i.ice, 0.75) * (0.75 + 0.25 * i.size), seed: i.x)) }
                if i.swell > 0.12 { let r = 0.6 + 1.1 * i.swell; s.append(Spot(p: p + turned([0, i.ice + r * 0.7], sway), half: [r * 0.86, r], alpha: min(1, i.swell * 2), tile: -2)) } } }
        for i in icicles { let root = i.p + (i.bank.flatMap { banks[$0] }.map(ahead) ?? .zero); c.append(Cone(p: root, d: turned([0, i.len], i.a), w: 0.55 + 0.40 * pow(i.len, 0.75), seed: i.len, hide: i.bank == nil ? 1 : 0.55)) }
        for g in drops { s.append(Spot(p: g.p, e: g.v * 0.0045, half: [1.15, 1.5], tile: -2)) }
        return (c, s)
    }
}
