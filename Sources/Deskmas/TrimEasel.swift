// What the decorations are painted with: pictures, soft shadows, strokes, small shapes and light, put down one after the other as on a sheet of paper. trim.metal colours them in.
import AppKit
import Metal
import MetalKit
import simd

typealias Ink = SIMD4<Float>                                                    // red, green, blue and how much of it, not premultiplied
func ink(_ hex: UInt32, _ a: Float = 1) -> Ink { [Float(hex >> 16 & 255) / 255, Float(hex >> 8 & 255) / 255, Float(hex & 255) / 255, a] }
private func thick(_ c: Ink) -> Ink { [c.x * c.w, c.y * c.w, c.z * c.w, c.w] }

/// The same layout as in trim.metal.
struct Dab { var p = V2(), uv = V2(), c = SIMD4<Float>(), k = SIMD4<Float>() }

/// One picture of a decoration. Its size is in points; the outline is kept as well, for shadows and for the pointer.
final class Plate {
    let name: String, texture: MTLTexture, size: V2, w: Int, h: Int, mask: [UInt8]; private var shades: [Float: (MTLTexture, Float)] = [:]
    /// Pictures are drawn at 2.4 dots to the point, those made of pixels at one dot to two points.
    init?(_ n: String) {
        let crisp = FileManager.default.fileExists(atPath: resource("trim/\(n).png").path), u = resource("trim/\(n).\(crisp ? "png" : "webp")")
        guard let g = GPU.kit, let s = CGImageSourceCreateWithURL(u as CFURL, nil), let i = CGImageSourceCreateImageAtIndex(s, 0, nil) else { return nil }
        name = n; let w = i.width, h = i.height; self.w = w; self.h = h; size = crisp ? V2(Float(w), Float(h)) * 2 : V2(Float(w), Float(h)) / 2.4
        var b = [UInt8](repeating: 0, count: w * h * 4)
        guard let c = CGContext(data: &b, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h)); mask = (0..<w * h).map { b[$0 * 4 + 3] }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: !crisp); d.usage = .shaderRead
        guard let t = g.device.makeTexture(descriptor: d) else { return nil }; t.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: b, bytesPerRow: w * 4); texture = t
        if !crisp, let q = g.queue.makeCommandBuffer(), let e = q.makeBlitCommandEncoder() { e.generateMipmaps(for: t); e.endEncoding(); q.commit() }
    }
    /// Whether the picture is solid there; u and v run from 0 to 1 over it.
    func solid(_ u: Float, _ v: Float) -> Bool { u >= 0 && u < 1 && v >= 0 && v < 1 && mask[Int(v * Float(h)) * w + Int(u * Float(w))] > 40 }
    /// The outline, blurred: one dot to the point, with room around it. Painted once and kept.
    func shade(_ blur: Float) -> (MTLTexture, Float)? {
        if let s = shades[blur] { return s }; guard let g = GPU.kit else { return nil }
        let pad = Int(blur * 3) + 2, W = Int(size.x.rounded(.up)) + 2 * pad, H = Int(size.y.rounded(.up)) + 2 * pad, kx = Float(w) / size.x, ky = Float(h) / size.y; var a = [Float](repeating: 0, count: W * H), t = a
        for y in 0..<H { for x in 0..<W { var s: Float = 0; for (i, j) in [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)] as [(Float, Float)] { let u = Int((Float(x - pad) + i) * kx), v = Int((Float(y - pad) + j) * ky); if u >= 0, u < w, v >= 0, v < h, x >= pad, y >= pad { s += Float(mask[v * w + u]) } }; a[y * W + x] = s / 4 } }
        let r = Int(blur * 3), k = (0...r).map { exp(-Float($0 * $0) / (2 * blur * blur)) }, sum = k[0] + 2 * k.dropFirst().reduce(0, +)
        for (n, m, step, other) in [(W, H, 1, W), (H, W, W, 1)] { for j in 0..<m { for i in 0..<n { var s = a[j * other + i * step] * k[0]; for q in 1...max(1, r) where q < k.count { if i >= q { s += a[j * other + (i - q) * step] * k[q] }; if i + q < n { s += a[j * other + (i + q) * step] * k[q] } }; t[j * other + i * step] = s / sum } }; swap(&a, &t) }
        var b = [UInt8](repeating: 0, count: W * H * 4); for i in 0..<W * H { b[i * 4 + 3] = UInt8(max(0, min(255, a[i]))) }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: W, height: H, mipmapped: false); d.usage = .shaderRead; guard let x = g.device.makeTexture(descriptor: d) else { return nil }
        x.replace(region: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0, withBytes: b, bytesPerRow: W * 4); shades[blur] = (x, Float(pad)); return shades[blur]
    }
}
/// Only the pictures of the decorations that are out are in memory.
enum Plates {
    private static var all: [String: Plate?] = [:]
    static func get(_ n: String) -> Plate? { if let p = all[n] { return p }; let p = Plate(n); all[n] = .some(p); return p }
    static func forget() { all = [:] }
    /// Pictures that were asked for and are not there.
    static var missing: [String] { all.filter { $0.value == nil }.map(\.key) }
}

