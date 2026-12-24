// What all decorations have in common: where they are, how they swing, bend, lean and fall. The ten schools are in TrimPieces.swift.
import simd

/// The ledge a decoration stands on, or the point it hangs from. `floor` says how high the snow lies at a place on the screen.
struct Seat { var x: Float = 0, y: Float = 0, w: Float = 600, h: Float = 400, vx: Float = 0, ax: Float = 0, lift: Float = 0, k: Float = 1
    /// A place on the ledge, counted from its left end, or from the right one if u is negative.
    func at(_ u: Float) -> V2 { [x + (u < 0 ? w + u : u), y - lift] }
    func part(_ u: Float) -> V2 { [x + w * u, y - lift] } }

class Piece {
    enum Place { case sky, ground, ledge, dock }                                            // hangs above the desk, stands at its lower edge, stands on a window, sits on an icon of the Dock
    let id: String, place: Place; var seat = Seat(), host: Int?, shown: Float = 0, veil: Float = 1, since = 0.0, lost = 0.0, floor: (Float) -> Float = { _ in 0 }
    init(_ id: String, _ p: Place) { self.id = id; place = p }

    /// On a window: where along it, and how much it needs to the left, to the right and above. roams: it uses the whole edge.
    var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { (0, 0.5, 60, 60, 80) }
    var roams: Bool { false }
    /// It hangs over the front of the window, so it lies on top of the snow.
    var over: Bool { false }
    /// On the desk: the part of the screen it can reach, for a screen of this size.
    func area(_ s: V2) -> (V2, V2) { ([0, 0], [100, 100]) }
    func step(_ dt: Float) {}
    func draw(_ c: Easel) {}
    /// Things that lie behind everything else this piece paints, on other pieces too.
    func hit(_ p: V2) -> Bool { false }
    func grab(_ p: V2) {}
    func drag(_ p: V2) {}
    func drop() {}
    func tap() {}
    /// Its window is gone, and what was in the air around it goes too.
    func left() {}
    /// It covers something the pointer wants to get at.
    func covers(_ p: V2) -> Bool { false }
    /// How often it wants to be painted: 0 it is still, 1 a few times a second, 2 thirty times, 3 every frame.
    var pace: Int { 0 }
    func speed(_ v: Float) -> Int { let a = abs(v); return a > 70 ? 3 : a > 5 ? 2 : a > 0.8 ? 1 : 0 }                        // from points per second

    var T: Double { Trim.clock }
    var calm: Bool { Trim.calm }
    var dusk: Bool { Trim.dusk }
    /// The time in steps, for things that move like a film made by hand. It begins again when every wave that counts in tenths does, so nothing jumps.
    func beat(_ n: Double) -> Float { Float((T.truncatingRemainder(dividingBy: 2000 * .pi) * n).rounded(.down) / n) }
    func osc(_ w: Double, _ s: Double = 0) -> Float { Float(sin(T * w + s)) }
    func size(_ n: String) -> V2 { Plates.get(n)?.size ?? [1, 1] }
    func air(_ x: Float, _ y: Float) -> Float { calm ? 0 : Trim.wind([x, y]) }
    /// The point of the main screen where things hang: as far to the right as asked, but clear of the date in the menu bar.
    func beam(_ f: Float, _ off: Float = 15) -> V2 { [seat.x + min(seat.w * f, seat.w - 176 - off), seat.y] }
    /// Light of one flame, never quite still.
    func flicker(_ s: Double = 0) -> Float { calm ? 1 : 1 + 0.05 * osc(9.1, s) + 0.035 * osc(17.3, s * 2.1) + 0.03 * osc(5.3, s * 0.7) }
}
func clamp(_ v: Float, _ a: Float, _ b: Float) -> Float { max(a, min(b, v)) }
func mix(_ a: Float, _ b: Float, _ t: Float) -> Float { a + (b - a) * t }
/// What turns for days stays a small number, or it would come to a stop.
func whole(_ a: Float) -> Float { a.truncatingRemainder(dividingBy: 2 * .pi) }

