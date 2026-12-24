// The decorations of the ten schools. Each school has its own things, its own hat, and its own way of moving.
import simd

// MARK: 1  prints from old books of plants and birds
/// A sprig of mistletoe under the menu bar. Whoever kissed under it picked a berry.
final class Mistletoe: Plant {
    private var berries: [(p: V2, v: V2, t: Float, n: Int)] = [], next: Float = 90
    init() { super.init("viscum", "viscum", .sky, ax: 0.955) }
    override var root: V2 { beam(0.905) + [0, 50] }
    override func area(_ s: V2) -> (V2, V2) { (root - [235, 90], [340, s.y + 90 - root.y + 50]) }
    private func pick() { let b = ([[0.42, 0.12], [0.30, 0.25], [0.62, 0.55], [0.95, 0.70], [0.55, 0.10]] as [V2]).randomElement()!, i = size(n); berries.append((root + [(b.x - ax) * i.x + off(b.y), b.y * i.y], [rnd(-12, 12), 0], 0, 0)) }
    override func tap() { pick() }
    override func step(_ dt: Float) { super.step(dt); if !calm { next -= dt; if next < 0 { next = rnd(80, 160); pick() } }
        for i in berries.indices { var b = berries[i]; b.v.y += 1500 * dt; b.p += b.v * dt; if b.v.y > 0, let y = Trim.land(b.p, b.v.y * dt) { b.p.y = y; b.v.y *= -0.34; b.v.x *= 0.7; b.n += 1; if b.n > 5 { b.v.y = 0 } }; b.t += dt; berries[i] = b }; berries.removeAll { $0.t > 9 } }
    override func draw(_ c: Easel) { let p = root; for d in [-1.4, 1.2] as [Float] { c.cord([p.x + d * 2.4, p.y - 90], [p.x + d, p.y + 7], 1.1, ink(0xa98f5e), sag: d) }; for i in 0..<3 { let y = p.y + Float(i) * 1.9; c.line([p.x - 3.2, y + 4], [p.x + 3.2, y + 3.2], 1.2, ink(0x8d7547), butt: true) }; super.draw(c)
        for b in berries { c.hold { c.fade(clamp(9 - b.t, 0, 1)); c.oval(b.p + [1, 0.6], 3.6, 1.4, [0.08, 0.12, 0.08, 0.22]); let m = b.p - [0, 3.6]; c.oval(m, 3.6, 3.6, ink(0x9aa55c)); c.oval(m + [-0.3, -0.4], 2.9, 2.9, ink(0xd3d99a)); c.oval(m + [-0.8, -1], 1.7, 1.7, ink(0xeef0c8)); c.oval(m + [-1.2, -1.4], 0.8, 0.8, ink(0xfbfbe6)) } } }
    override var pace: Int { max(super.pace, berries.contains { abs($0.v.y) > 1 } ? 3 : berries.contains { $0.t > 7.9 } ? 2 : 0) }
}
/// Hops along the edge, and holds its head on one side.
final class Bird: Piece {
    let n: String, ax: Float, ay: Float; private var u: Float = 0.7, dir: Float = 1, j: Float = 0, jt: Float = 0, tilt: Float = 0, to: Float = 0, wait = rnd(7, 14), u0: Float = 0, u1: Float = 0, more = 0
    init() { n = "robin"; ax = 0.36; ay = 0.935; super.init("robin", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, u, 44, 44, 90) }
    override func left() { u = clamp(u, 0.3, 0.7); u0 = u; u1 = u; jt = 0; j = 0; more = 0 }                              // the next window may be a small one
    /// How near to the corners it goes, on a window as wide as this one.
    private var end: Float { min(0.5, 58 / max(1, seat.w)) }
    private func hop(_ again: Bool = false) { let s = 20 / seat.w; if !again { more = Int(rnd(1, 3.9)); if u + s > 1 - end { dir = -1 } else if u - s < end { dir = 1 } else if rnd(0, 1) < 0.3 { dir *= -1 } }; u0 = u; u1 = clamp(u + dir * s, end, 1 - end); jt = 0.001; to = 0 }
    override func step(_ dt: Float) { u = clamp(u, end, 1 - end); u0 = clamp(u0, end, 1 - end); u1 = clamp(u1, end, 1 - end); if calm { if jt > 0 { u = u1; jt = 0; j = 0 }; more = 0; to = 0; tilt = 0; return }; wait -= dt; if wait < 0, jt == 0 { if rnd(0, 1) < 0.55 { to = to == 0 ? -0.10 * dir : 0 } else { hop() }; wait = rnd(6, 16) }; tilt += (to - tilt) * min(1, dt * 30); if abs(seat.ax) > 9000, jt == 0 { hop() }
        if jt > 0 { jt += dt / 0.19; if jt >= 1 { jt = 0; j = 0; u = u1; if more > 0 { more -= 1; hop(true) } } else { j = 4 * jt * (1 - jt) * 13; u = mix(u0, u1, jt) } } }
    private var foot: V2 { seat.part(u) - [0, j] }
    override func hit(_ q: V2) -> Bool { let p = foot, i = size(n); return Plates.get(n)?.solid((q.x - p.x) / i.x * dir + ax, (q.y - p.y) / i.y + ay) == true }
    override func tap() { if !calm { hop() } }
    override func draw(_ c: Easel) { c.shadow(n, ax, ay, foot, Shade(b: 3, dy: 2, a: 0.24), turn: tilt, dir); c.pic(n, ax, ay, foot, turn: tilt, dir) }
    override var pace: Int { jt > 0 ? 3 : abs(to - tilt) > 0.002 ? 2 : 0 }
}
final class Wren: Hat { private var w: Float = 8, t: Float = 0
    init() { super.init("wren", "wren", sink: 4, ax: 0.46, e: 0.02, g: 1500, sh: Shade(b: 2, dy: 1.5, a: 0.24)) }
    override func step(_ dt: Float) { super.step(dt); if calm { return }; w -= dt; if w < 0 { t = t == 0 ? -0.12 : 0; w = t == 0 ? rnd(5, 12) : 0.35 }; rot += (t - rot) * min(1, dt * 32); awake = awake || abs(t - rot) > 0.002 } }
/// Rose hips that reach into the picture from its lower left corner.
final class RoseHips: Plant {
    init() { super.init("rosa", "rosa", .ground, ax: 0.08, up: true, f: 0.8, z: 0.13) }
    override var root: V2 { [seat.x + 26, seat.y + seat.h + 8] }
    override func area(_ s: V2) -> (V2, V2) { ([seat.x, seat.y + s.y - 270], [390, 270]) } }

// MARK: 2  torn paper, eleven pictures a second
final class Cat: Piece { private var tw: Float = 0, n: Float = 6; private let tail = V2(1150, 470) * 0.205
    init() { super.init("cat", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-101, 0, 124, 101, 98) }
    private var o: V2 { seat.at(-225) - [0, 98] }
    override func step(_ dt: Float) { n -= dt; if n < 0, !calm { tw = 1.5; n = rnd(9, 20) }; if abs(seat.ax) > 5000 { tw = max(tw, 1.2) }; tw = max(0, tw - dt) }
    override func hit(_ q: V2) -> Bool { let p = o, i = size("cat"); return Plates.get("cat")?.solid((q.x - p.x) / i.x, (q.y - p.y) / i.y) == true }
    override func covers(_ q: V2) -> Bool { let p = o + tail; return abs(q.x - p.x) < 34 && q.y > p.y && q.y < p.y + 72 }
    override func tap() { tw = 2.4 }
    override func draw(_ c: Easel) { let t = calm ? 0 : beat(11), r: Float = calm ? 0 : (tw > 0 ? sin(t * 7.5) * 0.16 * min(1, tw) : 0) + 0.03 * sin(t * 1.3), b = calm ? 1 : 1 + 0.014 * sin(t * 1.7), i = size("cat"), a = tail / i, sh = Shade(b: 3, dy: 2.5, a: 0.26), p = o
        c.shadow("cattail", a.x, a.y, p + tail, sh, turn: r); c.shadow("cat", 0.5, a.y, p + [i.x / 2, tail.y], sh, 1, b); c.pic("cat", 0.5, a.y, p + [i.x / 2, tail.y], 1, b); c.pic("cattail", a.x, a.y, p + tail, turn: r) }
    override var pace: Int { calm ? 0 : tw > 0 ? 2 : 1 } }
final class Fox: Sleeper { init() { super.init("fox", "fox", .ground, film: true, sh: Shade(b: 3, dy: 2, a: 0.26)) }
    override var foot: V2 { let end = Trim.dockEnd.flatMap { $0 > seat.x && $0 < seat.x + seat.w ? $0 : nil } ?? seat.x + seat.w - 190; return [min(seat.x + seat.w - 70, end + 90), seat.y + seat.h - 10] }
    override func area(_ s: V2) -> (V2, V2) { (foot - [76, 108], [152, 122]) } }
final class Owl: Sleeper { private var wait: Float = 6
    init() { super.init("owl", "owl", .ledge, amp: 0.008, film: true) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (80, 0, 48, 48, 86) }
    override var foot: V2 { seat.at(80) + [0, 1] }
    override func step(_ dt: Float) { if calm { return }; wait -= dt; if wait < 0 { flip.toggle(); wait = flip ? 0.7 : rnd(7, 15) } } }
final class Dormouse: Hat { init() { super.init("dorm", "dorm", sink: 6, e: 0, g: 900, sh: Shade(b: 2.2, dy: 1.6, a: 0.26)) }
    override func draw(_ c: Easel) { sq.x = calm ? 0 : 0.025 * sin(beat(11) * 1.9); super.draw(c) }
    override var pace: Int { !rest ? 3 : calm ? 0 : 1 } }

