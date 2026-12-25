// How a bank gives way when too much has piled up. It never breaks off as one block with an upright cut: it creeps, and it comes down bit by bit.
//   Over the front: the snow glides forward, fastest in the middle and not at all at the sides, and hangs out over the edge. What hangs too far crumbles off in small pieces and powder. A shallow hollow is left.
//   Along the ledge: the snow runs towards the nearer end, the faster the closer it is, and trickles over it. What stays behind is a long gentle slope.
import simd

/// One such movement. `side` is 0 over the front, -1 or 1 along the ledge to that end; `at` is the column it starts from, `deep` how much goes over the front, or how fast it runs along.
struct Slide { var at: Float, left: Float, right: Float, deep: Float, time: Float, side = 0, age: Float = 0; let salt = Double.random(in: 0...900) }

extension Bank {
    /// Where the bank has become too heavy for its hold, if anywhere, how it will move there, and how much too heavy it is.
    func overload(_ T: Float) -> (slide: Slide, load: Float)? {
        let n = h.count, hold = hold(T); guard n > 30 else { return nil }
        var worst: Float = 1, at = -1; for i in 0..<n where open[i] { let s = strain(i, hold); if s > worst { worst = s; at = i } }; if at < 0 { return nil }
        let big = min(1.7, worst.squareRoot())
        if let e = [(-1, at), (1, n - 1 - at)].filter({ $0.1 < (id == Bank.dock ? n : 160) && reach(at, $0.0, $0.1) == Float($0.1) }).min(by: { $0.1 < $1.1 }), id == Bank.dock || rnd(0, 1) < 1 - 0.75 * smooth(25, 150, Float(e.1)) {
            let back = reach(at, -e.0, Int(rnd(26, 74) * big)), all = Float(e.1) + back
            return (Slide(at: Float(at) - Float(e.0) * back, left: e.0 < 0 ? all : 0, right: e.0 > 0 ? all : 0, deep: rnd(34, 56) * big, time: rnd(3, 4.6), side: e.0), worst)
        }
        if id == Bank.dock { return nil }                                                                   // the front of the Dock is glass, and its icons stand there
        return (front(at, rnd(20, 50) * big, h[at] * rnd(0.5, 0.78), rnd(1.7, 2.9)), worst)
    }
    /// Now and then a little runs over the front long before the whole gets too heavy.
    func trickle(_ T: Float) -> Slide? {
        let i = Int.random(in: 0..<h.count); guard id != Bank.dock, h.count > 30, open[i], strain(i, hold(T)) > 0.55 else { return nil }; return front(i, rnd(5, 13), rnd(1.4, 3.4), rnd(0.8, 1.5)) }
    private func front(_ at: Int, _ w: Float, _ deep: Float, _ time: Float) -> Slide {
        func far(_ way: Int) -> Float { let want = w * rnd(0.7, 1.3), k = reach(at, way, Int(want)), end = way < 0 ? at : h.count - 1 - at; return Int(k) == end ? max(want, k + 1) : k + 1 }      // it may run out over the end, but not under another window
        return Slide(at: Float(at), left: far(-1), right: far(1), deep: deep, time: time) }
    private func reach(_ at: Int, _ way: Int, _ most: Int) -> Float { var k = 0; while k < most, open.indices.contains(at + way * (k + 1)), open[at + way * (k + 1)] { k += 1 }; return Float(k) }