/// A weight on a string of length L. Gravity is chosen so that a hundred and fifty points swing in a little over a second.
struct Pend { let L: Float; var c: Float = 0.55, k: Float = 1, most: Float = 1.25, th: Float = 0, om: Float = 0; static let G: Float = 4300
    init(_ l: Float, c: Float = 0.55, k: Float = 1, most: Float = 1.25) { L = l; self.c = c; self.k = k; self.most = most }
    mutating func step(_ dt: Float, _ wind: Float) { om += (-(Pend.G / L) * sin(th) - c * om + k * wind * 3.2 / L * cos(th)) * dt; th = clamp(th + om * dt, -most, most) }
    mutating func pull(_ dt: Float, _ g: V2, _ o: V2) { let t = clamp(-atan2(g.x - o.x, max(20, g.y - o.y)), -most, most), was = th; th += (t - th) * min(1, dt * 18); om = om * 0.7 + 0.3 * (th - was) / dt }
}
struct Spring { let w: Float, z: Float; var x: Float = 0, v: Float = 0
    init(_ f: Float, _ z: Float) { w = 2 * .pi * f; self.z = z }
    mutating func step(_ dt: Float, _ f: Float = 0) { v += (-w * w * x - 2 * z * w * v + f) * dt; x += v * dt }
    var still: Bool { abs(v) < 0.002 && abs(x) < 0.001 } }
/// Something that stands on a ledge: pushed over a little when the ledge moves, and rights itself.
struct Lean { var s: Spring; let k: Float; init(_ f: Float, _ z: Float, _ k: Float) { s = Spring(f, z); self.k = k }
    mutating func step(_ dt: Float, _ ax: Float, _ wind: Float = 0) { s.step(dt, k * (-ax * 0.02 + wind * 0.02)); s.x = clamp(s.x, -0.35, 0.35) } }
/// A light that comes on a moment after dusk.
struct Lit { let late: Float; var v: Float = 0, t: Float = 0; init(_ d: Float = 0) { late = d }
    mutating func step(_ dt: Float, _ on: Bool) { t = on ? t + dt : 0; v += ((on && t > late ? 1 : 0) - v) * min(1, dt * 3.2); if !on, v < 0.002 { v = 0 } } }

/// Hangs on a cord and swings; with `turn` it also spins slowly.
class Hung: Piece {
    let n: String, ax: Float, ay: Float, len: Float, cw: Float, sh: Shade, at: Float, off: Float, film: Bool, turn: Float, hx: Float; var col: Ink, p: Pend, y = Spring(0.33, 0.09), g: V2?
    init(_ id: String, _ n: String, at: Float, off: Float = 15, len: Float, ax: Float = 0.5, ay: Float = 0, col: UInt32 = 0x8a2a28, cw: Float = 1.7, sh: Shade = Shade(b: 5, dy: 4, a: 0.26), c: Float = 0.55, k: Float = 1, film: Bool = false, turn: Float = 0, shift: Float = 0) {
        self.n = n; self.ax = ax; self.ay = ay; self.len = len; self.cw = cw; self.sh = sh; self.at = at; self.off = off; self.film = film; self.turn = turn; hx = shift; self.col = ink(col); p = Pend(len + (Plates.get(n)?.size.y ?? 100) / 2, c: c, k: k); super.init(id, .sky) }
    var pivot: V2 { beam(at, off) + [hx, 0] }
    override func area(_ s: V2) -> (V2, V2) { let i = size(n), L = len + i.y, w = max(ax, 1 - ax) * i.x, r = L * 0.95 + w + 32, up = max(40, w * 0.95 - len * 0.3 + 34); return (pivot - [r, up], [2 * r, up + simd_length(V2(L, w)) + 42]) }
    override func step(_ dt: Float) { let o = pivot, a = air(o.x, o.y + p.L * 0.7); if let g { p.pull(dt, g, o) } else { p.step(dt, a) }; if turn > 0 { y.step(dt, (a * 0.06 + p.om * 1.6) * turn) } }
    /// From the screen to the hanging thing, which knows nothing of its own swinging.
    func local(_ q: V2) -> V2 { turned(q - pivot, -p.th) }
    override func hit(_ q: V2) -> Bool { let l = local(q), i = size(n); return l.x > -ax * i.x - 2 && l.x < (1 - ax) * i.x + 2 && l.y > len - 8 && l.y < len + i.y }
    override func grab(_ p: V2) { g = p }
    override func drag(_ p: V2) { g = p }
    override func drop() { g = nil }
    override func tap() { p.om += 1.5; y.v += 5 }
    func before(_ c: Easel, _ sx: Float) {}
    func after(_ c: Easel, _ sx: Float) {}
    override func draw(_ c: Easel) { let q = film ? (p.th * 26).rounded() / 26 : p.th, sx = turn > 0 ? cos(clamp(y.x, -1.25, 1.25)) : 1
        c.move(pivot); c.turn(q); if len > 0, cw > 0 { c.cord([0, -40], [0, len + 2], cw, col) }
        c.shadow(n, ax, ay, [0, len], sh, sx); before(c, sx); c.pic(n, ax, ay, [0, len], sx); after(c, sx) }
    override var pace: Int { g != nil ? 3 : max(speed(p.om * (len + size(n).y)), turn > 0 ? speed(y.v * size(n).x / 2) : 0) }
}