// MARK: 3  one bit: two points to a dot, and nothing in between
private func even(_ v: Float) -> Float { (v / 2).rounded() * 2 }
private func even(_ v: V2) -> V2 { [even(v.x), even(v.y)] }
private extension Easel {
    func dot(_ rows: [String], _ p: V2) { let o = even(p); for (j, r) in rows.enumerated() { for (i, k) in r.utf8.enumerated() where k != 46 { rect(o + [Float(i) * 2, Float(j) * 2], [2, 2], k == 111 ? [1, 1, 1, 1] : [0, 0, 0, 1]) } } }          // 46 is ".", 111 is "o"
    func snore(_ p: V2, _ t: Double) { for i in 0..<Int(t / 1.1) % 4 { let o = even(p + [Float(i) * 10, -Float(i) * 12]); rect(o - 2, [12, 12], [1, 1, 1, 1]); dot(["####", "..#.", ".#..", "####"], o) } } }
/// A mouse that pulls a tree home. It never arrives, but it has a rest at each end.
final class Mouse: Piece { private var d: Float = 1, u: Float = 0, x: Float = 30, rest: Float = 0, hold: Float = 0, f = 0
    init() { super.init("mouse", .ledge) }
    override var roams: Bool { true }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, 0.5, 130, 130, 70) }
    override func step(_ dt: Float) { x = clamp(x, 0, max(20, seat.w - 170)); if calm { return }; if abs(seat.vx) > 30 { hold = 0.5 }; if hold > 0 { hold -= dt; return }; if rest > 0 { rest -= dt; if rest <= 0 { d *= -1 }; return }
        u += dt; if u > 0.115 { u = 0; f = (f + 1) % 4; x += 4 * d; let L = size("b_sled").x + size("b_w0").x - 14; if d > 0 && x > seat.w - L - 16 || d < 0 && x < 14 { rest = rnd(9, 16) }; x = clamp(x, 0, max(20, seat.w - 170)) } }
    private var o: V2 { let p = V2(seat.x + x, seat.y); return p - [0, floor(p.x + 90)] }
    override func hit(_ q: V2) -> Bool { let p = o; return q.x > p.x && q.x < p.x + 180 && q.y < p.y && q.y > p.y - 66 }
    override func tap() { rest = 0; d *= -1 }
    override func draw(_ c: Easel) { let p = o, m = "b_w\(rest > 0 || hold > 0 || calm ? 1 : f)", s = size("b_sled"), w = size(m), right = d > 0
        if right { c.dots("b_sled", even(p - [0, s.y]), flip: true); c.dots(m, even(p + [s.x - 14, -w.y])) } else { c.dots("b_sled", even(p + [w.x - 14, -s.y])); c.dots(m, even(p - [0, w.y]), flip: true) }
        if rest > 0 { c.snore(p + [right ? s.x + w.x - 20 : 6, -w.y - 4], T) } }
    override var pace: Int { calm ? 0 : rest > 0 ? 1 : 2 } }
/// An old friend, wrapped as a present: a mouse with one button on its cord.
final class Puck: Piece { private let L: Float = 164; private var p = Pend(164, c: 0.5, k: 0.7, most: 0.8), g: V2?
    init() { super.init("puck", .sky) }
    private var o: V2 { beam(0.90, 20) }; private var end: V2 { o + [-sin(p.th) * L, cos(p.th) * L] }
    override func area(_ s: V2) -> (V2, V2) { (o - [190, 40], [380, 270]) }
    override func step(_ dt: Float) { if let g { p.pull(dt, g, o) } else { p.step(dt, air(o.x, o.y + L * 0.7)) } }
    override func grab(_ q: V2) { g = q }; override func drag(_ q: V2) { g = q }; override func drop() { g = nil }; override func tap() { p.om += 1.6 }
    override func hit(_ q: V2) -> Bool { let e = end; return abs(q.x - e.x) < 20 && q.y > e.y - 6 && q.y < e.y + 50 }
    override func draw(_ c: Easel) { let o = o, e = end, n = Int(((e.y - o.y) / 2).rounded(.up))
        for (w, k) in [(6, [1, 1, 1, 1]), (2, [0, 0, 0, 1])] as [(Float, Ink)] { for i in -20..<n { let s = max(0, Float(i) / Float(n)); c.rect([even(o.x + (e.x - o.x) * s - p.om * 5 * sin(s * .pi)) - (w - 2) / 2, even(o.y) + Float(i) * 2], [w, 2], k) } }
        guard let i = Plates.get("b_puck") else { return }; for j in 0..<i.h { c.dotRow("b_puck", j, [even(e.x - i.size.x / 2) + even(-tan(p.th) * Float(j) * 1.8), even(e.y) - 6 + Float(j) * 2]) } }
    override var pace: Int { g != nil ? 3 : speed(p.om * L) } }
final class BitCap: Hat { init() { super.init("b_cap", "b_cap", sink: 8, ax: 0.42, e: 0, g: 500, grid: 4) }
    override func draw(_ c: Easel) { let (b, k) = base, s = k * 0.75, i = size(n) * s; c.dots(n, [(b.x - i.x * 0.42).rounded(), (b.y - i.y).rounded()], s) } }
final class Chimney: Piece { private var s: [(p: V2, t: Float, o: Float)] = [], n: Float = 0
    private static let puffs = [[".##.", "#oo#", "#oo#", ".##."], ["..##..", ".#oo#.", "#oooo#", "#oooo#", ".#oo#.", "..##.."], ["..####..", ".#oooo#.", "#oooooo#", "#oooooo#", "#ooooo##", "#oooo#o#", ".#oo#o#.", "..####.."]]
    init() { super.init("chim", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-72, 0, 40, 40, 110) }
    private var o: V2 { seat.at(-112) }
    override func step(_ dt: Float) { if calm { s = []; return }; n -= dt; if n < 0 { n = 1.15; s.append((o + [34, 4 - size("b_chim").y], 0, rnd(0, 6))) }; for i in s.indices { s[i].t += dt; s[i].p += [(4 + air(s[i].p.x, s[i].p.y) * 0.35 + 7 * sin(s[i].t * 1.1 + s[i].o)) * dt, -17 * dt] }; s.removeAll { $0.t > 6.2 } }
    override func hit(_ q: V2) -> Bool { let p = o, i = size("b_chim"); return q.x > p.x && q.x < p.x + i.x && q.y < p.y && q.y > p.y - i.y }
    override func tap() { for i in 0..<3 { s.append((o + [30 + Float(i) * 4, -66 - Float(i) * 8], Float(i) * 0.4, rnd(0, 6))) } }
    override func left() { s = [] }
    override func draw(_ c: Easel) { for q in s where q.t < 5 || Int(q.t * 8) % 2 == 0 { let b = Chimney.puffs[q.t < 1.2 ? 0 : q.t < 3 ? 1 : 2], h = Float(b.count); c.dot(b, q.p - [h, h * 2]) }; c.dots("b_chim", even(o - [0, size("b_chim").y])) }
    override var pace: Int { calm ? 0 : 1 } }