/// A soft shadow: how blurred, how far down and to the side, how dark.
struct Shade { var b: Float = 5, dy: Float = 3, dx: Float = 0, a: Float = 0.32 }

final class Easel {
    fileprivate struct Batch { var texture: MTLTexture?, crisp = false, light = false, first = 0, count = 0, hide = 0 }
    fileprivate var dabs: [Dab] = [], batches: [Batch] = [], hides: [[SIMD4<Float>]] = [[]]
    private var m = simd_float3x2(columns: ([1, 0], [0, 1], [0, 0])), a: Float = 1, stack: [(simd_float3x2, Float)] = []; let px: Float
    init(px: Float) { self.px = px }
    var isEmpty: Bool { dabs.isEmpty }
    /// From where to where the marks reach, on request with the light around lamps, which is round and six corners each; nil: a number got out of hand.
    func reach(lit: Bool = false) -> (V2, V2)? { var a = V2(1e9, 1e9), b = V2(-1e9, -1e9); func take(_ p: V2, _ r: Float) { a = simd_min(a, p - r); b = simd_max(b, p + r) }
        for q in batches { let all = dabs[q.first..<q.first + q.count]; for d in all { guard d.p.x.isFinite, d.p.y.isFinite, d.c.w.isFinite, abs(d.p.x) < 1e6, abs(d.p.y) < 1e6 else { return nil }; if !q.light, d.c.w > 0.01 { take(d.p, 0) } }
            if q.light, lit { for k in stride(from: all.startIndex, to: all.endIndex - 5, by: 6) where dabs[k].c.w > 0.01 { let o = dabs[k..<k + 6].reduce(V2()) { $0 + $1.p } / 6; take(o, simd_length(dabs[k].p - o) / Float(2).squareRoot()) } } }
        return (a, b) }
    /// Without the light around lamps: for the small pictures in the settings.
    func unlit() { batches.removeAll(where: \.light) }

    // MARK: the sheet
    func hold(_ f: () -> Void) { stack.append((m, a)); f(); (m, a) = stack.removeLast() }
    func move(_ d: V2) { m.columns.2 = at(d) }
    func turn(_ r: Float) { if r == 0 { return }; let c = cos(r), s = sin(r), x = m.columns.0, y = m.columns.1; m.columns.0 = x * c + y * s; m.columns.1 = y * c - x * s }
    func stretch(_ x: Float, _ y: Float) { m.columns.0 *= x; m.columns.1 *= y }
    func shear(_ b: Float) { m.columns.1 += m.columns.0 * b }                                                    // x gains b for every step down
    func fade(_ k: Float) { a *= k }
    /// Windows that lie in front of what is drawn from now on.
    /// Windows that lie in front. The shader looks at no more than this many of them.
    static let covers = 24
    func behind(_ rects: [SIMD4<Float>]) { hides.append(rects) }
    @inline(__always) private func at(_ p: V2) -> V2 { m.columns.0 * p.x + m.columns.1 * p.y + m.columns.2 }
    private var grain: Float { max(0.01, sqrt(abs(m.columns.0.x * m.columns.1.y - m.columns.0.y * m.columns.1.x))) }