    /// Move everything on that has begun.
    func slide(_ dt: Float, _ out: inout [Spill]) {
        if slides.isEmpty { return }; let n = h.count; awake = max(awake, 0.31); for i in 0..<n { glide[i] = 0; if sink[i] > h[i] { sink[i] = max(0, h[i]) } }                 // thaw or the pointer may have taken some of what hung there
        for k in slides.indices { let was = slides[k].age; slides[k].age += dt; let s = slides[k]
            if s.side != 0 {
                let long = max(s.left, s.right), go = s.deep * smooth(0, 1.1, s.age) * (1 - smooth(s.time - 1.4, s.time, s.age)); if s.age > s.time { slides[k].time = -1; continue }
                for i in 0..<n where (Float(i) - s.at) * Float(s.side) > -12 { broken[i] = 1 }                             // where it tears loose there is no wall either
                for i in 0..<n { let r = (Float(i) - s.at) * Float(s.side) / long; guard r > 0, h[i] > 0.4 else { continue }
                    glide[i] = Float(s.side) * go * pow(min(1, r), 1.25) * smooth(0.8, 6.5, h[i]) * Float(0.86 + 0.3 * noise(Double(i) / 11 - Double(s.age) * 0.7, id &+ 61)) }
                // Loose grains hop along on top.
                for _ in 0..<3 { let i = Int(s.at + Float(s.side) * long * rnd(0.3, 1).squareRoot()); if h.indices.contains(i), open[i], abs(glide[i]) > 9, rnd(0, 1) < dt * 14 { out.append(Spill(x: Float(i) * 2, area: take(i, 1, rnd(0.1, 0.4)), vel: [glide[i] * rnd(1.2, 2.4) + vel.x, rnd(10, 46)], blown: true)) } }
                continue
            }
            let a = max(0, Int(s.at - s.left)), b = min(n - 1, Int(s.at + s.right)); if a > b { slides[k].time = -1; continue }
            func part(_ t: Float) -> Float { let x = max(0, min(1, t / s.time)); return x * x * (3 - 2 * x) }
            for i in a...b { let d = Float(i) - s.at, q = d / (d < 0 ? s.left : s.right), w = max(0, 1 - q * q), late = abs(d) * 0.011
                let g = s.deep * w * w * Float(0.84 + 0.3 * noise(Double(i) / 8 + s.salt, id)) * (part(s.age - late) - part(was - late)); if g <= 0 { continue }
                sink[i] = max(sink[i], min(sink[i] + g, h[i] - 1.3)); let k = 1 - 0.8 * w * dt; bond[i] *= k; crust[i] *= k }
            loosen(a - 6, b + 6, 0.8)
            let over = s.age > s.time + 0.011 * max(s.left, s.right)
            // A piece that hangs out far enough goes. Its middle hangs furthest, so it takes a rounded bite.
            for _ in 0..<times(dt * Float(b - a + 1) * 0.34 * (1.3 - Bank.fine)) { let j = Int.random(in: a...b), w = Int.random(in: 3...10), hang = sink[j]; guard open[j], hang > rnd(1.6, 2.2 + Float(w) * 0.6) else { continue }
                out.append(Spill(x: Float(j) * 2, area: take(j, w, hang * rnd(0.7, 1)), vel: [rnd(-9, 9) + vel.x, -rnd(4, 30)], lip: true, size: [Float(w) * 3, hang], low: hang * 0.6)) }
            for _ in 0..<times(dt * Float(b - a + 1) * (over ? 0.9 : 0.3 + 0.7 * Bank.fine)) { let j = Int.random(in: a...b), hang = sink[j]; guard open[j], hang > 0.3 else { continue }
                out.append(Spill(x: Float(j) * 2 + rnd(-3, 3), area: take(j, 2, min(hang, rnd(0.2, 0.9))), vel: [rnd(-12, 12) + vel.x, -rnd(0, 24)], lip: true, low: hang)) }
            if over, finishFront(a...b, dt, &out) { slides[k].time = -1 }
            if b - a > 4 { for _ in 0..<2 { var p = sink[a]; for i in (a + 1)..<b { let c = sink[i]; sink[i] = min(max(0, h[i]), c + 0.2 * ((p + sink[i + 1]) / 2 - c)); p = c } } }          // the rim that hangs out is soft and has no points
            stir(a, b)
        }
        slides.removeAll { $0.time < 0 }; if slides.isEmpty { for i in 0..<n { glide[i] = 0 } }
    }
    /// Pick the last crumbs' origin in proportion to what each visible
    /// column actually shed. A dry interval cannot win this sample.
    private func finishFront(_ range: ClosedRange<Int>, _ interval: Float, _ out: inout [Spill]) -> Bool {
        var left: Float = 0, visible: Float = 0
        var source: Int?, drop: Float = 0
        func shed(_ column: Int, _ fraction: Float) {
            let depth = min(h[column], sink[column] * fraction)
            guard depth > 0 else { return }
            let mass = depth * den[column] / Bank.fresh * 2
            if open[column], seen[column] > 0.5 {
                visible += mass
                if rnd(0, visible) <= mass {
                    source = column
                    drop = sink[column]
                }
            }
            crumbs += mass
            h[column] -= depth
            sink[column] -= depth
        }
        for column in range {
            shed(column, min(1, interval * 1.6))
            left = max(left, sink[column])
        }
        if left < 0.25 {
            for column in range {
                shed(column, 1)
            }
        }
        if let source, crumbs > 3 {
            out.append(Spill(x: Float(source * 2), area: crumbs, vel: [vel.x, 0], lip: true, low: drop))
            crumbs = 0
        }
        return left < 0.25
    }

    private func times(_ x: Float) -> Int { Int(x) + (rnd(0, 1) < x - x.rounded(.down) ? 1 : 0) }
    /// A rounded bite of what hangs over the edge, or, where nothing hangs, off the top. Returns it as fresh snow.
    private func take(_ c: Int, _ w: Int, _ deep: Float) -> Float {
        var s: Float = 0; for i in max(0, c - w)...min(h.count - 1, c + w) { let q = Float(i - c) / Float(w + 1), g = min(h[i], sink[i] > 0 ? sink[i] : h[i] * 0.2, deep * (1 - q * q)); s += g * den[i] / Bank.fresh * 2; h[i] -= g; sink[i] = max(0, sink[i] - g) }
        return s }
    /// Nobody will see how it ends: it all lies as it lay before.
    func level() { slides = []; for i in sink.indices { sink[i] = 0; glide[i] = 0 } }
}