final class BitDog: Piece { init() { super.init("b_dog", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (80, 0, 48, 48, 80) }
    override func draw(_ c: Easel) { let p = seat.at(34), h = size("b_dog").y; c.dots("b_dog", even(p - [0, h])); if !calm { c.snore(p + [24, -h - 2], T) } }
    override var pace: Int { calm ? 0 : 1 } }

// MARK: 4  straw
/// A himmeli in three dimensions: eight octahedra of straw, each hanging from a thread and turning on its own.
final class Himmeli: Piece {
    private struct Frame { let v: [SIMD3<Float>], e: [(Int, Int)], w: Float
        init(_ r: Float, _ a: Float, _ b: Float, _ w: Float) { v = [[0, 0, 0], [r, a, 0], [0, a, r], [-r, a, 0], [0, a, -r], [0, a + b, 0]]; e = [(0, 1), (0, 2), (0, 3), (0, 4), (1, 2), (2, 3), (3, 4), (4, 1), (5, 1), (5, 2), (5, 3), (5, 4)]; self.w = w } }
    private struct Small { let o: Frame, at: SIMD3<Float>, d: Float, f: Float; var y: Float, w: Float = 0 }
    private let big = Frame(76, 72, 96, 2.9); private var kids: [Small], p = Pend(182, c: 0.42, k: 2.3, most: 0.55), y: Float = 0.5, w: Float = 0, g: V2?; private let len: Float = 62
    init() { let mid = Frame(30, 34, 42, 1.75), small = Frame(17, 19, 26, 1.45), b = Frame(76, 72, 96, 0).v
        kids = [Small(o: mid, at: .zero, d: 58, f: 1, y: 0)] + (1...4).map { Small(o: small, at: b[$0], d: 16, f: 1.6, y: Float($0)) } + [Small(o: mid, at: b[5], d: 15, f: 1.1, y: 0.6), Small(o: small, at: [0, b[5].y + 91, 0], d: 9, f: 1.8, y: 1)]; super.init("himmeli", .sky) }
    private var o: V2 { beam(0.875) }
    override func area(_ s: V2) -> (V2, V2) { (o - [330, 40], [660, 440]) }
    override func step(_ dt: Float) { let a = air(o.x, o.y + 150); if let g { p.pull(dt, g, o) } else { p.step(dt, a) }; w += (((calm ? 0 : 0.05) - w) * 0.35 + a * 0.0042 + p.om * 0.12) * dt; y = whole(y + w * dt)
        for i in kids.indices { var k = kids[i]; let side: Float = k.y.truncatingRemainder(dividingBy: 2) > 1 ? -1 : 1; k.w += ((w * 0.4 - k.w) * 0.28 + (a * 0.010 + p.om * 0.35) * k.f * side * 0.8 + (calm ? 0 : 0.05 * osc(0.21 * Double(k.f), Double(k.f * 9 + k.at.x)))) * dt; k.y = whole(k.y + k.w * dt); kids[i] = k } }
    override func grab(_ q: V2) { g = q }; override func drag(_ q: V2) { g = q }; override func drop() { g = nil }
    override func tap() { w += 1.6; for i in kids.indices { kids[i].w += i % 2 == 1 ? -2.4 : 2.6 } }
    override func hit(_ q: V2) -> Bool { let l = turned(q - o, -p.th); return abs(l.x) < 88 && l.y > 60 && l.y < 330 && abs(l.x) < 92 - abs(l.y - 140) * 0.45 }
    override func draw(_ c: Easel) { let o = o, th = p.th, ca = cos(y), sa = sin(y)
        func see(_ q: SIMD3<Float>) -> (p: V2, s: Float) { let s = 760 / (760 + q.z); return ([o.x - sin(th) * (len + q.y) + q.x * s, o.y + cos(th) * (len + q.y) + (q.y - 130) * (s - 1) + q.z * 0.13], s) }
        var rods: [(a: (p: V2, s: Float), b: (p: V2, s: Float), w: Float, z: Float, n: Float)] = [], strings: [(V2, V2)] = []
        func add(_ f: Frame, _ at: SIMD3<Float>, _ yaw: Float) { let a = cos(yaw), b = sin(yaw), q = f.v.map { at + SIMD3($0.x * a + $0.z * b, $0.y, -$0.x * b + $0.z * a) }; for (i, e) in f.e.enumerated() { let m = q[e.0], n = q[e.1]; rods.append((see(m), see(n), f.w, (m.z + n.z) / 2, Float(i) + at.x)) } }
        add(big, .zero, y); for k in kids { let at = SIMD3<Float>(k.at.x * ca + k.at.z * sa, k.at.y, -k.at.x * sa + k.at.z * ca), low = at + [0, k.d, 0]; add(k.o, low, k.y); strings.append((see(at).p, see(low).p)) }
        c.cord([o.x, o.y - 40], see(.zero).p, 1.1, ink(0xc9b78d)); rods.sort { $0.z > $1.z }
        c.hold { c.move([5, 8]); for r in rods { c.line(r.a.p, r.b.p, r.w + 1.6, ink(0x1c1a14, 0.10), butt: true) } }
        for s in strings { c.cord(s.0, s.1, 0.8, ink(0xb7a273)) }
        for r in rods { let s = (r.a.s + r.b.s) / 2, d = r.b.p - r.a.p, L = max(1, length(d)), n = V2(-d.y, d.x) / L, f = clamp(1 - r.z / 260, 0.66, 1.12) * (1 + 0.05 * sin(r.n * 7.7)), lit: Float = -n.x * 0.35 - n.y * 0.9 > 0 ? 1 : -1, w = r.w * s, k = d * (1.2 / L), a = r.a.p + k, b = r.b.p - k          // light falls from the upper left
            func one(_ q: Ink, _ wide: Float, _ off: Float) { c.line(a + n * off, b + n * off, wide, [min(1, q.x * f), min(1, q.y * f), min(1, q.z * f), 1], butt: true) }
            one(ink(0x7e5c26), w + 0.5, 0); one(ink(0xd6b060), w * 0.86, 0.12 * lit * w); one(ink(0xf6e0a0), w * 0.32, 0.20 * lit * w) }
        for r in rods { c.oval(r.a.p, 0.95, 0.95, ink(0x8a6a34)); c.oval(r.b.p, 0.95, 0.95, ink(0x8a6a34)) } }
    override var pace: Int { g != nil ? 3 : max(calm ? 0 : 1, speed(p.om * 250), speed(w * 76), kids.contains { abs($0.w) > 0.3 } ? 2 : 0) }
}
final class StrawStar: Hat { private var tw = Spring(1.5, 0.10); init() { super.init("star", "star", sink: 21, e: 0.25, sh: Shade(b: 3, dy: 2, a: 0.30)) }
    override func step(_ dt: Float) { super.step(dt); let b = base.p; tw.step(dt, air(b.x, b.y - 30) * 0.12); rot = tw.x; awake = awake || abs(tw.v) > 0.03 } }

// MARK: 5  knitted
/// One end of a scarf: heavy cloth that hangs from a point, is pulled straight and then swings after.
struct Tail { let rows: Int, len: Float, wave: Float; private(set) var p: [(q: V2, was: V2)] = [], f: Float = 0, fv: Float = 0, sp: Float = 0; var g: (i: Int, at: V2)?; static let n = 11
    init(_ rows: Int, _ len: Float, _ ox: Float) { self.rows = rows; self.len = len; wave = ox * 0.4 }
    mutating func kick() { for i in 3..<Tail.n where i < p.count { p[i].was.x -= Float(i) * 0.35 } }
    mutating func leave() { p = [] }
    mutating func step(_ dt: Float, _ o: V2, _ wind: (V2) -> Float) { let n = Tail.n, s = len / Float(n - 1); if p.isEmpty { p = (0..<n).map { let q = o + [Float($0) * 0.4, Float($0) * s]; return (q, q) } }
        for i in 1..<n { let q = p[i], u = Float(i) / Float(n - 1); p[i] = (q.q + [(q.q.x - q.was.x) * 0.978 + wind(q.q) * 5.2 * u * dt * dt, (q.q.y - q.was.y) * 0.985 + Pend.G * 0.55 * dt * dt], q.q) }
        if let g { p[g.i].q += (g.at - p[g.i].q) * 0.5 }
        for _ in 0..<14 { p[0].q = o; p[1].q.x += (o.x + (p[1].q.x - o.x) * 0.55 - p[1].q.x) * 0.5
            for i in 0..<n - 1 { let d = p[i + 1].q - p[i].q, l = max(0.01, length(d)), m = d * ((l - s) / l * 0.5), w: Float = i > 0 ? 1 : 0; p[i].q += m * w; p[i + 1].q -= m * (2 - w) }
            for i in 1..<n - 1 { p[i].q += ((p[i - 1].q + p[i + 1].q) / 2 - p[i].q) * 0.10 } }
        let e = p[n - 1], d = e.q - p[n - 2].q; sp = length(e.q - e.was) / dt; fv += ((atan2(d.x, d.y) - f) * 160 - fv * 7) * dt; f += fv * dt }
    /// The middle of the cloth at u, and which way it runs there.
    func at(_ u: Float) -> (V2, Float) { let n = Tail.n - 1, k = clamp(u * Float(n), 0, Float(n) - 0.001), i = Int(k), t = k - Float(i), a = p[i].q, b = p[i + 1].q, q = p[max(0, i - 1)].q, r = p[min(n, i + 2)].q
        let c1: V2 = (b - q) * 0.5, c2: V2 = q - a * 2.5 + b * 2 - r * 0.5, c3: V2 = (a * 3 - q - b * 3 + r) * 0.5, v: V2 = a + (c1 + (c2 + c3 * t) * t) * t, d: V2 = c1 + (c2 * 2 + c3 * (3 * t)) * t; return (v, atan2(d.x, d.y)) }
    func draw(_ c: Easel, behind: Bool) { guard let im = Plates.get("scarf"), p.count == Tail.n else { return }; let all = 60, rh = Float(im.h) / Float(all), r0 = all - rows, w = im.size.x, st = len / Float(rows)
        func wide(_ u: Float) -> Float { 1 - 0.34 * pow(1 - u, 3) - 0.05 * (1 + sin(u * 5 + wave)) }
        for (o, a, g) in [(2.5, 0.13, 2), (5, 0.08, 7)] as [(Float, Float, Float)] { let l = (0...20).map { k -> (V2, V2) in let u = Float(k) / 20, (q, a) = at(u), h = w * wide(u) / 2 + g / 2; return (q + [-cos(a) * h + o * 0.6, sin(a) * h + o], q + [cos(a) * h + o * 0.6, -sin(a) * h + o]) }; for k in 0..<20 { c.fill([l[k].0, l[k].1, l[k + 1].1, l[k + 1].0], [0.055, 0.08, 0.07, a]) } }
        let (e, ea) = at(1); for i in 0..<7 { let f = Float(i) / 6 - 0.5, h = w * wide(1) * 0.90, s = Float(i); c.hold { c.move(e + [cos(ea) * f * h, -sin(ea) * f * h]); c.turn(-self.f - f * 0.10 + sin(s * 2.3) * 0.05); if let t = Plates.get("tassel") { c.part("tassel", .zero, [Float(t.w), Float(t.h)], [-4.4, -3.5], [8.8, 27 + sin(s * 4.1) * 1.6]) } } }
        let (o, _) = at(0), k = wide(0); for m in stride(from: 5, through: 0, by: -1) { let f = Float(m) / 6 * .pi / 2, q = sin(f) * 8, ww = w * k * (1 - 0.10 * pow(Float(m) / 6, 3)); c.part("scarf", [0, Float(max(0, r0 - m - 1)) * rh], [Float(im.w), rh * 1.3], o + [-ww / 2, -q - 3.4], [ww, 5]); c.rect(o + [-ww / 2, -q - 3.4], [ww, 2.2], [0.03, 0.08, 0.055, 0.06 + 0.34 * pow(Float(m) / 5, 2)]) }          // over the edge of the window
        for j in 0..<rows { let u = (Float(j) + 0.5) / Float(rows), (q, a) = at(u), k = w * wide(u), y0 = Float(r0 + j) * rh, tall = min(rh * 1.35, Float(im.h) - y0); c.hold { c.move(q); c.turn(-a); c.part("scarf", [0, y0], [Float(im.w), tall], [-k / 2, -st / 2], [k, st * tall / rh * 1.02])
            let sh = 0.02 + 0.16 * pow(1 - u, 2) * (u < 0.06 ? 0 : 1) + 0.10 * sin(u * 5 + wave + 1.2) + (behind ? 0.20 : 0); c.rect([-k / 2, -st / 2], [k, st + 0.35], sh > 0 ? [0.03, 0.08, 0.055, sh] : [1, 1, 1, -sh * 0.5]) } } }
}
final class Scarf: Piece { private var a = Tail(40, 150, 0), b = Tail(52, 198, 3), held = 0
    init() { super.init("scarf", .ledge) }
    override var over: Bool { true }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-10, 0, 34, 0, 14) }
    override func step(_ dt: Float) { let p = seat.at(-10) - [0, 7]; if let q = a.p.first?.q, distance(q, p) > 300 { a.leave(); b.leave() }; let w = air; a.step(dt, p) { w($0.x, $0.y) }; b.step(dt, p + [13, 1]) { w($0.x, $0.y) } }
    private func near(_ q: V2, _ r: Float = 27) -> (Int, Int)? { for (n, t) in [a, b].enumerated() { for i in 2..<Tail.n where i < t.p.count && distance(t.p[i].q, q) < r { return (n, i) } }; return nil }
    override func hit(_ q: V2) -> Bool { near(q, 25) != nil }
    override func covers(_ q: V2) -> Bool { near(q, 34) != nil }
    override func grab(_ q: V2) { if let (n, i) = near(q) { held = n; if n == 0 { a.g = (i, q) } else { b.g = (i, q) } } }
    override func drag(_ q: V2) { if held == 0 { a.g?.at = q } else { b.g?.at = q } }
    override func drop() { a.g = nil; b.g = nil }
    override func tap() { a.kick(); b.kick() }
    override func left() { a.leave(); b.leave() }
    override func draw(_ c: Easel) { b.draw(c, behind: true); a.draw(c, behind: false) }
    override var pace: Int { a.g != nil || b.g != nil ? 3 : speed(max(a.sp, b.sp)) } }
