// Drawing with Metal: clear windows over the whole screen, behind and in front of the other windows.
import AppKit
import Metal
import MetalKit
import QuartzCore
import simd

// The same layouts as in Shaders.metal.
struct Spot { var p = V2(), e = V2(), half = V2(1, 1), angle: Float = 0, alpha: Float = 1, tone: Float = 1, tile: Float = -1, soft: Float = 0.4, glow: Float = 0 }      // tile: -1 a dot, -2 water, others a picture
struct Ledge {
    var origin = V2(), width: Float = 0, radius: Float = 0, first: UInt32 = 0, count: UInt32 = 0, top: Float = 0, seed: Float = 0, lean: Float = 0, slip: Float = 0, low: Float = 0
    // A piece of the original surface, turning with its lump. An empty span draws the whole ledge.
    var opacity: Float = 1, span = V2(), axis = V2(1, 0)
}
struct Column { var a = SIMD4<Float>(), b = SIMD4<Float>() }                                    // depth, overhang, how visible, height of the ledge; density
struct Stem { var a = V2(), b = V2(), w: Float = 0, alpha: Float = 0, rank: Float = 0, pad: Float = 0 }
struct Cone { var p = V2(), d = V2(), w: Float = 1, seed: Float = 0, hide: Float = 1, pad: Float = 0 }
struct Uniforms { var size = V2(), scale: Float = 2, time: Float = 0, dark: Float = 0, look: Float = 0, bank: Float = 0, craft: Float = 0, sky = SIMD4<Float>(0.70, 0.765, 0.86, 0), lift: Float = 0 }          // lift: how far down the screen this pane begins

/// All that is drawn in one window.
struct Drawing { var flakes: [Spot] = [], banks: [Ledge] = [], columns: [Column] = [], lines: [SIMD4<Float>] = [], stems: [Stem] = [], cones: [Cone] = [], homes: [Home] = [], low: Easel?, high: Easel?, steps: [Step] = []                      // low, high: decorations behind and in front of everything else
    /// What belongs to one window, painted after the windows behind it: its houses, the decorations on it, its frost, its snow, and what hangs over that. The numbers say how many of them are done by then. No steps: all at once.
    struct Step { var homes = 0, low: Easel?, stems = 0, banks = 0, high: Easel? }
    var isEmpty: Bool { low?.isEmpty != false && high?.isEmpty != false && steps.allSatisfy { $0.low?.isEmpty != false && $0.high?.isEmpty != false } && homes.isEmpty && flakes.isEmpty && banks.isEmpty && stems.isEmpty && cones.isEmpty } }

struct GPU {
    static let kit = try? GPU()                                                         // nil: this Mac cannot draw snow, everything else still works
    let device: MTLDevice, queue: MTLCommandQueue, flakes, stems, cones, homes: MTLRenderPipelineState, banks: [MTLRenderPipelineState], atlas: MTLTexture, library: MTLLibrary
    private init() throws {
        guard let d = MTLCreateSystemDefaultDevice(), let q = d.makeCommandQueue() else { throw Failure("no Metal") }
        let l = try opt("shader").map { try d.makeLibrary(source: String(contentsOfFile: $0, encoding: .utf8), options: nil) } ?? d.makeLibrary(URL: resource("default.metallib"))
        device = d; queue = q; library = l; flakes = try GPU.pipe(d, l, "flakeV", "flakeF"); stems = try GPU.pipe(d, l, "stemV", "stemF"); cones = try GPU.pipe(d, l, "coneV", "coneF"); homes = try GPU.pipe(d, l, "homeV", "homeF")
        banks = try Look.allCases.map { try GPU.pipe(d, l, $0.lit ? "litV" : "bankV", $0.rawValue + "Bank") }
        atlas = try MTKTextureLoader(device: d).newTexture(URL: resource("flakes.png"), options: [.SRGB: false, .generateMipmaps: true, .textureUsage: MTLTextureUsage.shaderRead.rawValue])
    }
    static func pipe(_ device: MTLDevice, _ library: MTLLibrary, _ v: String, _ f: String) throws -> MTLRenderPipelineState {
        let d = MTLRenderPipelineDescriptor(); d.vertexFunction = library.makeFunction(name: v); d.fragmentFunction = library.makeFunction(name: f)
        let c = d.colorAttachments[0]!; c.pixelFormat = .bgra8Unorm; c.isBlendingEnabled = true
        c.sourceRGBBlendFactor = .one; c.sourceAlphaBlendFactor = .one; c.destinationRGBBlendFactor = .oneMinusSourceAlpha; c.destinationAlphaBlendFactor = .oneMinusSourceAlpha
        return try device.makeRenderPipelineState(descriptor: d)
    }
    /// The blurred wallpaper, 64 × 40.
    func paper(_ b: [UInt8]) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 64, height: 40, mipmapped: false); guard let t = device.makeTexture(descriptor: d) else { return nil }
        b.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0, 0, 64, 40), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: 256) }; return t
    }
}

