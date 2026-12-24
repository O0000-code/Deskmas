// The air in front of the desk: a coarse grid of the Navier-Stokes equations, solved the stable way (Stam 1999).
// Windows that move and a fast pointer push it; flakes and powder ride on it.
import simd

final class Air {
    let nx: Int, ny: Int, n: Int, cell: Float = 26
    private typealias Field = UnsafeMutablePointer<Float>
    private var u: Field, v: Field, a: Field, b: Field, p: Field, d: Field, w: Field

    init(_ W: Float, _ H: Float) {
        nx = Int(W / cell) + 5; ny = Int(H / cell) + 5; n = nx * ny
        let n = n
        func field() -> Field { let f = Field.allocate(capacity: n); f.initialize(repeating: 0, count: n); return f }
        u = field(); v = field(); a = field(); b = field(); p = field(); d = field(); w = field()
    }
    deinit { for f in [u, v, a, b, p, d, w] { f.deallocate() } }

    @inline(__always) private func at(_ f: Field, _ x: Float, _ y: Float) -> Float {
        let X = min(max(x, 0), Float(nx) - 1.001), Y = min(max(y, 0), Float(ny) - 1.001)
        let i = Int(X), j = Int(Y), s = X - Float(i), t = Y - Float(j), k = j * nx + i
        return (f[k] * (1 - s) + f[k + 1] * s) * (1 - t) + (f[k + nx] * (1 - s) + f[k + nx + 1] * s) * t
    }
    /// Wind at a point of the screen, in points per second.
    func wind(_ q: V2) -> V2 { let x = q.x / cell + 2, y = q.y / cell + 2; return x.isFinite && y.isFinite ? [at(u, x, y), at(v, x, y)] : .zero }

    func still() { for i in 0..<(nx * ny) { u[i] = 0; v[i] = 0 } }
    func push(_ q: V2, _ vel: V2, radius: Float, _ k: Float) {
        let r = max(1, radius / cell), x = q.x / cell + 2, y = q.y / cell + 2
        guard x > -9, y > -9, x < Float(nx) + 9, y < Float(ny) + 9 else { return }
        let j0 = max(1, Int(y - r * 2)), j1 = min(ny - 2, Int(y + r * 2) + 1), i0 = max(1, Int(x - r * 2)), i1 = min(nx - 2, Int(x + r * 2) + 1)
        guard j0 <= j1, i0 <= i1 else { return }                       // off the screen
        for j in j0...j1 { for i in i0...i1 {
            let dx = Float(i) - x, dy = Float(j) - y, e = min(1, k * exp(-(dx * dx + dy * dy) / (r * r))), q = j * nx + i
            u[q] += (vel.x - u[q]) * e; v[q] += (vel.y - v[q]) * e
        } }
    }

    struct Body { var x0, y0, x1, y1: Float, vel: V2 }

    func step(_ dt: Float, _ t: Double, gust: Float, _ bodies: [Body]) {
        // The weather: a slow wind that differs from place to place, and eddies that wander through it.
        func phase(_ f: Double) -> Float { Float((t * f).truncatingRemainder(dividingBy: 2 * .pi)) }
        let p1 = phase(-0.085), p2 = phase(0.247), p3 = phase(-0.13), p4 = phase(-0.209), p5 = phase(-0.428), p6 = phase(0.221)
        for i in 0..<nx { b[i] = 0.9 * wave(Float(i) / 9 * 0.8 + p4) }
        for j in 0..<ny { let y = Float(j) / 9, r1 = 1.3 * wave(y * 1.1 + p2) + p1, r2 = 2 * wave(y * 2.3) + p5, r3 = 0.5 * cowave(y * 2.9 + p6), r4 = y * 1.3 + p3
            for i in 0..<nx { let x = Float(i) / 9; a[j * nx + i] = wave(x * 1.7 + r1) * cowave(r4 + b[i]) + wave(x * 3.1 + r2) * r3 } }
        let k = min(1, dt * 0.55), g = (0.45 + 0.55 * abs(gust) / 30) * 4.5
        for j in 1..<(ny - 1) { for i in 1..<(nx - 1) { let q = j * nx + i
            u[q] += (gust + (a[q + nx] - a[q - nx]) * 19 * g - u[q]) * k
            v[q] += (-(a[q + 1] - a[q - 1]) * 13 * g - v[q]) * k } }
        for i in 0..<nx { u[i] = u[i + nx]; v[i] = v[i + nx]; let q = (ny - 1) * nx + i; u[q] = u[q - nx]; v[q] = v[q - nx] }
        for j in 0..<ny { let q = j * nx; u[q] = u[q + 1]; v[q] = v[q + 1]; u[q + nx - 1] = u[q + nx - 2]; v[q + nx - 1] = v[q + nx - 2] }

        // Moving windows drag the air along; the ledge of a still one stops the downward part.
        for o in bodies {
            let i0 = max(1, Int(max(-9999, o.x0 / cell + 2))), i1 = min(nx - 2, Int(min(9999, o.x1 / cell + 2))), j0 = max(1, Int(max(-9999, o.y0 / cell + 2))), j1 = min(ny - 2, Int(min(9999, o.y1 / cell + 2)))
            guard i0 <= i1, j0 <= j1 else { continue }
            if length(o.vel) < 20 { for i in i0...i1 { v[j0 * nx + i] *= 0.6 } } else {
                let m = min(1, dt * 14)
                for j in j0...j1 { for i in i0...i1 { let q = j * nx + i; u[q] += (o.vel.x * 0.75 - u[q]) * m; v[q] += (o.vel.y * 0.75 - v[q]) * m } }
            }
        }

        // Keep small eddies alive (vorticity confinement).
        for j in 1..<(ny - 1) { for i in 1..<(nx - 1) { let q = j * nx + i; w[q] = (v[q + 1] - v[q - 1] - u[q + nx] + u[q - nx]) * 0.5 } }
        for j in 2..<(ny - 2) { for i in 2..<(nx - 2) { let q = j * nx + i
            let gx = abs(w[q + 1]) - abs(w[q - 1]), gy = abs(w[q + nx]) - abs(w[q - nx]), l = (gx * gx + gy * gy).squareRoot() + 1e-3
            u[q] += 5.5 * dt * gy / l * w[q]; v[q] -= 5.5 * dt * gx / l * w[q] } }

        // Air does not pile up: take out the divergence.
        for q in 0..<n { p[q] *= 0.8 }
        for j in 1..<(ny - 1) { for i in 1..<(nx - 1) { let q = j * nx + i; d[q] = (u[q + 1] - u[q - 1] + v[q + nx] - v[q - nx]) * 0.5 } }
        for _ in 0..<14 { for r in 0..<2 { for j in 1..<(ny - 1) {
            var q = j * nx + 1 + (j + r) % 2; let e = j * nx + nx - 1
            while q < e { p[q] += 1.7 * ((p[q - 1] + p[q + 1] + p[q - nx] + p[q + nx] - d[q]) * 0.25 - p[q]); q += 2 } } } }
        for j in 1..<(ny - 1) { for i in 1..<(nx - 1) { let q = j * nx + i; u[q] -= (p[q + 1] - p[q - 1]) * 0.5; v[q] -= (p[q + nx] - p[q - nx]) * 0.5 } }

        // Carry the motion along with itself.
        let s = dt / cell
        for j in 0..<ny { for i in 0..<nx { let q = j * nx + i, x = Float(i) - u[q] * s, y = Float(j) - v[q] * s; a[q] = at(u, x, y); b[q] = at(v, x, y) } }
        swap(&u, &a); swap(&v, &b)
    }
}