/// Two mittens on one string, so that neither gets lost.
final class Mittens: Piece { private var p = [Pend(145, c: 0.8, k: 0.8), Pend(183, c: 0.8, k: 0.8)], g: (i: Int, at: V2)?; private let len: [Float] = [98, 136]
    init() { super.init("mitts", .sky) }
    private func o(_ i: Int) -> V2 { beam(0.885, 48) + [i == 0 ? -31 : 31, 0] }
    override func area(_ s: V2) -> (V2, V2) { (beam(0.885, 48) - [275, 40], [550, 320]) }
    override func step(_ dt: Float) { for i in 0...1 { if let g, g.i == i { p[i].pull(dt, g.at, o(i)) } else { p[i].step(dt, air(o(i).x, p[i].L * 0.7)) } }
        let c = (0...1).map { o($0) + V2(-sin(p[$0].th), cos(p[$0].th)) * (len[$0] + 47) }, d = c[1].x - c[0].x; if d < 54, abs(c[1].y - c[0].y) < 80 { let e = (54 - d) * 0.5; p[0].th += e / 145; p[1].th -= e / 183; let r = p[0].om * 145, s = p[1].om * 183, m = (r + s) / 2; p[0].om = (m + (s - r) * 0.12) / 145; p[1].om = (m + (r - s) * 0.12) / 183 } }          // they touch, and wool hardly bounces
    private func which(_ q: V2) -> Int? { (0...1).first { let l = turned(q - o($0), -p[$0].th); return abs(l.x) < 38 && l.y > len[$0] && l.y < len[$0] + 94 } }
    override func hit(_ q: V2) -> Bool { which(q) != nil }
    override func grab(_ q: V2) { g = which(q).map { ($0, q) } }; override func drag(_ q: V2) { g?.at = q }; override func drop() { g = nil }; override func tap() { p[0].om += 1.6; p[1].om -= 0.7 }
    override func draw(_ c: Easel) { for i in 0...1 { let n = i == 1 ? "mittB" : "mittA", L = len[i], ax: Float = i == 1 ? 0.59 : 0.41; c.hold { c.move(o(i)); c.turn(p[i].th); c.cord([0, -40], [0, L + 5], 4.4, ink(0x46474a)); c.cord([-0.5, -40], [-0.5, L + 5], 2.6, ink(0x8b8c8c)); for y in stride(from: Float(-38), to: L + 4, by: 5) { c.line([-2, y + 2], [1.4, y], 0.9, ink(0x4f5154), butt: true) }
        c.shadow(n, ax, 0, [0, L], Shade(b: 5, dy: 4, a: 0.28)); c.pic(n, ax, 0, [0, L]) } } }
    override var pace: Int { g != nil ? 3 : max(speed(p[0].om * 190), speed(p[1].om * 230)) } }