/// Turns a picture into draw calls. The buffers are used again and again, four sets in turn.
final class Brush {
    private var sets = [[MTLBuffer?]](repeating: .init(repeating: nil, count: 7), count: 4), turn = 0; private let hanger = Hanger()
    func paint(_ e: MTLRenderCommandEncoder, _ u: Uniforms, _ p: Drawing, paper: MTLTexture?) {
        guard let g = GPU.kit else { return }; turn = (turn + 1) % 4; let set = turn
        func put<T>(_ a: [T], _ k: Int) -> MTLBuffer? { let n = MemoryLayout<T>.stride * a.count
            if (sets[set][k]?.length ?? 0) < n { sets[set][k] = g.device.makeBuffer(length: n + n / 2 + 1024, options: .storageModeShared) }
            guard let b = sets[set][k] else { return nil }; a.withUnsafeBytes { b.contents().copyMemory(from: $0.baseAddress!, byteCount: n) }; return b }
        func quads<T>(_ s: MTLRenderPipelineState, _ a: [T], _ k: Int) { guard !a.isEmpty, let b = put(a, k) else { return }; e.setVertexBuffer(b, offset: 0, index: 0); e.setFragmentBuffer(b, offset: 0, index: 0); e.setRenderPipelineState(s); e.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4, instanceCount: a.count) }
        var u = u; if paper == nil { u.sky.w = min(u.sky.w, 0.001) }
        func hang(_ t: Easel?) { if let t, !t.isEmpty { hanger.paint(e, t, size: u.size); common() } }
        func common() { e.setVertexBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 1); e.setFragmentBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 1); e.setFragmentTexture(g.atlas, index: 0); e.setFragmentTexture(paper ?? g.atlas, index: 1); e.setVertexTexture(paper ?? g.atlas, index: 1) }
        /// Some of them, out of a buffer that holds them all.
        func some(_ s: MTLRenderPipelineState, _ b: MTLBuffer?, _ r: Range<Int>) { guard !r.isEmpty, let b else { return }; e.setVertexBuffer(b, offset: 0, index: 0); e.setFragmentBuffer(b, offset: 0, index: 0); e.setRenderPipelineState(s); e.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4, instanceCount: r.count, baseInstance: r.lowerBound) }
        common(); hang(p.low); let coarse = u.look == Look.pixel.style, homes = p.homes.isEmpty ? nil : put(p.homes, 6), stems = p.stems.isEmpty ? nil : put(p.stems, 0), columns = p.columns.isEmpty ? nil : put(p.columns, 1), lines = p.lines.isEmpty ? columns : put(p.lines, 2), banks = columns == nil || p.banks.isEmpty ? nil : put(p.banks, 3); var was = Drawing.Step()
        for s in p.steps.isEmpty ? [Drawing.Step(homes: p.homes.count, stems: p.stems.count, banks: p.banks.count)] : p.steps {
            some(g.homes, homes, was.homes..<s.homes); hang(s.low); if !coarse { some(g.stems, stems, was.stems..<s.stems) }
            if was.banks < s.banks { e.setFragmentBuffer(columns, offset: 0, index: 2); e.setFragmentBuffer(lines, offset: 0, index: 3); some(g.banks[Int(u.bank)], banks, was.banks..<s.banks) }
            if coarse { some(g.stems, stems, was.stems..<s.stems) }; hang(s.high); was = s }
        hang(p.high); quads(g.cones, p.cones, 4); quads(g.flakes, p.flakes, 5)
    }
}

/// A clear window over the whole screen, or over the foot of it, that never takes a click.
final class Pane {
    let window: NSWindow; private let layer = CAMetalLayer(), brush = Brush(), port: MTLViewport; private var empty = true, blurred: MTLTexture?, round = -1
    init(_ s: NSScreen, level: Int, front: Bool, foot: CGFloat = .infinity) {
        let k = s.backingScaleFactor, r = CGRect(x: s.frame.minX, y: s.frame.minY, width: s.frame.width, height: min(foot, s.frame.height))
        port = MTLViewport(originX: 0, originY: (r.height - s.frame.height) * k, width: r.width * k, height: s.frame.height * k, znear: 0, zfar: 1)          // drawn as if the whole screen were there
        window = NSWindow(contentRect: r, styleMask: .borderless, backing: .buffered, defer: false); window.setFrame(r, display: false)
        window.level = .init(level); window.isOpaque = false; window.backgroundColor = .clear; window.hasShadow = false; window.ignoresMouseEvents = true; window.isReleasedWhenClosed = false
        // The snow behind the windows belongs to the desktop. The snow on the windows must step aside in Mission Control, where the windows shrink away from under it.
        window.collectionBehavior = [.canJoinAllSpaces, front ? .transient : .stationary, .ignoresCycle, .fullScreenNone]
        layer.device = GPU.kit?.device; layer.pixelFormat = .bgra8Unorm; layer.isOpaque = false; layer.contentsScale = k; layer.frame = CGRect(origin: .zero, size: r.size)
        layer.drawableSize = CGSize(width: r.width * k, height: r.height * k)
        layer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        layer.displaySyncEnabled = false; layer.maximumDrawableCount = 2                                   // the shortest way to the screen: the snow must keep up with a window that is dragged
        let v = NSView(); v.wantsLayer = true; v.layer = layer; window.contentView = v; window.orderFrontRegardless()
    }
    var visible: Bool { window.occlusionState.contains(.visible) }
    func paper(_ b: [UInt8], _ r: Int) { if r != round { round = r; blurred = GPU.kit?.paper(b) } }

    func draw(_ u: Uniforms, _ p: Drawing) {
        if p.isEmpty && empty { return }
        guard let g = GPU.kit, let d = layer.nextDrawable(), let cb = g.queue.makeCommandBuffer() else { return }
        let q = MTLRenderPassDescriptor(), t = q.colorAttachments[0]!; t.texture = d.texture; t.loadAction = .clear; t.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        guard let e = cb.makeRenderCommandEncoder(descriptor: q) else { return }
        var u = u; u.lift = Float(-port.originY); e.setViewport(port); brush.paint(e, u, p, paper: blurred); e.endEncoding(); cb.present(d); cb.commit(); empty = p.isEmpty
    }
}
