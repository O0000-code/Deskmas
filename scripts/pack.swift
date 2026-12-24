// Turns the finished pictures into what people download and what goes into the app.   swiftc -O scripts/pack.swift -o build/pack && build/pack
//   build/media/wallpapers/<id>.heic + <id>.jpg (small)     build/media/icons/<set>/<role>.heic + <role>@s.heic     dist/Wallpapers/*.jpg     dist/Icons/<set>/*.icns
import AppKit
import CoreImage
import ImageIO

struct List: Codable { struct W: Codable { let id, kind, zh, en: String; let credit: String? }; struct S: Codable { let id, zh, en: String; let roles: [String] }; let wallpapers: [W], icons: [S] }
let sources = try! JSONDecoder().decode([String: String].self, from: Data(contentsOf: URL(filePath: "build/sources.json")))
let list = try! JSONDecoder().decode(List.self, from: Data(contentsOf: URL(filePath: "build/media/list.json"))), fm = FileManager.default, srgb = CGColorSpace(name: CGColorSpace.sRGB)!
func load(_ p: String) -> CGImage { let s = CGImageSourceCreateWithURL(URL(filePath: p) as CFURL, nil)!, i = CGImageSourceCreateImageAtIndex(s, 0, nil)!; return i }
func scaled(_ i: CGImage, _ w: Int, _ h: Int, alpha: Bool) -> CGImage {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: alpha ? CGImageAlphaInfo.premultipliedLast.rawValue : CGImageAlphaInfo.noneSkipLast.rawValue)!
    if i.width == w { c.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h)); return c.makeImage()! }
    let k = Double(h) / Double(i.height), f = CIImage(cgImage: i).clampedToExtent().applyingFilter("CILanczosScaleTransform", parameters: ["inputScale": k, "inputAspectRatio": Double(w) / Double(i.width) / k])      // Lanczos keeps thin lines alive at small sizes
    return CIContext(options: [.workingColorSpace: srgb]).createCGImage(f, from: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBA8, colorSpace: srgb)!
}
func write(_ i: [CGImage], _ p: String, _ type: String, _ q: Double, dpi: [Int]? = nil) {
    try! fm.createDirectory(atPath: (p as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
    let d = CGImageDestinationCreateWithURL(URL(filePath: p) as CFURL, type as CFString, i.count, nil)!
    for (n, x) in i.enumerated() { let r = dpi?[n] ?? 72; CGImageDestinationAddImage(d, x, [kCGImageDestinationLossyCompressionQuality: q, kCGImagePropertyDPIWidth: r, kCGImagePropertyDPIHeight: r] as CFDictionary) }
    if !CGImageDestinationFinalize(d) { print("FAILED", p); failed = true }
}
nonisolated(unsafe) var failed = false
let what = CommandLine.arguments.dropFirst().first ?? "all"; var jobs: [() -> Void] = []
if what != "icons" { for w in list.wallpapers { jobs.append {
    let src = load(sources[w.id]!), i = scaled(src, src.width, src.height, alpha: false); write([i], "build/media/wallpapers/\(w.id).heic", "public.heic", 0.84); write([scaled(i, 648, 420, alpha: false)], "build/media/wallpapers/\(w.id).jpg", "public.jpeg", 0.88); write([i], "dist/Wallpapers/\(w.en).jpg".replacingOccurrences(of: ":", with: " –"), "public.jpeg", 0.95) } } }
if what != "wallpapers" { for s in list.icons { for r in s.roles { jobs.append {
    let a = load("icons/build/\(s.id)/\(r).png"), b = load("icons/build/\(s.id)/\(r)@s.png")
    write([a], "build/media/icons/\(s.id)/\(r).heic", "public.heic", 0.92); write([b], "build/media/icons/\(s.id)/\(r)@s.heic", "public.heic", 0.92)
    // The system asks for 16 and 32 points with the simpler drawing, for everything larger with the full one.
    let big = [1024: scaled(a, 1024, 1024, alpha: true), 512: scaled(a, 512, 512, alpha: true), 256: scaled(a, 256, 256, alpha: true), 128: scaled(a, 128, 128, alpha: true), 64: scaled(b, 64, 64, alpha: true), 32: scaled(b, 32, 32, alpha: true), 16: scaled(b, 16, 16, alpha: true)]
    let sizes = [(16, 72), (32, 144), (32, 72), (64, 144), (128, 72), (256, 144), (256, 72), (512, 144), (512, 72), (1024, 144)]
    write(sizes.map { big[$0.0]! }, "dist/Icons/\(s.en)/\(r).icns", "com.apple.icns", 1, dpi: sizes.map(\.1)) } } } }
let gate = DispatchSemaphore(value: 6), g = DispatchGroup()
for j in jobs { gate.wait(); DispatchQueue.global().async(group: g) { autoreleasepool { j() }; gate.signal() } }
g.wait(); if failed { print("some pictures could not be written"); exit(1) }; print("\(jobs.count) pictures packed")