final class YarnBall: Piece { private var x: Float = 190, v: Float = 0, g: Float?, o: Float = 0; private let r: Float = 19
    init() { super.init("ball", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (150, 0, 130, 60, 42) }
    private var p: V2 { [seat.x + x, seat.y - floor(seat.x + x)] }
    override func step(_ dt: Float) { x = clamp(x, r, max(r, seat.w - r)); if let g { let was = x; x += (clamp(g - seat.x - o, r, seat.w - r) - x) * min(1, dt * 20); v = (x - was) / dt } else { v += (-seat.ax * 0.55 + air(p.x, p.y - 20) * 0.9 * (abs(v) > 3 ? 1 : 0)) * dt; v *= exp(-1.5 * dt); x += v * dt; if x < r + 46 { x = r + 46; v *= -0.2 }; if x > seat.w - r - 2 { x = seat.w - r - 2; v *= -0.2 } }; v = clamp(v, -900, 900); if g == nil, abs(v) < 0.6 { v = 0 } }
    override func hit(_ q: V2) -> Bool { distance(q, p - [0, r]) < r + 3 }
    override func grab(_ q: V2) { o = q.x - p.x; g = q.x }; override func drag(_ q: V2) { g = q.x }; override func drop() { g = nil }; override func tap() { v += x < 150 ? 260 : -260 }
    override func draw(_ c: Easel) { let p = p, x0 = seat.x, y0 = seat.y - floor(seat.x + 10), n = max(2, Int((p.x - x0 - 20) / 7)); var way: [V2] = [p - [2, 1.6]]; for i in 1..<n { let q = p.x - 1 - Float(i) * 7; if q > x0 + 20 { way.append([q, seat.y - floor(q) - 1.7 - max(0, 1.6 * sin((q - x0) * 0.09)) * 1.5]) } }
        way += Easel.curve(way.last!, [x0 - 3, y0 - 2], [x0 - 5, y0 + 20], 8).dropFirst(); way += Easel.curve([x0 - 5, y0 + 20], [x0 - 9, y0 + 50], [x0 + 2, y0 + 62], [x0 - 6, y0 + 84], 10).dropFirst(); way += Easel.curve([x0 - 6, y0 + 84], [x0 - 12, y0 + 98], [x0 - 20, y0 + 88], [x0 - 14, y0 + 82], 8).dropFirst()
        c.path(way.map { $0 + [0, 2.4] }, 3, [0.047, 0.07, 0.13, 0.16]); c.path(way, 2.9, ink(0x5a2023)); c.path(way.map { $0 - [0, 0.4] }, 1.5, ink(0xa8504d)); c.oval(p + [2, 0.4], r * 0.8, 2.6, [0.047, 0.063, 0.12, 0.22]); c.pic("ball", 0.5, 0.5, p - [0, r], turn: x / r) }
    override var pace: Int { g != nil ? 3 : speed(v) } }
final class PomHat: Hat { private var px = Spring(2.3, 0.13), py = Spring(3, 0.16), was: V2?
    init() { super.init("hat", "hat", sink: 13, e: 0.18, sh: Shade(b: 3, dy: 2.5, a: 0.30)) }
    override func step(_ dt: Float) { super.step(dt); let b = base.p, w = was ?? b; was = b; px.step(dt, clamp(-(b.x - w.x) / dt * 0.10, -300, 300) + air(b.x, b.y - 70) * 0.10); py.step(dt, clamp((b.y - w.y) / dt * 0.05, -100, 100)); px.x = clamp(px.x, -1, 1); py.x = clamp(py.x, -0.5, 0.5); awake = awake || abs(px.v) > 0.05 || abs(py.v) > 0.05 }
    override func over(_ c: Easel, _ b: V2, _ k: Float, _ s: Float) { let a = px.x * 0.55, l = 13 * k; c.pic("pom", 0.5, 0.5, b + [sin(a) * l, -size(n).y * k * s + 4 * k - cos(a) * l * 0.72 + py.x * 8], turn: a, k * (1 + py.x * 0.1), k) } }

// MARK: 6  cut from one sheet of black paper; from white paper on a dark wall
private extension Piece { var fall: Shade { Trim.dark ? Shade(b: 3, dy: 2.5, a: 0.42) : Shade(b: 2.5, dy: 2, a: 0.20) } }
private extension Easel {
    func paper(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, turn r: Float = 0, _ sx: Float = 1, _ sy: Float = 1) { if Trim.dark { cut(n, ax, ay, p, turn: r, sx, sy, ink(0xf3eee3)) } else { pic(n, ax, ay, p, turn: r, sx, sy) } }
    /// Light catches the upper edge of black paper.
    func rim(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, turn r: Float = 0, _ sx: Float = 1, _ sy: Float = 1) { if !Trim.dark { cut(n, ax, ay, p - [0.35, 0.75], turn: r, sx, sy, Trim.dusk ? ink(0xffd6aa, 0.62) : ink(0xfffaf0, 0.62)) } }
    func tongue(_ p: V2, _ s: Float, _ a: Float, _ k: Float) { if a < 0.02 { return }; glow(p - [0, 3 * s], 46 * s, 0.42 * a); hold { move(p); stretch(s, s * k); fade(a); fill(Easel.curve([0, -13], [5, -6], [4.4, 0], [0, 0]) + Easel.curve([0, 0], [-4.4, 0], [-5, -6], [0, -13]).dropFirst().dropLast(), ink(0xffcf7a)); fill(Easel.curve([0, -7], [2, -3.4], [1.8, -0.8], [0, -0.8]) + Easel.curve([0, -0.8], [-1.8, -0.8], [-2, -3.4], [0, -7]).dropFirst().dropLast(), ink(0xfff3d0)) } } }
/// Every evening he walks to his lamp post, reaches up, and then there is light.
final class Lamplighter: Piece { private var x: Float = 34, ph: Float = 0, d: Float = 1, l = Lit(), on = false, reach: Float = 0, hold: Float = 0, walk = false
    init() { super.init("lamp", .ledge) }
    override var roams: Bool { true }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-100, 0, 60, 60, 112) }
    private var post: V2 { seat.at(-78) }
    /// How low a leg reaches when it is turned about its hip. The lower one of the two stands on the ground.
    private func sole(_ n: String, _ h: V2, _ a: Float) -> Float { guard let p = Plates.get(n) else { return 0 }; var low: Float = 0; let k = p.size.x / Float(p.w); for x in stride(from: 0, to: p.w, by: 5) { if let y = stride(from: p.h - 1, through: 0, by: -2).first(where: { p.mask[$0 * p.w + x] > 90 }) { low = max(low, h.y + turned(V2(Float(x), Float(y)) * k - h, a).y) } }; return low }
    override func step(_ dt: Float) { let goal = max(40, seat.w - 114); if calm { on = dusk; x = 34; walk = false } else { if !dusk, on { on = false }; let to: Float = dusk && !on ? goal : 34, dx = to - x; if abs(dx) > 2 { d = dx < 0 ? -1 : 1; x += min(abs(dx), 38 * dt) * d; ph += dt * 5.2; walk = true } else { walk = false; ph = 0; if dusk, !on { reach += dt; if reach > 1.1 { on = true; reach = 0; hold = 1.2 } } else { d = 1 } }; if hold > 0 { hold -= dt; x = goal; d = 1; walk = false; ph = 0 } }; x = min(x, goal); l.step(dt, on) }
    override func hit(_ q: V2) -> Bool { let m = seat.x + x + 36, p = post; return q.y < p.y && q.y > p.y - 112 && (abs(q.x - m) < 30 || abs(q.x - p.x - 14) < 22) }
    override func tap() { Trim.shared.toggleLights() }
    override func draw(_ c: Easel) { let p = post, v = l.v; if v > 0.02 { c.hold { c.fade(v); c.pic("post_lit", 0.22, 1, p + [0, 1]) } }; c.shadow("post", 0.22, 1, p + [0, 1], fall); c.rim("post", 0.22, 1, p + [0, 1]); c.paper("post", 0.22, 1, p + [0, 1]); let ps = size("post"); if v > 0.02 { c.glow(p + [-0.22 * ps.x + 33.3, -ps.y + 34], 120, 0.50 * v * flicker(2)) }
        let t = (ph * 2.4).rounded(.down) / 2.4, s = 0.62 * (1 - cos(t)), i = size("man"), bob = walk ? max(sole("manB", [27.9, 79.3], -s), sole("manF", [39.7, 70.5], s)) - i.y : 0, X = seat.x + x + 36; c.hold { c.move([X, seat.y - floor(X) + 2 - bob]); c.stretch(d, 1); c.turn(reach > 0 ? -0.05 * smooth(0, 1, reach * 2) : 0); c.move([-36, -i.y])
            func leg(_ n: String, _ h: V2, _ a: Float) { c.paper(n, h.x / i.x, h.y / i.y, h, turn: a) }
            if walk { leg("manB", [27.9, 79.3], -s); leg("manF", [39.7, 70.5], s) } else { c.paper("manB", 0, 0, .zero); c.paper("manF", 0, 0, .zero) }; c.shadow("man", 0, 0, .zero, fall); c.rim("man", 0, 0, .zero); c.paper("man", 0, 0, .zero) } }
    override var pace: Int { walk || reach > 0 || hold > 0 || l.v > 0.01 && l.v < 0.97 ? 2 : l.v > 0.01 && !calm ? 1 : 0 } }
final class CandleArch: Piece { private var l = (0..<7).map { Lit(0.6 + abs(Float($0) - 3) * 0.55) }, h = Lit(2.4)
    init() { super.init("arch", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, 0.40, 126, 126, 150) }
    private var p: V2 { seat.part(0.40) + [0, 1] }
    override func step(_ dt: Float) { for i in l.indices { l[i].step(dt, dusk) }; h.step(dt, dusk) }
    override func hit(_ q: V2) -> Bool { let i = size("arch"); return Plates.get("arch")?.solid((q.x - p.x) / i.x + 0.5, (q.y - p.y) / i.y + 1) == true }
    override func tap() { Trim.shared.toggleLights() }
    override func draw(_ c: Easel) { let p = p, o = p - [125, size("arch").y]; if h.v > 0.02 { c.hold { c.fade(h.v * (0.94 + 0.06 * flicker())); c.pic("arch_lit", 0.5, 1, p) } }; c.shadow("arch", 0.5, 1, p, fall); c.rim("arch", 0.5, 1, p); c.paper("arch", 0.5, 1, p); for (i, q) in ([[33, 163], [100, 85], [187, 33], [306, 8], [417, 31], [505, 85], [567, 163]] as [V2]).enumerated() { c.tongue(o + q / 2.4, 0.82, l[i].v, 0.94 + 0.10 * flicker(Double(q.x))) } }
    override var pace: Int { l.contains { $0.v > 0.01 && $0.v < 0.97 } ? 2 : h.v > 0.01 && !calm ? 1 : 0 } }
/// A lantern whose inner ring of hares begins to turn in the warm air once the candle burns.
final class Zoetrope: Hung { private var a: Float = 0, w: Float = 0, l = Lit(0.8)
    init() { super.init("zoe", "lantern", at: 0.90, len: 76, ax: 0.497, ay: 0.02, col: 0x1a1818, cw: 1.1, k: 1.4) }
    override func step(_ dt: Float) { super.step(dt); l.step(dt, dusk); w += ((calm ? 0 : l.v * 0.85) - w) * 0.25 * dt + (air(pivot.x, pivot.y + 100) * 0.010 + p.om * 0.10) * dt; w *= exp(-0.06 * dt); a = whole(a + w * dt) }
    override func tap() { w += 1.4 }
    override func area(_ s: V2) -> (V2, V2) { let D = len + 0.58 * size(n).y, r = D * 0.95 + 192, up = 192 - D * 0.3; return (pivot - [r, up], [2 * r, up + D + 192]) }          // room for its light
    override func draw(_ c: Easel) { col = Trim.dark ? ink(0xe9e2d2) : ink(0x1a1818); let i = size(n), v = l.v, o = V2(-0.497 * i.x, len - 0.02 * i.y), cy = o.y + i.y * 0.735, R = i.x * 0.44
        c.move(pivot); c.turn(p.th); c.cord([0, -40], [0, len + 2], cw, col); c.shadow(n, ax, ay, [0, len], fall); c.rim(n, 0.497, 0.02, [0, len]); if v > 0.02 { c.glow([0, o.y + i.y * 0.6], 190, 0.34 * v * flicker(5)) }
        if v < 0.98, !Trim.dark { c.hold { c.fade(0.34 * (1 - v)); c.pic("lantern_lit", 0, 0, o) } }; c.hold { c.fade(v); c.pic("lantern_lit", 0, 0, o) }
        let A = (a * 22).rounded() / 22; for near in [false, true] { for k in 0..<5 { let q = A + Float(k) * 2 * .pi / 5, z = cos(q); if (z > 0) != near { continue }; let sx = abs(z) < 0.12 ? 0.12 : z, up = w > 0.08 ? -3 * abs(sin(A * 5 + Float(k) * 1.3)) : 0; c.hold { c.fade(near ? 1 : 0.30); c.paper("hare", 0.5, 1, [sin(q) * R, cy + (near ? 0 : -3) + up], near ? sx : sx * 0.88, near ? 1 : 0.88) } } }
        c.paper(n, ax, ay, [0, len]) }
    override var pace: Int { max(super.pace, abs(w) > 0.02 ? 2 : l.v > 0.01 && l.v < 0.97 ? 2 : l.v > 0.01 && !calm ? 1 : 0) } }
