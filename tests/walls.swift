import AppKit
// Putting the old wallpaper back, with a pretend desktop instead of the real one. tests/walls.sh joins this file with the real code.
final class Pretend { nonisolated(unsafe) static let shared = Pretend(); var shown: [String: URL] = [:], space = 1, fails = false
    private func key(_ s: NSScreen) -> String { "\(space)" }
    func desktopImageURL(for s: NSScreen) -> URL? { shown[key(s)] }
    func desktopImageOptions(for s: NSScreen) -> [NSWorkspace.DesktopImageOptionKey: Any]? { [.imageScaling: NSNumber(value: 3), .allowClipping: NSNumber(value: true)] }
    func setDesktopImageURL(_ u: URL, for s: NSScreen, options: [NSWorkspace.DesktopImageOptionKey: Any]) throws { if fails { throw Failure("no") }; shown[key(s)] = u } }
enum Library { struct Wallpaper { let id: String, file: URL } }
nonisolated(unsafe) var pretendMoving = false

@main struct Test { static func main() throws {
    let t = FileManager.default.temporaryDirectory.appending(path: "walls-\(UUID().uuidString)"); try FileManager.default.createDirectory(at: t, withIntermediateDirectories: true)
    func file(_ n: String) -> URL { let u = t.appending(path: n); try! Data(n.utf8).write(to: u); return u }
    let a = file("a.jpg"), b = file("b.jpg"), x = Library.Wallpaper(id: "x", file: file("x.heic")), y = Library.Wallpaper(id: "y", file: file("y.heic")), p = Pretend.shared, s = [NSScreen.screens[0]]; var bad = 0
    func ck(_ n: String, _ ok: Bool) { print(ok ? "ok  " : "FAIL", n); if !ok { bad += 1 } }
    func now() -> URL? { p.shown["\(p.space)"] }
    p.shown = ["1": a]; ck("nothing to restore at first", !Walls.canRestore(s)); ck("an ordinary picture is no risk", !Walls.risky(on: s))
    try Walls.use(x, on: s); ck("x is up", Walls.ours(s[0]) == "x" && Walls.canRestore(s)); try Walls.use(y, on: s); try Walls.use(x, on: s); try Walls.restore(s); ck("x, y, x, back to a", now() == a)
    p.shown["1"] = b; try Walls.use(y, on: s); try Walls.use(x, on: s); try Walls.restore(s); ck("then b chosen by hand, y, x, back to b", now() == b)
    try Walls.use(x, on: s); p.shown["1"] = a; try Walls.use(x, on: s); try Walls.restore(s); ck("x over b, a chosen by hand, x again, back to a", now() == a)
    try Walls.use(x, on: s); p.space = 2; p.shown["2"] = b; try Walls.use(x, on: s); try Walls.restore(s); ck("second desktop back to b", now() == b); p.space = 1; try Walls.restore(s); ck("first desktop back to a", now() == a)
    let old = URL(filePath: "/System/Library/CoreServices/DefaultDesktop.heic"); p.shown["1"] = old; pretendMoving = true
    ck("a moving wallpaper is a risk", Walls.risky(on: s)); try Walls.use(x, on: s); ck("and is not promised back", !Walls.canRestore(s)); ck("changing again warns again", Walls.risky(on: s))
    p.shown["1"] = a; try Walls.use(x, on: s); try Walls.restore(s); ck("a still picture comes back although another display has a moving one", now() == a); pretendMoving = false
    p.shown["1"] = old; try Walls.use(x, on: s); try Walls.restore(s); ck("the plain default picture comes back", now() == old)
    let gone = file("gone.jpg"); p.shown["1"] = gone; try Walls.use(x, on: s); try FileManager.default.removeItem(at: gone); var told = false; do { try Walls.restore(s) } catch { told = true }; ck("a picture that was deleted is reported", told && Walls.ours(s[0]) == "x")
    p.shown["1"] = a; p.fails = true; told = false; do { try Walls.use(x, on: s) } catch { told = true }; p.fails = false; ck("a refusal is reported and leaves nothing behind", told && now() == a && !Walls.canRestore(s))
    try? FileManager.default.removeItem(at: t); try? FileManager.default.removeItem(at: ownFolder); UserDefaults.standard.removePersistentDomain(forName: opt("store")!); exit(bad == 0 ? 0 : 1)
} }