    private func into(_ t: MTLTexture?, crisp: Bool = false, light: Bool = false) {
        if let l = batches.last, l.hide == hides.count - 1, l.light == light, t == nil || l.texture === t && l.crisp == crisp { return }                     // plain marks do not mind which picture is at hand
        batches.append(Batch(texture: t, crisp: crisp, light: light, first: dabs.count, count: 0, hide: hides.count - 1)) }
    private func quad(_ p: (V2, V2, V2, V2), _ uv: (V2, V2, V2, V2), _ c: Ink, _ k: SIMD4<Float>) {
        let q = (at(p.0), at(p.1), at(p.2), at(p.3)), a = Dab(p: q.0, uv: uv.0, c: c, k: k), b = Dab(p: q.1, uv: uv.1, c: c, k: k), d = Dab(p: q.2, uv: uv.2, c: c, k: k), e = Dab(p: q.3, uv: uv.3, c: c, k: k)
        dabs.append(a); dabs.append(b); dabs.append(d); dabs.append(b); dabs.append(e); dabs.append(d); batches[batches.count - 1].count += 6 }
    private func box(_ o: V2, _ s: V2, _ u0: V2, _ u1: V2, _ c: Ink, _ k: SIMD4<Float>) { quad((o, [o.x + s.x, o.y], [o.x, o.y + s.y], o + s), (u0, [u1.x, u0.y], [u0.x, u1.y], u1), c, k) }

    // MARK: pictures
    /// A picture whose point (ax, ay), counted from 0 to 1, lies at p.
    func pic(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, turn r: Float = 0, _ sx: Float = 1, _ sy: Float = 1) { guard let i = Plates.get(n) else { return }; into(i.texture)
        hold { move(p); turn(r); stretch(sx, sy); box([-ax * i.size.x, -ay * i.size.y], i.size, [0, 0], [1, 1], Ink(repeating: a), [1, 0, 0, 0]) } }
    /// Only its outline, in one colour.
    func cut(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, turn r: Float = 0, _ sx: Float = 1, _ sy: Float = 1, _ c: Ink) { guard let i = Plates.get(n) else { return }; into(i.texture)
        hold { move(p); turn(r); stretch(sx, sy); box([-ax * i.size.x, -ay * i.size.y], i.size, [0, 0], [1, 1], thick(c) * a, [2, 0, 0, 0]) } }
    /// Part of a picture: from and size are dots in the picture, to and wide are points on the sheet.
    func part(_ n: String, _ from: V2, _ part: V2, _ to: V2, _ wide: V2) { guard let i = Plates.get(n) else { return }; into(i.texture); let d = V2(Float(i.w), Float(i.h)); box(to, wide, from / d, (from + part) / d, Ink(repeating: a), [1, 0, 0, 0]) }
    /// A four-cornered piece of a picture that lies at o, given in points of the picture: upper left, upper right, lower left, lower right.
    func patch(_ n: String, _ o: V2, _ q: (V2, V2, V2, V2)) { guard let i = Plates.get(n) else { return }; into(i.texture); quad((o + q.0, o + q.1, o + q.2, o + q.3), (q.0 / i.size, q.1 / i.size, q.2 / i.size, q.3 / i.size), Ink(repeating: a), [1, 0, 0, 0]) }
    func shadow(_ n: String, _ ax: Float, _ ay: Float, _ p: V2, _ s: Shade, turn r: Float = 0, _ sx: Float = 1, _ sy: Float = 1) { guard let i = Plates.get(n), let (t, pad) = i.shade(s.b) else { return }; into(t)
        hold { move(p + [s.dx, s.dy]); turn(r); stretch(sx, sy); let wide = V2(Float(t.width), Float(t.height)); box([-ax * i.size.x - pad, -ay * i.size.y - pad], wide, [0, 0], [1, 1], thick([0.07, 0.08, 0.13, s.a]) * a, [2, 0, 0, 0]) } }
    /// Dots two points wide, never smoothed and always on the same grid.
    func dots(_ n: String, _ p: V2, flip: Bool = false, _ k: Float = 1) { guard let i = Plates.get(n) else { return }; into(i.texture, crisp: true); let s = i.size * k; box(p, s, [flip ? 1 : 0, 0], [flip ? 0 : 1, 1], Ink(repeating: a), [1, 0, 0, 0]) }
    func dotRow(_ n: String, _ row: Int, _ p: V2) { guard let i = Plates.get(n) else { return }; into(i.texture, crisp: true); let v = (Float(row) + 0.5) / Float(i.h); box(p, [i.size.x, 2], [0, v], [1, v], Ink(repeating: a), [1, 0, 0, 0]) }
    /// A picture that is fixed at one end and gives way along its length: off(s) is how far aside the point s lies, 0 the fixed end, 1 the free one.
    func bend(_ n: String, _ ax: Float, _ p: V2, up: Bool = false, _ off: (Float) -> Float) { guard let i = Plates.get(n) else { return }; into(i.texture); let N = 28, w = i.size.x, h = i.size.y, c = Ink(repeating: a)
        func row(_ j: Int) -> (V2, V2, Float) { let s = Float(j) / Float(N), x = p.x - ax * w + off(s), y = p.y + (up ? -s : s) * h; return ([x, y], [x + w, y], up ? 1 - s : s) }
        var l = row(0); for j in 1...N { let r = row(j); quad((l.0, l.1, r.0, r.1), ([0, l.2], [1, l.2], [0, r.2], [1, r.2]), c, [1, 0, 0, 0]); l = r } }