final class PaperRoof: Hat { private var l = Lit(1.6)
    init() { super.init("roof", "roof", sink: 9, e: 0, g: 1400, grid: 2) }
    override func step(_ dt: Float) { super.step(dt); l.step(dt, dusk) }
    override func draw(_ c: Easel) { let (b, k) = base; if l.v > 0.02 { c.hold { c.fade(l.v); c.pic("roof_lit", 0.5, 1, b, k, k) }; c.glow(b - [0, 10], 46, 0.30 * l.v) }; c.shadow(n, 0.5, 1, b, fall, k, k); c.rim(n, 0.5, 1, b, k, k); c.paper(n, 0.5, 1, b, k, k) }
    override var pace: Int { !rest ? 3 : l.v > 0.01 && l.v < 0.97 ? 2 : 0 } }
/// Now and then a girl drags a tree home along the lower edge of the desk, and a goose follows.
final class TreeGirl: Piece { private var x: Float?, wait: Float = 0
    init() { super.init("girl", .ground) }
    override func area(_ s: V2) -> (V2, V2) { ([seat.x, seat.y + s.y - 66], [s.x, 66]) }
    override func step(_ dt: Float) { if x == nil { x = seat.w * 0.86 }; if calm { return }; if wait > 0 { wait -= dt; if wait <= 0 { x = seat.w + 60 }; return }; x! -= 30 * dt; if x! < -260 { wait = 30 } }
    override func draw(_ c: Easel) { guard let x, wait <= 0 else { return }; let t = calm ? 0 : beat(12), X = seat.x + (x / 2.5).rounded() * 2.5, y = seat.y + seat.h + 1, r = 0.014 * sin(t * 6); c.shadow("girl", 0.13, 1, [X, y], fall, turn: r); c.rim("girl", 0.13, 1, [X, y], turn: r); c.paper("girl", 0.13, 1, [X, y - abs(sin(t * 6)) * 1.6], turn: r); c.paper("goose", 0.5, 1, [X + size("girl").x + 26, y], turn: 0.10 * sin(t * 8)) }
    override var pace: Int { calm || wait > 0 ? 0 : 2 } }

// MARK: 7  four inks on card
/// Every bar is hung at the point where its two ends balance, so it comes to rest level.
final class Mobile: Piece {
    private final class Arm { let n: String, t: Float, a: Arm?, b: Arm?, l: Float, r: Float, m: Float; var y: Float, w: Float = 0, th = Spring(0.8, 0.14); let y0: Float
        init(_ n: String, _ m: Float, _ t: Float) { self.n = n; self.m = m; self.t = t; a = nil; b = nil; l = 0; r = 0; y = rnd(-0.35, 0.35); y0 = y }
        init(_ len: Float, _ a: Arm, _ b: Arm, _ t: Float) { n = ""; self.t = t; self.a = a; self.b = b; m = a.m + b.m; l = len * b.m / m; r = len - l; y = rnd(-0.35, 0.35); y0 = y } }
    private let root: Arm; private var box = (V2(), V2())
    init() { root = Arm(196, Arm("m_bird1", 4, 40), Arm(158, Arm("m_star", 2.9, 30), Arm(112, Arm("m_round", 2.6, 34), Arm(76, Arm("m_drop", 1.6, 20), Arm("m_bird2", 2.1, 34), 44), 38), 36), 66); super.init("mobile", .sky) }
    private var o: V2 { [seat.x + seat.w * 0.835, seat.y] }
    override func area(_ s: V2) -> (V2, V2) { (o - [250, 40], [510, 450]) }
    override func step(_ dt: Float) { func go(_ q: Arm, _ x: Float, _ y: Float, _ d: Float, _ s: Float) { let a = air(x, y), bar = q.a != nil; if !calm { q.w += osc(0.13 + 0.05 * Double(d), Double(d * 2.2 + s)) * 0.020 * dt }; q.w += ((bar ? a * 0.0042 : a * 0.010) * s - 0.10 * sin(q.y - q.y0) - (calm ? 0.7 : 0.20) * q.w) * dt; q.y += q.w * dt
            if let l = q.a, let r = q.b { q.th.step(dt, a * 0.010 * (q.r - q.l) / (q.l + q.r)); let k = cos(q.y); go(l, x - q.l * k, y + l.t, d + 1, -1); go(r, x + q.r * k, y + r.t, d + 1, 1) } }; go(root, o.x, o.y + 66, 0, 1) }
    override func tap() { func go(_ q: Arm, _ k: Float) { q.w += k; if let l = q.a, let r = q.b { go(l, -k * 1.3); go(r, k * 0.8) } }; go(root, 1.3) }
    override func hit(_ q: V2) -> Bool { q.x > box.0.x && q.x < box.1.x && q.y > o.y + 80 && q.y < box.1.y }
    override func draw(_ c: Easel) { var all: [(Float, () -> Void)] = [], lo = V2(1e9, 1e9), hi = V2(-1e9, -1e9)
        func go(_ q: Arm, _ x: Float, _ y: Float, _ z: Float) { let y1 = y + q.t; all.append((z, { c.cord([x, y], [x, y1], 0.8, [0.19, 0.165, 0.13, 0.72]) }))
            guard let l = q.a, let r = q.b else { let s = 1 + z / 1500, k = cos(q.y), sx = abs(k) < 0.05 ? (k < 0 ? -0.05 : 0.05) : k, bird = q.n.hasPrefix("m_bird"), ax: Float = q.n == "m_bird1" ? 0.47 : bird ? 0.45 : 0.5, ay: Float = bird ? 0.18 : 0.02, i = size(q.n)
                all.append((z + 0.1, { c.shadow(q.n, ax, ay, [x, y1], Shade(b: 4, dy: 5, dx: 3, a: 0.20), sx * s, s); c.pic(q.n, ax, ay, [x, y1], sx * s, s) })); lo = min(lo, [x - i.x / 2, y1]); hi = max(hi, [x + i.x / 2, y1 + i.y]); return }
            let k = cos(q.y), n = sin(q.y), t = q.th.x * 0.3, A = V2(x - q.l * k, y1 + 4 + t * q.l * 0.4), B = V2(x + q.r * k, y1 + 4 - t * q.r * 0.4), h = 3.5 * min(1, abs(k) * 1.4)
            all.append((z, { c.path(Easel.curve(A, [x - q.l * k * 0.45, y1 - h], [x, y1]) + Easel.curve([x, y1], [x + q.r * k * 0.45, y1 - h], B).dropFirst(), 1.7, ink(0x3a332a)); c.oval([x, y1], 2.2, 2.2, ink(0xd9a227)) })); go(l, A.x, A.y, z + q.l * n); go(r, B.x, B.y, z - q.r * n) }
        c.cord([o.x, o.y - 40], [o.x, o.y], 0.8, [0.19, 0.165, 0.13, 0.72]); go(root, o.x, o.y - 4, 0); for q in all.sorted(by: { $0.0 < $1.0 }) { q.1() }; box = (lo, hi) }
    override var pace: Int { func most(_ q: Arm) -> Float { max(abs(q.w) * max(20, q.l + q.r) / 2, max(q.a.map(most) ?? 0, q.b.map(most) ?? 0)) }; return max(calm ? 0 : 1, min(2, speed(most(root)))) }
}

// MARK: 8  turned and carved wood
private extension Easel {
    func candle(_ p: V2, _ s: Float, _ a: Float, _ k: Float, _ wind: Float) { if a < 0.02 { return }; glow(p - [0, 5 * s], 70 * s, 0.40 * a * k); hold { move(p); stretch(s, s * k); shear(-clamp(wind * 0.012, -1.1, 1.1)); fade(a)
        let l = Easel.curve([0, -15], [4.6, -8], [4, 0], [0, 0.6]) + Easel.curve([0, 0.6], [-4, 0], [-4.6, -8], [0, -15]).dropFirst().dropLast(), top = ink(0xffb347), mid = ink(0xffd989), low: Ink = [1, 0.745, 0.353, 0.55]
        fill(l) { let t = clamp(($0.y + 15) / 16, 0, 1); return t < 0.55 ? top + (mid - top) * (t / 0.55) : mid + (low - mid) * ((t - 0.55) / 0.45) }; oval([0, -4], 1.5, 3.6, ink(0xfff6dc)) } } }