/// Grows from one end, and gives way more the farther from it.
class Plant: Piece {
    let n: String, ax: Float, up: Bool; var a: Spring, b: Spring, g: Float?
    init(_ id: String, _ n: String, _ p: Place, ax: Float, up: Bool = false, f: Float = 1.05, z: Float = 0.10) { self.n = n; self.ax = ax; self.up = up; a = Spring(f, z); b = Spring(f * 2.7, z); super.init(id, p) }
    var root: V2 { .zero }
    override func step(_ dt: Float) { let p = root, h = size(n).y, v = air(p.x, p.y + (up ? -1 : 1) * h * 0.6), k: Float = up ? 1 : 1.1; a.step(dt, g == nil ? v * k * 2.2 : 0); b.step(dt, v * k * 3); if let g { a.x += (clamp(g, -70, 70) - a.x) * min(1, dt * 16); a.v *= 0.8 }
        // A twig bends only so far, also in a gust that comes while it is let go.
        if abs(a.x) > 74 { a.x = clamp(a.x, -74, 74); a.v *= -0.2 }; if abs(b.x) > 26 { b.x = clamp(b.x, -26, 26); b.v *= -0.2 } }
    func off(_ s: Float) -> Float { a.x * s * s + b.x * s * s * (s - 0.74) * 3 }
    override func hit(_ q: V2) -> Bool { let p = root, i = size(n), s = (up ? p.y - q.y : q.y - p.y) / i.y; return s > 0.1 && s < 1 && abs(q.x - p.x - off(s) - (0.5 - ax) * i.x) < i.x * 0.42 }
    private var from: Float = 0
    override func grab(_ p: V2) { from = p.x - a.x; g = a.x }
    override func drag(_ p: V2) { g = p.x - from }
    override func drop() { g = nil }
    override func tap() { a.v += 60 }
    override func draw(_ c: Easel) { c.bend(n, ax, root, up: up, off) }
    override var pace: Int { g != nil ? 3 : speed(abs(a.v) + abs(b.v)) }
}

/// Sleeps on a ledge. Only its breath moves.
class Sleeper: Piece {
    let n: String, amp: Float, sp: Double, film: Bool, sh: Shade, ay: Float; var poke = -9.0, flip = false
    init(_ id: String, _ n: String, _ p: Place, amp: Float = 0.016, sp: Double = 1.6, film: Bool = false, ay: Float = 0.99, sh: Shade = Shade(b: 3, dy: 2, a: 0.26)) { self.n = n; self.amp = amp; self.sp = sp; self.film = film; self.sh = sh; self.ay = ay; super.init(id, p) }
    var foot: V2 { .zero }
    override func hit(_ q: V2) -> Bool { let p = foot, i = size(n); return Plates.get(n)?.solid((q.x - p.x) / i.x * (flip ? -1 : 1) + 0.5, (q.y - p.y) / i.y + ay) == true }
    override func tap() { poke = T }
    override func draw(_ c: Easel) { let t = film ? Double(beat(11)) : T, w = T - poke, k: Float = w < 0.6 ? 0.05 * Float(sin(w / 0.6 * .pi)) : 0, b = calm ? 1 : 1 + amp * Float(sin(t * sp)) - k
        c.shadow(n, 0.5, ay, foot, sh, flip ? -1 : 1, b); c.pic(n, 0.5, ay, foot, flip ? -1 : 1, b) }
    override var pace: Int { calm ? 0 : T - poke < 0.7 ? 2 : 1 }
}