    // MARK: marks
    func glow(_ p: V2, _ r: Float, _ s: Float, _ c: UInt32 = 0xffbe69) { if s < 0.004 { return }; into(nil, light: true); box(p - r, V2(2 * r, 2 * r), [-1, -1], [1, 1], thick(ink(c, min(1, s))) * a, [3, 0, 0, 0]) }
    func oval(_ p: V2, _ rx: Float, _ ry: Float, _ c: Ink) { into(nil); let f = 1 + 1 / (min(rx, ry) * px), r = V2(rx, ry) * f; box(p - r, r * 2, [-f, -f], [f, f], thick(c) * a, [4, 0, 0, 0]) }
    func rect(_ p: V2, _ s: V2, _ c: Ink) { into(nil); box(p, s, [0, 0], [1, 1], thick(c) * a, [0, 1, 0, 0]) }
    func line(_ p: V2, _ q: V2, _ w: Float, _ c: Ink, butt: Bool = false) { path([p, q], w, c, butt: butt) }
    func path(_ given: [V2], _ w: Float, _ c: Ink, butt: Bool = false) {
        var p: [V2] = []; for q in given where p.isEmpty || distance(q, p[p.count - 1]) > 0.05 { p.append(q) }; guard p.count > 1 else { return }; into(nil); let hw = w / 2, soft = 1 / (px * grain), r = hw + soft, col = thick(c) * a, end = butt ? 0 : r, k = SIMD4<Float>(5, hw, grain, 0), n = p.count
        func way(_ i: Int) -> V2 { normalize(p[i + 1] - p[i]) }
        func side(_ i: Int) -> V2 { let u = i > 0 ? way(i - 1) : way(0), v = i < n - 1 ? way(i) : way(n - 2), s = u + v, l = length(s); if l < 0.3 { return [-v.y, v.x] }; let t = s / l; return V2(-t.y, t.x) / max(0.5, dot(t, v)) }
        var last = (p[0] + side(0) * r - way(0) * end, p[0] - side(0) * r - way(0) * end)
        if !butt { let s = side(0) * r; quad((last.0, last.1, p[0] + s, p[0] - s), ([end, -r], [end, r], [0, -r], [0, r]), col, k); last = (p[0] + s, p[0] - s) }
        for i in 1..<n { let s = side(i) * r, now = (p[i] + s, p[i] - s); quad((last.0, last.1, now.0, now.1), ([0, -r], [0, r], [0, -r], [0, r]), col, k); last = now }
        if !butt { let s = side(n - 1) * r, e = way(n - 2) * end; quad((last.0, last.1, p[n - 1] + s + e, p[n - 1] - s + e), ([0, -r], [0, r], [end, -r], [end, r]), col, k) }
    }
    /// A filled shape that can be seen as a whole from its middle. `shade` gives the colour at a point; its edge is soft over one dot.
    func fill(_ p: [V2], _ c: Ink) { fill(p) { _ in c } }
    func fill(_ p: [V2], _ shade: (V2) -> Ink) { guard p.count > 2 else { return }; into(nil); let n = p.count, mid = p.reduce(V2(), +) / Float(n), e = 0.5 / (px * grain); var area: Float = 0; for i in 0..<n { let u = p[i] - mid, v = p[(i + 1) % n] - mid; area += u.x * v.y - u.y * v.x }; let sign: Float = area > 0 ? 1 : -1
        func norm(_ i: Int) -> V2 { func e(_ u: V2, _ v: V2) -> V2 { let d = v - u, l = length(d); return l < 1e-4 ? .zero : V2(d.y, -d.x) / l * sign }; let s = e(p[(i + n - 1) % n], p[i]) + e(p[i], p[(i + 1) % n]), l = length(s); return l < 1e-3 ? .zero : s / l }
        let N = (0..<n).map(norm); func dab(_ q: V2, _ k: Float) -> Dab { Dab(p: at(q), c: thick(shade(q)) * a, k: [0, k, 0, 0]) }
        let core = dab(mid, 1), inner = (0..<n).map { dab(p[$0] - N[$0] * e, 1) }, outer = (0..<n).map { dab(p[$0] + N[$0] * e, 0) }
        for i in 0..<n { let j = (i + 1) % n; dabs += [core, inner[i], inner[j], inner[i], outer[i], inner[j], outer[i], outer[j], inner[j]] }; batches[batches.count - 1].count += 9 * n }