/// The warm air of two candles turns the blades, slowly at first. Blown out, it runs on for a while.
final class Pyramid: Piece { private var v: Float = Trim.dusk ? 1 : 0, w: Float = Trim.dusk ? 0.3 : 0, a: Float = 0.4, s = Lean(4, 0.12, 0.25)
    init() { super.init("pyramid", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-112, 0, 82, 82, 214) }
    private var p: V2 { seat.at(-112) }
    override func step(_ dt: Float) { v += ((dusk ? 1 : 0) - v) * min(1, dt * 4); let to = calm ? 0 : v * 0.62; w += (to - w) * (to > w ? 0.35 : 0.22) * dt; a = whole(a + w * dt); s.step(dt, seat.ax) }
    override func hit(_ q: V2) -> Bool { let d = q - p; return abs(d.x) < 82 && d.y < 0 && d.y > -214 && (d.y < -190 || abs(d.x) < 34 - d.y * -0.10 + 30) }
    override func tap() { Trim.shared.toggleLights() }
    override func draw(_ c: Easel) { let i = size("frame"); c.move(p); c.turn(s.s.x * 0.4); let o = V2(-i.x / 2, 2 - i.y); c.shadow("frame", 0.5, 1, [2, 2], Shade(b: 6, dy: 4, a: 0.30)); c.pic("frame", 0.5, 1, [0, 2])
        let ring = ([("w_shepherd", 0), ("w_sheep", 0.95), ("w_tree", 2.05), ("w_angel", 3.2), ("w_tree2", 4.45), ("w_sheep", 5.35)] as [(String, Float)]).map { ($0.0, cos($0.1 - a), sin($0.1 - a)) }.sorted { $0.2 < $1.2 }
        for (n, x, z) in ring { let q = o + [81.5 + x * 37, 163 + z * 8.5], k = 1 + 0.05 * z, f = clamp(z * 5, -1, 1), sx = n == "w_sheep" ? (abs(f) < 0.1 ? 0.1 : f) : 1; c.oval(q + [1.5, 0], size(n).x * 0.42 * k, 2.4, [0.27, 0.17, 0.08, 0.30]); c.pic(n, 0.5, 0.99, q, sx * k, k) }
        c.patch("frame", o, ([31, 53], [41.2, 53], [16, 177.4], [27, 177.4])); c.patch("frame", o, ([119.6, 53], [129.8, 53], [134.2, 177.4], [144.4, 177.4]))                                    // the posts stand in front of the figures
        let h = o + [78.3, 3]; for A in (0..<9).map({ Float($0) * 2 * .pi / 9 - a }).sorted(by: { sin($0) < sin($1) }) { let C = cos(A), S = sin(A); func P(_ r: Float, _ k: Float, _ w: Float) -> V2 { h + [C * r - S * w * k, (S * r + C * w * k) * 0.20 - k * w * 0.42] }
            let q = [P(9, -1, 2.6), P(70, -1, 9.5), P(72, 0, 9.5), P(70, 1, 9.5), P(9, 1, 2.6)], L = 0.90 + 0.06 * C + 0.10 * S, g = q[3] - q[1], gg = max(0.01, dot(g, g)), one = V3(205, 170, 122), two = V3(226, 196, 150), three = V3(240, 214, 172)
            c.fill(q) { let t = clamp(dot($0 - q[1], g) / gg, 0, 1), m = (t < 0.5 ? one + (two - one) * (t * 2) : two + (three - two) * (t * 2 - 1)) * L / 255; return [min(1, m.x), min(1, m.y), min(1, m.z), 1] }; c.path(q + [q[0]], 0.6, [0.44, 0.31, 0.16, 0.55]) }
        c.oval(h, 9.5, 3.6, ink(0xcaa06a)); c.oval(h - [0, 2.2], 8.6, 3.1, ink(0xe4c294)); c.oval(h - [0, 6], 3.6, 3.6, ink(0x8e3b34)); c.oval(h - [1.1, 7.2], 1.2, 1.2, [1, 0.92, 0.84, 0.35])
        let e = air(p.x, p.y - 80); c.candle(o + [11, 136], 0.80, v, flicker(1), e); c.candle(o + [149.7, 136], 0.80, v, flicker(2), e) }
    override var pace: Int { calm ? 0 : abs(w) > 0.004 ? 2 : v > 0.01 ? 1 : speed(s.s.v * 100) } }
private typealias V3 = SIMD3<Float>
/// A bird split from one piece of pine. Its tail and its wings are two fans.
final class FanBird: Hung {
    init() { super.init("fan", "fan", at: 0.885, off: 18, len: 30, ax: 0.503, cw: 0, sh: Shade(b: 7, dy: 6, a: 0.26), c: 0.35, k: 1.1, turn: 0.55) }
    override func after(_ c: Easel, _ sx: Float) { guard let i = Plates.get(n) else { return }; let k = Float(i.h) / i.size.y, x = (0.44 - 0.503) * i.size.x, w = 0.13 * i.size.x; for j in 0..<3 { c.part(n, [0.44 * Float(i.w), 2 * k], [0.13 * Float(i.w), 34 * k], [x, -4 - Float(j) * 22], [w, 35]) } } }          // its string is part of the picture and only has to be longer
final class Smoker: Piece { private var q: [(p: V2, t: Float, s: Double)] = [], e: Float = 0, cy: Float = 0
    init() { super.init("smoker", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-92, 0, 36, 36, 130) }
    private var p: V2 { seat.at(-92) + [0, 1] }
    override func step(_ dt: Float) { if calm { q = []; return }; cy = (cy + dt).truncatingRemainder(dividingBy: 6.5); if cy < 3.2 { e += dt; while e > 0.03 { e -= 0.03; let i = size("smoker"); q.append((p + [30 - i.x / 2, 33 - i.y], 0, T)) } }
        for i in q.indices { q[i].t += dt; let u = q[i].t, s = Float(q[i].s.truncatingRemainder(dividingBy: 1000)); q[i].p += [(4 - 9 * exp(-u * 2.2) + sin(s * 2.1 + u * 1.7) * 7 * min(1, u * 0.7) + sin(s * 5.3 - u * 2.9) * 4 * min(1, u * 0.5) + air(q[i].p.x, q[i].p.y) * 0.75) * dt, -(9 + 17 * min(1, u)) * dt] }; q.removeAll { $0.t > 5 } }
    override func hit(_ a: V2) -> Bool { let i = size("smoker"); return Plates.get("smoker")?.solid((a.x - p.x) / i.x + 0.5, (a.y - p.y) / i.y + 1) == true }
    override func tap() { cy = 0 }
    override func left() { q = [] }
    override func draw(_ c: Easel) { c.shadow("smoker", 0.5, 1, p + [1, 0], Shade(b: 5, dy: 3, a: 0.28)); c.pic("smoker", 0.5, 1, p); let k: V3 = dusk || Trim.dark ? [0.925, 0.933, 0.95] : [0.47, 0.494, 0.54]
        for i in q.indices.dropFirst() where q[i].s - q[i - 1].s < 0.09 { let a = q[i - 1], b = q[i], u = a.t / 5, al = 0.17 * pow(1 - u, 1.4) * min(1, a.t * 5); for w in [1, 2.6] as [Float] { c.line(a.p, b.p, (1.4 + u * 9) * w * 0.6, [k.x, k.y, k.z, al], butt: u < 0.5) } } }
    override var pace: Int { calm ? 0 : 2 } }
final class Finch: Piece { private var s = Spring(1.15, 0.045)
    init() { super.init("finch", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (110, 0, 36, 40, 50) }
    private var p: V2 { seat.at(110) }
    override func step(_ dt: Float) { s.step(dt, -seat.ax * 0.004) }
    override func hit(_ q: V2) -> Bool { let i = size("finch"); return Plates.get("finch")?.solid((q.x - p.x) / i.x + 0.45, (q.y - p.y) / i.y + 0.97) == true }
    override func tap() { s.v += 1.8 }
    override func draw(_ c: Easel) { let r = s.x, q = p + [r * 14, 0]; c.shadow("finch", 0.45, 0.97, q, Shade(b: 4, dy: 3, a: 0.28), turn: r); c.pic("finch", 0.45, 0.97, q, turn: r) }
    override var pace: Int { speed(s.v * 40) } }

// MARK: 9  ink line and watercolour
private extension Easel {
    func wax(_ p: V2, _ s: Float, _ a: Float, _ k: Float, _ wind: Float) { if a < 0.02 { return }; glow(p - [0, 4 * s], 64 * s, 0.36 * a * k, 0xffc46e); hold { move(p); stretch(s, s * k); shear(-clamp(wind * 0.012, -1, 1)); fade(a)
        func leaf(_ m: Float) -> [V2] { Easel.curve([0.3, -15 * m], [3.4 * m, -9 * m], [4.4 * m, -m], [0, 0]) + Easel.curve([0, 0], [-4.4 * m, -m], [-2.6 * m, -8 * m], [0.3, -15 * m]).dropFirst().dropLast() }
        fill(leaf(1), ink(0xfbe39a)); fill(Easel.curve([0.3, -15], [3, -9], [4.2, -3], [1, -1]) + Easel.curve([1, -1], [2.2, -5], [1.6, -10], [0.3, -15]).dropFirst().dropLast(), [0.925, 0.55, 0.19, 0.75]); fill(leaf(0.45), ink(0xfff8df)); let l = leaf(1); path(l + [l[0]], 0.8, [0.47, 0.24, 0.086, 0.8]) } } }
/// Apples and gingerbread on a string. Both ends are tied, the middle swings.
final class Garland: Plant { init() { super.init("garland", "h_garland", .sky, ax: 0.5, f: 0.9, z: 0.09) }
    override var root: V2 { [seat.x + min(seat.w * 0.735, seat.w - 176 - 305), seat.y + 34] }
    override func area(_ s: V2) -> (V2, V2) { (root - [290, 74], [580, 225]) }
    override func off(_ s: Float) -> Float { a.x * 0.62 * pow(s, 1.2) + b.x * 0.5 * s * (s - 0.6) * 2 }
    override func hit(_ q: V2) -> Bool { let p = root, u = (q.x - p.x) / 235; return abs(u) < 1 && abs(q.y - (p.y + 18 + 72 * (1 - u * u))) < 26 }
    override func draw(_ c: Easel) { let q = root; for d in [-222, 222] as [Float] { c.cord([q.x + d, q.y - 74], [q.x + d + (d < 0 ? 2 : -2), q.y + 9], 1.5, ink(0xa8433a)) }; super.draw(c) } }
final class HomeDog: Sleeper { init() { super.init("dog", "h_dog", .ledge, amp: 0.022, sp: 1.45, sh: Shade(b: 3, dy: 2, a: 0.20)) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (108, 0, 68, 68, 52) }
    override var foot: V2 { seat.at(108) + [0, 2] } }
final class LuciaCrown: Hat { private var l = ([2, 1, 3, 0, 4] as [Float]).map { Lit(0.4 + $0 * 0.4) }
    init() { super.init("lucia", "h_lucia", sink: 12, e: 0.10, sh: Shade(b: 3, dy: 2, a: 0.24)) }
    override func step(_ dt: Float) { super.step(dt); for i in l.indices { l[i].step(dt, dusk) } }
    override func over(_ c: Easel, _ b: V2, _ k: Float, _ s: Float) { let i = size(n) * k, o = b - [i.x / 2, i.y], d = i.x / 853; for (j, q) in ([[187, 92], [327, 62], [452, 5], [615, 68], [730, 100]] as [V2]).enumerated() { c.wax(o + q * d + [0, 1], 0.52 * k, l[j].v, flicker(Double(j)), air(b.x, b.y - 50)) } }
    override var pace: Int { max(super.pace, l.contains { $0.v > 0.01 && $0.v < 0.97 } ? 2 : l[0].v > 0.01 && !calm ? 1 : 0) } }
/// A candle in a clip, on the corner of a window as on a branch.
final class CandleClip: Piece { private var l = Lit(0.5), s = Lean(5, 0.10, 0.3)
    init() { super.init("clip", .ledge) }
    override var over: Bool { true }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (-15, 0, 16, 0, 60) }
    private var p: V2 { [seat.x + seat.w - 15, seat.y - 46] }
    override func step(_ dt: Float) { l.step(dt, dusk); s.step(dt, seat.ax) }
    override func hit(_ q: V2) -> Bool { let i = size("h_clip"), d = q - p; return Plates.get("h_clip")?.solid(d.x / i.x, d.y / i.y) == true }
    override func covers(_ q: V2) -> Bool { q.x > p.x - 6 && q.x < p.x + 40 && q.y > seat.y && q.y < p.y + 90 }
    override func tap() { Trim.shared.toggleLights() }
    override func draw(_ c: Easel) { c.move(p + [8, 72]); c.turn(s.s.x * 0.6); c.shadow("h_clip", 0, 0, [-8, -72], Shade(b: 3, dy: 2.5, a: 0.22)); c.pic("h_clip", 0, 0, [-8, -72]); c.wax([25.9, -70.4], 0.86, l.v, flicker(1), air(p.x, p.y)) }
    override var pace: Int { max(speed(s.s.v * 60), l.v > 0.01 && l.v < 0.97 ? 2 : l.v > 0.01 && !calm ? 1 : 0) } }

