// Small things everybody uses.
import AppKit
import simd

let argv = CommandLine.arguments
/// Hidden switches for tests: --name value
func opt(_ k: String) -> String? { argv.firstIndex(of: "--" + k).flatMap { $0 + 1 < argv.count ? argv[$0 + 1] : nil } }

/// Chinese for people whose Mac speaks Chinese, English for everybody else.
let chinese = (opt("lang") ?? Locale.preferredLanguages.first ?? "en").hasPrefix("zh")
func say(_ en: String, _ zh: String) -> String { chinese ? zh : en }

/// The name of the app, everywhere. scripts/build.sh reads it from this line too.
let appName = say("Deskmas", "桌上圣诞")

struct Failure: LocalizedError { let errorDescription: String?; init(_ s: String) { errorDescription = s } }

typealias V2 = SIMD2<Float>
func rnd(_ a: Float, _ b: Float) -> Float { .random(in: a...b) }
func turned(_ o: V2, _ a: Float) -> V2 { let c = cos(a), s = sin(a); return [o.x * c - o.y * s, o.x * s + o.y * c] }
func smooth(_ a: Float, _ b: Float, _ x: Float) -> Float { let t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t) }

/// A sine that is good to a thousandth and costs a tenth: thousands of flakes ask for it in every frame.
@inline(__always) func wave(_ x: Float) -> Float { var t = x * 0.159154943; t -= t.rounded(); let y = 8 * t - 16 * t * abs(t); return y * (0.775 + 0.225 * abs(y)) }
@inline(__always) func cowave(_ x: Float) -> Float { wave(x + .pi / 2) }

/// Smooth noise, -1 ... 1, the same for the same seed on every day.
func noise(_ x: Double, _ s: Int) -> Double {
    func h(_ n: Int) -> Double {
        var x = UInt64(bitPattern: Int64(n &* 374761393 &+ s &* 668265263))
        x = (x ^ (x >> 30)) &* 0xbf58476d1ce4e5b9; x = (x ^ (x >> 27)) &* 0x94d049bb133111eb
        return Double((x ^ (x >> 31)) >> 11) / Double(1 << 53) * 2 - 1
    }
    let i = Int(floor(x)), f = x - floor(x), u = f * f * (3 - 2 * f)
    return h(i) * (1 - u) + h(i + 1) * u
}

/// Where the app keeps copies of pictures; tests keep theirs apart.
let ownFolder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appending(path: "Deskmas" + (opt("store").map { "/" + $0 } ?? ""))

/// Two copies of the app, or the app and the command line, must not write their lists at the same time.
func alone<T>(_ work: () throws -> T) rethrows -> T {
    try? FileManager.default.createDirectory(at: ownFolder, withIntermediateDirectories: true)
    let f = open(ownFolder.appending(path: "lock").path, O_CREAT | O_RDWR, 0o600); if f >= 0 { flock(f, LOCK_EX) }
    defer { if f >= 0 { flock(f, LOCK_UN); close(f) } }
    return try work()
}

/// A file that travels with the app.
func resource(_ path: String) -> URL {
    let inside = Bundle.main.resourceURL!.appending(path: path)
    return FileManager.default.fileExists(atPath: inside.path) ? inside : URL(filePath: argv[0]).deletingLastPathComponent().appending(path: path)
}