    static func curve(_ a: V2, _ c: V2, _ b: V2, _ n: Int = 12) -> [V2] { (0...n).map { let t = Float($0) / Float(n), u = 1 - t; return a * (u * u) + c * (2 * u * t) + b * (t * t) } }
    static func curve(_ a: V2, _ c: V2, _ d: V2, _ b: V2, _ n: Int = 12) -> [V2] { (0...n).map { let t = Float($0) / Float(n), u = 1 - t; let x: V2 = a * (u * u * u) + c * (3 * u * u * t), y: V2 = d * (3 * u * t * t) + b * (t * t * t); return x + y } }
    /// A cord between two points, with a little slack to one side.
    func cord(_ p: V2, _ q: V2, _ w: Float, _ c: Ink, sag: Float = 0) { path(sag == 0 ? [p, q] : Easel.curve(p, (p + q) / 2 + [sag, 0], q), w, c) }
}

/// Puts what stands on easels on the screen. The buffers are used again and again, some sets in turn.
final class Hanger {
    static let pipe: MTLRenderPipelineState? = GPU.kit.flatMap { try? GPU.pipe($0.device, $0.library, "trimV", "trimF") }
    /// Light is added to what is there already.
    static let glow: MTLRenderPipelineState? = GPU.kit.flatMap { g in let d = MTLRenderPipelineDescriptor(), c = d.colorAttachments[0]!; d.vertexFunction = g.library.makeFunction(name: "trimV"); d.fragmentFunction = g.library.makeFunction(name: "trimF"); c.pixelFormat = .bgra8Unorm; c.isBlendingEnabled = true
        c.sourceRGBBlendFactor = .one; c.sourceAlphaBlendFactor = .one; c.destinationRGBBlendFactor = .one; c.destinationAlphaBlendFactor = .one; return try? g.device.makeRenderPipelineState(descriptor: d) }
    private var ring = [MTLBuffer?](repeating: nil, count: 32), turn = 0
    func paint(_ e: MTLRenderCommandEncoder, _ s: Easel, size: V2) {
        guard !s.dabs.isEmpty, let g = GPU.kit, let pipe = Hanger.pipe, let glow = Hanger.glow else { return }; turn = (turn + 1) % ring.count; let n = MemoryLayout<Dab>.stride * s.dabs.count
        if (ring[turn]?.length ?? 0) < n { ring[turn] = g.device.makeBuffer(length: n + n / 2, options: .storageModeShared) }; guard let b = ring[turn] else { return }
        s.dabs.withUnsafeBytes { b.contents().copyMemory(from: $0.baseAddress!, byteCount: n) }; e.setVertexBuffer(b, offset: 0, index: 0)
        for q in s.batches where q.count > 0 { e.setRenderPipelineState(q.light ? glow : pipe); var v = SIMD4<Float>(size.x, size.y, s.px, q.crisp ? 1 : 0); let l = MemoryLayout<SIMD4<Float>>.stride; e.setVertexBytes(&v, length: l, index: 1); e.setFragmentBytes(&v, length: l, index: 1)
            let r = s.hides[q.hide].prefix(Easel.covers), h = [SIMD4<Float>(Float(r.count), 16, 0, 0)] + r; e.setFragmentBytes(h, length: l * h.count, index: 2); e.setFragmentTexture(q.texture ?? g.atlas, index: 0)
            e.drawPrimitives(type: .triangle, vertexStart: q.first, vertexCount: q.count) } }
}