// MARK: 10  people from a painting of 1625
private let small: Float = 0.76
private extension Easel { func foot(_ p: V2, _ rx: Float, _ ry: Float = 1.9) { oval(p, rx, ry, [0.15, 0.133, 0.118, 0.20]) } }
/// The edge of the window is the ice. One push, a long glide, another push.
final class Skaters: Piece { private struct One { let n: String, f: Float, m: Float; var x: Float, d: Float, p: Float, v: Float, sx: Float, h: Float = 0, k: Float = 0, r: Float = 0 }
    private var s: [One] = [("a_pair", 0.72, -1, -1, 52, 0), ("a_dance", 0.30, 1, 1, 34, 0.8), ("a_boy", 0.90, -1, -1, 66, 1.2), ("a_dog", 0.52, -1, 1, 74, 0.3)].map { One(n: $0.0, f: $0.2, m: $0.4, x: $0.1, d: $0.3, p: $0.5, v: $0.4 * 0.6, sx: $0.3) }, set = false, c: Int?
    init() { super.init("skaters", .ledge) }
    override var roams: Bool { true }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, 0.5, 170, 170, 80) }
    override func left() { if set { set = false; for i in s.indices { s[i].x /= max(1, seat.w) } } }                       // on the next window they are spread out in the same way
    override func step(_ dt: Float) { if !set { set = true; for i in s.indices { s[i].x *= seat.w } }
        for i in s.indices { var o = s[i], hw = size(o.n).x * small * 0.5 + 6; hw = min(hw, seat.w / 2); let dog = o.n == "a_dog"; defer { s[i] = o }; if calm { o.x = clamp(o.x, hw, seat.w - hw); continue }
            o.p += dt; if o.p > (dog ? 0.7 : 1.7) { o.p = 0; if o.h == 0 { o.k = o.m * rnd(0.8, 1.15) } }; if o.k > 0 { let a = min(o.k, o.m * 4 * dt); o.v += a; o.k -= a }; o.v *= exp(-(dog ? 1.5 : 0.62) * dt)
            if o.h > 0 { o.h -= dt; o.v = 0; o.x = clamp(o.x, hw - 6, seat.w - hw + 6); if o.h <= 0 { o.h = 0; o.k = o.m } } else { o.x += (o.v * o.d - clamp(seat.vx, -900, 900) * 0.10) * dt; if o.x < hw && o.d < 0 || o.x > seat.w - hw && o.d > 0 { o.d *= -1; o.v = 0; o.k = 0; o.h = dog ? rnd(0.3, 3) : rnd(0.4, 1.4) }; o.x = clamp(o.x, hw - 6, seat.w - hw + 6) }
            o.sx += clamp(o.d - o.sx, -7 * dt, 7 * dt); let to = (o.k > 0 ? 0.045 : -0.012) * o.d * min(1, o.v / o.m); o.r += (to - o.r) * min(1, dt * 7.5) } }
    private func foot(_ o: One) -> V2 { let x = seat.x + o.x; return [x, seat.y - floor(x)] }
    private func which(_ q: V2) -> Int? { s.indices.last { let p = foot(s[$0]), i = size(s[$0].n) * small; return Plates.get(s[$0].n)?.solid((q.x - p.x) / i.x * (s[$0].d * s[$0].f) + 0.5, (q.y - p.y) / i.y + 1) == true } }
    override func hit(_ q: V2) -> Bool { c = which(q); return c != nil }
    override func tap() { if let c { s[c].h = 0; s[c].k = s[c].m * 2.4 } }
    override func draw(_ e: Easel) { for o in s { let p = foot(o), hop: Float = o.n == "a_dog" && o.v > 12 ? abs(sin(o.p * 4.5)) * 4 : 0, k = (abs(o.sx) < 0.1 ? (o.sx < 0 ? -0.1 : 0.1) : o.sx) * o.f * small; e.foot(p + [2, 1.2], size(o.n).x * small * 0.36); e.pic(o.n, 0.5, 1, p + [0, 2 - hop], turn: o.r, k, small) } }
    override var pace: Int { calm ? 0 : 2 } }
/// Kolf, half ice hockey and half golf. Now and then the ball gets away.
final class Kolf: Piece { private var b: (p: V2, v: V2, t: Float, r: Float, hit: Bool)?, sw: Float = 0, n: Float = 9
    init() { super.init("kolf", .ledge) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, 0.52, 66, 60, 84) }
    private var p: V2 { seat.part(0.52) }
    private func go() { if let b, b.t < 3 { return }; sw = 1; b = (p + [34, 0], .zero, -0.22, 0, false) }
    override func step(_ dt: Float) { if !calm { n -= dt; if n < 0 { n = rnd(45, 80); go() } }; sw = max(0, sw - dt * 2.2); guard var q = b else { return }; q.t += dt
        if q.t > 0 { if !q.hit { q.hit = true; q.v.x = 250 }; q.v.y += 1700 * dt; q.p += q.v * dt; if q.v.y > 0, let y = Trim.land(q.p, q.v.y * dt + 1) { q.p.y = y; if q.v.y > 140 { q.v.y *= -0.42 } else { q.v.y = 0; q.v.x *= exp(-0.55 * dt) } }; q.r += q.v.x * dt / 3 }; b = q.t > 9 ? nil : q }
    override func hit(_ q: V2) -> Bool { abs(q.x - p.x) < 62 && q.y < p.y && q.y > p.y - 82 }
    override func tap() { go() }
    override func left() { b = nil; sw = 0 }
    override func draw(_ c: Easel) { let r: Float = sw > 0 ? -0.12 * sin(sw * 2 * .pi) : 0; for (n, x, q) in [("a_kolf2", -44, 0), ("a_kolf", 10, r)] as [(String, Float, Float)] { c.foot(p + [x + 2, 1.2], size(n).x * small * 0.38); c.pic(n, 0.5, 1, p + [x, 2], turn: q, (n == "a_kolf" ? -1 : 1) * small, small) }
        if let b { c.hold { c.fade(clamp((9 - b.t) * 1.5, 0, 1)); c.oval(b.p + [1, 0.6], 3.2, 1.2, [0.12, 0.1, 0.09, 0.25]); let m = b.p - [0, 3]; c.oval(m, 3.4, 3.4, ink(0x7b6a4d)); c.oval(m, 2.7, 2.7, ink(0xe9e0cc)); c.path((0...6).map { let a = b.r + Float($0) / 3; return m + V2(cos(a), sin(a)) * 1.6 }, 0.7, ink(0x7b6a4d)) } } }
    override var pace: Int { b.map { $0.t < 0 || length($0.v) > 40 ? 3 : 2 } ?? (sw > 0 ? 2 : 0) } }
final class Sledge: Standee { init() { super.init("sledge", "a_sledge", at: 92, k: small, lean: Lean(3, 0.12, 0.4), turn: 0.3, kick: 0.5, sh: Shade(b: 3, dy: 2, a: 0)) }
    override func draw(_ c: Easel) { c.foot(foot + [3, 1.2], size(n).x * small * 0.42, 2.4); c.pic(n, 0.5, 1, foot + [0, 2], turn: s.s.x * far, k, k) } }
