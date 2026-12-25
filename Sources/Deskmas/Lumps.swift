// Snow that has lost its hold: lumps that crack and burst, and the powder they leave.
import simd

/// One immutable copy of the geometry, shared by the pieces of a closing window.
/// Only the grains carry mass. The surface travels with them until they come apart.
private final class SnowSurface {
    let ledge: Ledge, columns: [Column], lines: [SIMD4<Float>]
    // The upper part of just the columns that have lost contact. It uses the
    // same material seed, screen origin and layers as the attached bank.
    init?(_ shelf: Shelf, detached: [DockContact.Break]) {
        var p = Drawing()
        shelf.draw(into: &p, strata: true)
        guard let ledge = p.banks.first else { return nil }
        self.ledge = ledge
        for j in p.columns.indices {
            let x = shelf.o.x + Float(j)*2
            let (i,f) = shelf.sample(x)
            let a = detached[i].depth * shelf.thicknessScale(i)
            let b = detached[i+1].depth * shelf.thicknessScale(i+1)
            var c = p.columns[j]
            let keep = max(0, c.a.x - (a + f * (b-a)))
            c.a.x -= keep; c.a.w += keep + detached[i].offset*(1-f) + detached[i+1].offset*f; c.a.y = 0
            p.columns[j] = c
            for q in 2*j...2*j+1 { p.lines[q] = simd_max(.zero, p.lines[q] - keep) }
        }
        columns = p.columns; lines = p.lines
    }
    init?(_ shelf: Shelf) {
        var p = Drawing()
        shelf.draw(into: &p, strata: true)
        guard let ledge = p.banks.first else { return nil }
        self.ledge = ledge; columns = p.columns; lines = p.lines
    }
}

private struct Slice {
    let surface: SnowSurface, span: V2, pivot: V2, lifetime: Float
    var age: Float = 0
    var scattered: Float { smooth(0.035, lifetime, age) }
}

struct Grain { var o: V2, r: Float, tone: Float }
struct Lump { var p = V2(), v = V2(), a: Float = 0, w: Float = 0, grains: [Grain] = [], load: Float = 1, crack: Float = 1, skip = 0, r: Float = 6, wait: Float = 0, loose: Float = 0            // loose: how fast powder still comes off it
    fileprivate var slice: Slice?
    /// Move the grains so that the lump turns about its middle; returns where the middle was.
    mutating func centre() -> V2 { var c = V2(); for g in grains { c += g.o }; c /= Float(max(1, grains.count)); for i in grains.indices { grains[i].o -= c }; r = grains.map { length($0.o) + $0.r }.max() ?? 0; return c }
}
struct Dust { var p = V2(), v = V2(), size: Float = 1, fall: Float = 90, tau: Float = 0.12, life: Float = 1, tone: Float = 1, area: Float = 0, haze = false }            // haze: grains too small to be seen one by one, as a faint soft patch