/// Stands still, and rocks when its window is moved.
class Standee: Piece {
    let n: String, ax: Float, ay: Float, u: Float, far: Float, k: Float, wind: Float, sh: Shade, kick: Float, part: Float; var s: Lean
    init(_ id: String, _ n: String, at u: Float, part: Float = 0, ax: Float = 0.5, ay: Float = 1, k: Float = 1, lean: Lean, turn: Float = 1, wind: Float = 0, kick: Float = 1.6, sh: Shade) { self.n = n; self.ax = ax; self.ay = ay; self.u = u; self.part = part; self.k = k; far = turn; s = lean; self.wind = wind; self.kick = kick; self.sh = sh; super.init(id, .ledge) }
    var foot: V2 { seat.at(u) }
    override var need: (u: Float, part: Float, l: Float, r: Float, up: Float) { let i = size(n) * k; return (u, part, i.x * ax, i.x * (1 - ax), i.y * ay) }
    override func step(_ dt: Float) { let p = foot; s.step(dt, seat.ax, air(p.x, p.y - 55) * wind) }
    override func hit(_ q: V2) -> Bool { let p = foot, i = size(n) * k; return Plates.get(n)?.solid((q.x - p.x) / i.x + ax, (q.y - p.y) / i.y + ay) == true }
    override func tap() { s.s.v += kick }
    override func draw(_ c: Easel) { let r = s.s.x * far; c.shadow(n, ax, ay, foot + [0, 1], sh, turn: r, k, k); c.pic(n, ax, ay, foot + [0, 1], turn: r, k, k) }
    override var pace: Int { speed(s.s.v * size(n).y) }
}

/// Sits on an icon of the Dock and grows with it. It cannot be clicked: the icon can.
class Hat: Piece {
    let n: String, ax: Float, sink: Float, e: Float, g: Float, q: Float, sh: Shade; var y: Float = -46, v: Float = 0, rest = false, sq = Spring(3.2, 0.22), rot: Float = 0, awake = true
    init(_ id: String, _ n: String, sink: Float = 7, ax: Float = 0.5, e: Float = 0.12, g: Float = 2600, grid q: Float = 0, sh: Shade = Shade(b: 3, dy: 2, a: 0.30)) { self.n = n; self.ax = ax; self.sink = sink; self.e = e; self.g = g; self.q = q; self.sh = sh; super.init(id, .dock) }
    /// The icon starts to jump, or the hat has just come to this one.
    func toss(_ up: Float = 0) { if up > 0 { v = -up; y = min(y, -0.5) } else { y = -60; v = 0 }; rest = false }
    override func step(_ dt: Float) { if calm { y = 0; v = 0; rest = true }; if !rest { v += g * dt; y += v * dt; if y > 0 { y = 0; if v > 90 { sq.v -= v * 0.004; v *= -e } else { v = 0; rest = true } } }; sq.step(dt); awake = !rest || !sq.still }
    /// Where it sits, and how much larger the icon is than one of sixty-two points.
    var base: (p: V2, k: Float) { let k = seat.k; return ([seat.x, seat.y + sink * k + (q > 0 ? (y / q).rounded() * q : y) * k], k) }
    func under(_ c: Easel, _ b: V2, _ k: Float) {}
    func over(_ c: Easel, _ b: V2, _ k: Float, _ s: Float) {}
    override func draw(_ c: Easel) { let (b, k) = base, s = 1 + clamp(sq.x, -0.3, 0.3); c.shadow(n, ax, 1, b, sh, turn: rot, k, k * s); under(c, b, k); c.pic(n, ax, 1, b, turn: rot, k * (2 - s) * 0.5 + k * 0.5, k * s); over(c, b, k, s) }
    override var pace: Int { !rest ? 3 : awake ? 2 : 0 }
}

extension Easel {
    // The overloads the schools use most: a picture that is only widened or narrowed.
    func pic(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, _ sx: Float, _ sy: Float = 1) { pic(n, ax, ay, p, turn: 0, sx, sy) }
    func shadow(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, _ s: Shade, _ sx: Float, _ sy: Float = 1) { shadow(n, ax, ay, p, s, turn: 0, sx, sy) }
}