extension Scene {
    /// The bank, or a part of it, loses its hold and comes apart into lumps that keep the speed they had. Snow that has knitted together breaks into larger pieces.
    /// A weak jolt takes the loose top here and there, and a part ends in a slope: what stays behind never has an upright cut.
    func release(_ l: Shelf, _ v: V2, share: Float = 1, late: Float = 0, part: Range<Int>? = nil, leave: Float = 0, back: Bool = false, closing: Bool = false) {
        let surface = closing ? SnowSurface(l) : nil
        if share > 0.3 { let i = (part ?? 0..<l.d.h.count), m = l.d.h[i].reduce(0, +) * 2; sound(m > 900 && part == nil ? .thump : .slide, l.x((i.lowerBound + i.upperBound) / 2), smooth(60, 3600, m) * min(1, share)) }
        let d = l.d, n = d.h.count, all = part ?? 0..<n; d.awake = max(d.awake, part == nil ? 1 : 0.1); if part == nil { snap(l, v, share) }
        let salt = Double.random(in: 0...900), rim = Float(min(9, all.count / 4)), h = d.h, sink = closing ? d.sink : []
        func gone(_ i: Int) -> Float { part != nil ? smooth(-1, rim, min(Float(i - all.lowerBound), Float(all.upperBound - 1 - i))) : share >= 1 ? 1 : smooth(0.62, 0.05, 0.5 + 0.5 * Float(noise(Double(i) / 26 + salt, 3) + 0.4 * noise(Double(i) / 9 + salt, 4)) + 0.62 - 1.24 * share) }
        let keep = all.map { i in max(h[i] * (1 - gone(i)), min(h[i], leave * Float(1 + 0.5 * noise(Double(i) / 3.7, d.id &+ 91)))) }
        let from = rnd(Float(all.lowerBound), Float(all.upperBound)), run = length(v) > 300 ? Float.infinity : 1300, r0: Float = 1.75, size = 1.35 - pref.feel.fine      // it starts somewhere and runs along the bank
        var i = all.lowerBound
        while i < all.upperBound {
            var k = min(all.upperBound - i, Int(4 + (9 + 24 * d.bond[i]) * size * pow(rnd(0, 1), 2.0)))
            if closing, let edge = (i..<(i + k)).first(where: { d.open[$0] != d.open[i] }) { k = edge - i }
            defer { i += k }
            let p = i..<(i + k), o = i - all.lowerBound, a = l.x(i), b = l.x(i + k - 1) + 2, top = (0..<k).map { h[i + $0] - keep[o + $0] }.max()!; guard top > (closing ? 0.15 : 0.7) else { continue }
            let foot = d.base[p].max()!, there = d.clear(p) { keep[$0 - all.lowerBound] }, high = h[p].max()!
            if d.open[p].count(where: { $0 }) * 2 > k {                                                   // what lies behind another window just goes
                var L = Lump(); L.skip = back ? 0 : d.id
                if !closing { L.wait = late + abs(Float(i) - from) / run + rnd(0, run.isInfinite ? 0.02 : 0.09) }
                var y: Float = 0, row = 0
                while y < high {
                    var x = a + (row % 2 == 0 ? 0 : r0 * 0.8)
                    while x < b { let c = max(0, min(k - 1, Int((x - a) / max(1, b - a) * Float(k)))), H = h[i + c], ragged = Float(noise(Double(i) * 3.1 + Double(y) / 2.6, 5)) * 5
                        if y < H, y >= keep[o + c] - 0.6, min(x - a, b - x) > ragged - 1, rnd(0, 1) > 0.05 {
                            let base = l.o.y - foot + (closing ? sink[i + c] : 0)
                            let point = V2(x + rnd(-1.1, 1.1), base - y - r0 * 0.6 + rnd(-0.7, 0.7))
                            let radius = r0 * rnd(0.62, 1.5)
                            L.grains.append(Grain(o: point, r: closing ? min(radius, max(0.35, H * 0.5)) : radius, tone: min(1, 0.42 + 0.62 * y / max(3, H))))
                        }
                        x += r0 * 1.62 }
                    y += r0 * 1.45; row += 1 }
                if surface != nil, L.grains.isEmpty {
                    L.grains.append(Grain(o: [(a + b) / 2, l.o.y - foot - high / 2], r: min(r0, (there / 2.4).squareRoot()), tone: 0.7))
                }
                if L.grains.isEmpty { crumble([(a + b) / 2, l.o.y - foot - 1], there, v, d.id) }
                else {
                    L.load = there / L.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 }
                    launch(&L, .zero, v, surface: surface, span: [a - l.o.x, b - l.o.x])
                }
            }
        }
    }
    private func launch(_ L: inout Lump, _ o: V2, _ v: V2, surface: SnowSurface? = nil, span: V2 = .zero, lifetime: Float? = nil) {
        guard !L.grains.isEmpty else { return }
        L.p = o + L.centre(); L.w = rnd(-3.2, 3.2); L.crack = rnd(0.04, 0.55); L.loose = pref.feel.fine * 9
        if let surface {
            // Let some pieces lead by a fraction of a frame, without leaving any of them suspended.
            L.v = v + [rnd(-8, 8), rnd(-10, 30)]
            L.slice = Slice(surface: surface, span: span, pivot: L.p - surface.ledge.origin, lifetime: lifetime ?? rnd(0.12, 0.18))
        } else { L.v = v + [rnd(-14, 14), rnd(-16, 6)] }
        if lumps.count < 400 { lumps.append(L) } else { for g in L.grains { puff(L.p + g.o, L.v, g.r, area: g.r * g.r * 2.4 * L.load) } }
    }
    /// A given amount of snow falls from one place: part of it as powder, the rest as a small lump. `size`: how wide and tall it was where it hung.
    func crumble(_ p: V2, _ area: Float, _ v: V2, _ id: Int, late: Float = 0, size: V2 = V2(), attached: Bool = false) {
        let fine = area < 7 ? area : area * min(1, pref.feel.fine * rnd(0.6, 1.2)), area = area - fine, half = size / 2, one = max(1, fine / 70); var left = fine
        while left > 0.01 {
            let amount = min(left, rnd(0.6, 2.2) * one)
            left -= amount
            let offset = attached ? V2.zero : V2(
                rnd(-6, 6) * rnd(0, 1) + rnd(-1, 1) * half.x,
                -rnd(0, 5) + rnd(-1, 1) * half.y
            )
            puff(p + offset, v + [rnd(-12, 12), rnd(-12, 12)], (amount / 2.4).squareRoot(), area: amount)
        }
        if area < 0.01 { return }
        var L = Lump(); L.skip = id; L.wait = late; let R = (area / 2.9).squareRoot(), rx = max(R * 1.1, half.x * 0.8), ry = min(R * 0.9, max(2, half.y)); left = min(area, 900)
        while left > 0 { let a = rnd(0, 6.28), q = rnd(0, 1).squareRoot(), r = rnd(1.0, 2.2); L.grains.append(Grain(o: [cos(a) * q * rx, sin(a) * q * ry], r: r, tone: 0.66 - sin(a) * 0.3)); left -= r * r * 2.4 }
        L.load = area / L.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 }
        launch(&L, p - [0, size == .zero && !attached ? R * 0.6 : 0], v)
    }
    /// A round tool at p goes through snow at speed v. Snow neither bounces off it nor sticks to it: every bit gets the tool's speed along the normal where it is met, V cos θ, and leaves that way.
    /// So the snow in front goes fastest and what rides up over the tool slowest, and it opens like a fan. Loose snow flies as powder, knitted snow in crumbs.
    func spray(_ p: V2, _ v: V2, _ area: Float, _ bond: Float, _ id: Int) {
        let V = min(length(v), 2600) * 0.55; guard V > 1 else { crumble(p, area, .zero, id); return }; let d = v / length(v), side = V2(-d.y, d.x); var left = area
        while left > 0.01 {
            let s = rnd(-0.96, 0.96), c = (1 - s * s).squareRoot(); var n = d * c + side * s; if n.y > 0.1 { n.y *= -0.8 }                 // the tool meets as much snow at every height of its front; below is the ledge
            let u = n * V * c * rnd(0.7, 1.1), at = p + n * 6.5 + u * rnd(0, 1 / 60), crumb = rnd(0, 1) < (0.10 + 0.5 * bond) * (1.35 - 1.1 * pref.feel.fine), a = min(left, crumb ? rnd(8, 22) : rnd(0.8, 3.4)); left -= a
            if crumb, a > 7 { crumble(at, a, u, id) } else { puff(at, u, (a / 2.4).squareRoot(), area: a) }
        }
    }
    /// One grain of powder. Most are so fine that they float; a few are heavy enough to fall ahead of the others.
    func puff(_ p: V2, _ v: V2, _ r: Float, area: Float? = nil) {
        let k = rnd(0, 1), s = 0.2 + r * (0.1 + 0.68 * k * k)
        add(Dust(p: p, v: v + [rnd(-24, 24), rnd(-26, 14)], size: s, fall: 22 + 86 * s * s.squareRoot(), tau: 0.05 + 0.12 * s, life: rnd(1.4, 4.4), tone: rnd(0.72, 1), area: area ?? r * r * 2.4))
        if area != 0, pref.look.craft == 0, rnd(0, 1) < 0.34 * pref.feel.fine { add(Dust(p: p + [rnd(-5, 5), rnd(-4, 4)], v: v * 0.6 + [rnd(-14, 14), rnd(-14, 8)], size: rnd(3, 8), fall: rnd(8, 34), tau: 0.11, life: rnd(0.8, 2.4), tone: 1, haze: true)) }
    }
    /// The air can only hold so much powder. What does not fit counts as carried off.
    func add(_ d: Dust) { if dust.count < 5000 { dust.append(d) } else { faded += d.area } }

    /// Lumps are rigid while they hold, then crack, shed their edge to the wind, and burst where they land.
    func tumble(_ dt: Float, _ ledges: [Shelf]) {
        var next: [Lump] = []
        for var L in lumps {
            if L.wait > 0 { L.wait -= dt; next.append(L); continue }
            let y0 = L.p.y, rel = L.v - air.wind(L.p), V = length(rel), end = 250 + 33 * L.r
            L.v = L.v - rel + rel / (1 + dt * gravity * V / (end * end)) + V2(0, gravity * dt); L.p += L.v * dt
            // Gravity acts at once. Neighbours resist turning and shedding grains until the surface parts.
            if var slice = L.slice { slice.age += dt; L.slice = slice.age < slice.lifetime ? slice : nil }
            let free = L.slice?.scattered ?? 1
            L.a += L.w * dt * (0.4 + 0.6 * free); L.w += rnd(-9, 9) * dt * V / 200; L.crack -= dt
            if !calmed { air.push(L.p, L.v, radius: 22, min(0.4, Float(L.grains.count) / 90)) }
            if L.slice == nil, L.crack < 0, L.grains.count > 9 {
                let a = rnd(0, 6.28), n = V2(cos(a), sin(a))
                for half in [L.grains.filter { dot($0.o, n) > 0 }, L.grains.filter { dot($0.o, n) <= 0 }] where !half.isEmpty {
                    var q = L; q.grains = half; let s = turned(q.centre(), L.a); q.p += s; q.v += s * rnd(1.5, 6); q.w += rnd(-2.5, 2.5); q.crack = rnd(0.12, 0.7); next.append(q) }
                continue
            }
            let rate = dt * (0.25 + (V / 330) * (V / 330) * 1.5 + L.loose) * free, core = L.r * 0.45 * (1 - 0.7 * pref.feel.fine); L.loose *= max(0, 1 - 4 * dt)
            L.grains.removeAll { g in guard length(g.o) > core, rnd(0, 1) < rate else { return false }; puff(L.p + turned(g.o, L.a), L.v * 0.75, g.r, area: g.r * g.r * 2.4 * L.load); return true }
            if L.p.y > H + 30 + rim { below += L.load * L.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 }; continue }; if L.grains.isEmpty { continue }
            var hit = false
            if let l = ledges.first(where: { $0.d.id == L.skip }), L.p.y < l.o.y - 60 { L.skip = 0 }          // thrown high up it may come down where it was, otherwise it falls past its own ledge
            for l in ledges where l.d.id != L.skip {
                guard L.p.x > l.o.x - 4, L.p.x < l.o.x + l.w + 4 else { continue }
                let x = l.local(L.p.x), c = l.d.column(x)
                let corner = min(L.p.x - l.o.x, l.o.x + l.w - L.p.x) < l.d.radius
                let height = l.at != nil || corner ? l.snowLayer(L.p.x).top : l.d.base[c] + l.d.h[c]
                let top = l.o.y - height - L.r * 0.4
                guard l.d.open[c], y0 <= top + 2, L.p.y > top else { continue }
                let S = min(1, length(L.v) / 700)
                for g in L.grains { let q = turned(g.o, L.a), a = g.r * g.r * 2.4 * L.load
                    if rnd(0, 1) < 0.10 + 0.34 * S { puff([L.p.x + q.x + rnd(-6, 6), top + rnd(-4, 2)], [L.v.x * 0.35 + q.x * rnd(4, 16) + rnd(-50, 50) * S, -length(L.v) * rnd(0.05, 0.34)], g.r, area: a) }
                    else { l.d.hit(x + q.x * 1.3 + rnd(-16, 16), a, L.v, 26) } }
                sound(.slide, L.p.x, S * smooth(30, 420, L.load * L.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 }) * 0.6)
                hit = true; break
            }
            if !hit { next.append(L) }
        }
        lumps = next
    }

    /// Powder in the wind.
    func drift(_ dt: Float, _ ledges: [Shelf]) {
        for i in dust.indices {
            var g = dust[i]; let y0 = g.p.y
            g.v += (air.wind(g.p) + [0, g.fall] - g.v) * (1 - exp(-dt / g.tau)); g.v += V2(rnd(-100, 100), rnd(-76, 76)) * dt.squareRoot() * (1.15 - 0.5 * min(1, g.size)); g.p += g.v * dt
            g.life -= dt; if g.p.y > H + 10 + rim { g.life = 0; below += g.area; g.area = 0 }
            if g.v.y > 0 { for l in ledges { guard let s = l.top(g.p.x), y0 <= s.y + 1, g.p.y > s.y else { continue }; l.d.settle(Float(s.column) * 2, g.area); g.area = 0; g.life = 0; break } }
            if g.life <= 0, g.area > 0 { sift(g, ledges) }; dust[i] = g
        }
        dust.removeAll { $0.life <= 0 }
        shatter(dt, ledges)
    }

    /// Powder that can no longer be seen is still snow. The wind carries a part of it off, the rest sinks down to the next ledge below: so what slides off a tall window reaches the Dock.
    func sift(_ g: Dust, _ ledges: [Shelf]) {
        if rnd(0, 1) > 0.2, let (l, s) = ledges.lazy.compactMap({ l in l.top(g.p.x).map { (l, $0) } }).first(where: { $0.1.y > g.p.y }) { l.d.settle(Float(s.column) * 2, g.area) } else { faded += g.area } }

    func drawPieces(into p: inout Drawing) {
        var B: [Spot] = [], offsets: [ObjectIdentifier: UInt32] = [:]
        for L in lumps {
            let alpha = L.slice?.scattered ?? 1
            if let slice = L.slice {
                let s = slice.surface, key = ObjectIdentifier(s)
                var ledge = s.ledge
                if let first = offsets[key] { ledge.first = first }
                else {
                    ledge.first = UInt32(p.columns.count); offsets[key] = ledge.first
                    p.columns += s.columns
                    if pref.look.layered { p.lines += s.lines }
                }
                ledge.origin = L.p - turned(slice.pivot, L.a)
                ledge.axis = [cos(L.a), sin(L.a)]; ledge.span = slice.span; ledge.opacity = 1 - alpha
                p.banks.append(ledge)
            }
            if alpha == 0 { continue }
            for g in L.grains.sorted(by: { $0.tone < $1.tone }) { let q = turned(g.o, L.a), r = g.r * 1.42; B.append(Spot(p: L.p + q, e: L.v * 0.0011, half: [r, r], angle: g.r * 40, alpha: alpha, tone: max(0.25, min(1, 0.70 - q.y / max(4, L.r) * 0.42)), soft: 0.5)) }
        }
        if !offsets.isEmpty { p.steps.append(.init(homes: p.homes.count, stems: p.stems.count, banks: p.banks.count)) }
        for g in dust { if g.haze { let r = g.size + (2.4 - min(2.4, g.life)) * 4; B.append(Spot(p: g.p, half: [r, r], alpha: min(1, g.life * 1.2) * 0.075 / r.squareRoot(), soft: 1)); continue }
            B.append(Spot(p: g.p, e: g.v * 0.0034, half: [g.size, g.size], angle: g.size * 50, alpha: min(1, g.life * 1.6) * 0.92, tone: g.tone, soft: 0.45)) }
        for r in rests { guard r.bank != Bank.dock, let d = banks[r.bank] else { continue }; let o = place(d) + ahead(d), c = d.column(r.x); if d.h[c] < 0.4 || abs(d.u[c]) > 4 || d.seen[c] < 0.5 { continue }      // just landed: still a flake, soon part of the snow
            var s = r.spot; s.p = [o.x + r.x, o.y - d.h[c] + sag(d, r.x) * 0.6]; s.e = .zero; s.alpha = max(0, 1 - r.age / 1.6) * 0.9; s.tone = 1; B.append(s) }
        p.flakes += B
    }
}

extension Scene {
    /// Partition only the loosened strip. A coherent fragment gets the
    /// original surface while fine, shallow snow goes straight to powder.
    func shedDock(_ l: Shelf, _ outgoing: [DockContact.Break]) {
        let b = l.d
        let copy = outgoing.contains(where: { $0.depth > 1.6 }) ? SnowSurface(l, detached: outgoing) : nil
        var i = 0
        while i < outgoing.count {
            guard outgoing[i].depth > 0 else { i += 1; continue }
            let begin = i, bond = b.bond[i], size = 1.35 - pref.feel.fine
            let available = outgoing[i].depth * l.thicknessScale(i)
            let span = min(1.1 + 1.1*available, 2.5 + 6*bond)
            let width = 2 + Int(span * size * rnd(0.25,1))
            var mass: Float = 0, v = V2.zero
            var L = Lump()
            while i < min(outgoing.count, begin + width), outgoing[i].depth > 0,
                  i == begin || dot(outgoing[i].velocity, outgoing[begin].velocity) >= 0 {
                let h = outgoing[i].depth, scale = l.thicknessScale(i)
                let y = l.o.y - b.base[i] - (b.h[i] - b.sink[i])*scale - outgoing[i].offset
                let weight = h*b.den[i]
                let rows = max(1, Int(ceil(h*scale/2.8)))
                for j in 0..<rows {
                    let z = (Float(j)+0.5)/Float(rows)
                    let p = V2(l.x(i) + rnd(-1.0,1.0), y + z*h*scale + rnd(-0.87,0.87))
                    L.grains.append(Grain(o:p, r:min(2.1, max(0.42, h*scale*0.55))*rnd(0.75,1.1), tone:1-z*0.6))
                }
                mass += weight; v += outgoing[i].velocity*weight
                i += 1
            }
            guard mass > 0 else { continue }
            v /= mass
            let solid = i-begin > 1 && mass*2/Bank.fresh > 7 && rnd(0,1) < (1-pref.feel.fine)*(0.94+bond)
            let area = b.clear(begin..<i) { k in max(0,b.h[k]-outgoing[k].depth) }
            if solid {
                L.load = area/L.grains.reduce(Float(0)) { $0+$1.r*$1.r*2.4 }
                let a = (l.x(begin-1)+l.x(begin))*0.5-l.o.x
                let e = (l.x(i-1)+l.x(i))*0.5-l.o.x
                let thick = (e-a) < 3.0 * available && available > 1.6
                launch(&L,.zero,v,surface:thick ? copy : nil,span:[a,e],lifetime:rnd(0.065,0.115))
            } else {
                let weight = L.grains.reduce(Float(0)) { $0+$1.r*$1.r }
                for g in L.grains {
                    let flight = v * rnd(0.52,1.2) + V2(rnd(-42,42),rnd(-26,16))
                    puff(g.o,flight,g.r,area:area*g.r*g.r/weight)
                }
            }
        }
    }
}
