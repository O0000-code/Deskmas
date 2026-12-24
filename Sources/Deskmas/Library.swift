// The pictures that travel with the app: wallpapers and folder icons.
import AppKit
import CoreImage

struct Library: Decodable {
    struct Kind: Decodable, Identifiable { let id, zh, en, noteZh, noteEn: String; var title: String { say(en, zh) }; var note: String { say(noteEn, noteZh) } }
    struct Other: Decodable, Hashable { let zh, en, noteZh, noteEn: String }
    struct Wallpaper: Decodable, Identifiable, Hashable { let id, kind, zh, en: String; let credit, link: String?
        var title: String { say(en, zh) }
        var file: URL { resource("media/wallpapers/\(id).heic") }
        var small: URL { resource("media/wallpapers/\(id).jpg") } }
    struct IconSet: Decodable, Identifiable, Hashable { let id, zh, en: String; let roles: [String]
        var title: String { say(en, zh) }
        func file(_ role: String, small: Bool = false) -> URL { resource("media/icons/\(id)/\(role)\(small ? "@s" : "").heic") } }
    let kinds: [Kind], wallpapers: [Wallpaper], icons: [IconSet], others: [Other]
    static let shared: Library = (try? JSONDecoder().decode(Library.self, from: Data(contentsOf: resource("media/list.json")))) ?? Library(kinds: [], wallpapers: [], icons: [], others: [])

    // MARK: folder icons
    static let order = ["desktop", "documents", "downloads", "pictures", "music", "movies", "apps", "projects", "work", "home", "travel", "archive"]
    static func title(_ role: String) -> String {
        let t = ["desktop": ("Desktop", "桌面"), "documents": ("Documents", "文稿"), "downloads": ("Downloads", "下载"), "pictures": ("Pictures", "图片"), "music": ("Music", "音乐"), "movies": ("Movies", "影片"),
                 "apps": ("Apps", "应用"), "projects": ("Projects", "项目"), "work": ("Work", "工作"), "home": ("Home", "家"), "travel": ("Travel", "旅行"), "archive": ("Archive", "归档")]
        return t[role].map { say($0.0, $0.1) } ?? String(Int(role) ?? 0)
    }
    /// The six folders everybody has. The last two are not looked at before the user asks for it.
    static var standard: [(role: String, url: URL)] {
        let d: [(String, FileManager.SearchPathDirectory)] = [("desktop", .desktopDirectory), ("documents", .documentDirectory), ("downloads", .downloadsDirectory), ("pictures", .picturesDirectory), ("music", .musicDirectory), ("movies", .moviesDirectory)]
        return d.compactMap { r, k in FileManager.default.urls(for: k, in: .userDomainMask).first.map { (r, $0) } }
    }
    private static let context = CIContext()
    private static func load(_ u: URL) -> CGImage? { CGImageSourceCreateWithURL(u as CFURL, nil).flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) } }
    static func picture(_ s: IconSet, _ role: String) throws -> NSImage {
        guard let big = load(s.file(role)), let small = load(s.file(role, small: true)) else { throw Failure(say("The icon file is missing.", "找不到图标文件。")) }
        let im = NSImage(size: NSSize(width: 512, height: 512))
        for n in [1024, 512, 256, 128, 64, 32, 16] {                       // up to 32 points the simpler drawing, above that the full one
            let src = n > 64 ? big : small
            let f = CIImage(cgImage: src).clampedToExtent().applyingFilter("CILanczosScaleTransform", parameters: ["inputScale": Double(n) / Double(src.width)])
            guard let out = n == src.width ? src : context.createCGImage(f, from: CGRect(x: 0, y: 0, width: n, height: n)) else { continue }
            let r = NSBitmapImageRep(cgImage: out); r.size = NSSize(width: n, height: n); im.addRepresentation(r)
        }
        return im
    }
}

/// Changing the wallpaper, and putting the old one back.
enum Walls {
    /// What was there before. Every use makes a copy of our picture under a name of its own, and what it covered is written down under that name:
    /// so two desktops of one display, or the same picture used twice, never mix up what belongs back.
    private struct Before: Codable, Equatable { let path: String; let scaling: UInt?, clipping: Bool?, fill: [Double]? }
    private static let store = opt("store").flatMap { UserDefaults(suiteName: $0) } ?? .standard, folder = ownFolder
    private static var book: [String: Before] {
        get { store.data(forKey: "wallpapersBefore").flatMap { try? JSONDecoder().decode([String: Before].self, from: $0) } ?? [:] }
        set { store.set(try? JSONEncoder().encode(newValue), forKey: "wallpapersBefore") }
    }
    /// The name of our copy, if this is one: "alps~3f9a1c.heic".
    private static func name(_ u: URL?) -> String? { u.flatMap { $0.deletingLastPathComponent().path == folder.path ? $0.lastPathComponent : nil } }
    /// The picture of ours that this display shows now.
    static func ours(_ s: NSScreen?) -> String? { s.flatMap { name(NSWorkspace.shared.desktopImageURL(for: $0)) }.flatMap { $0.split(separator: "~").first.map(String.init) } }
    /// In place of a moving wallpaper macOS names its own default picture; that is not what was there.
    private static func before(_ u: URL, _ s: NSScreen) -> Before? {
        if u.path.hasPrefix("/System/Library/CoreServices/"), movingNow { return nil }
        let o = NSWorkspace.shared.desktopImageOptions(for: s) ?? [:], c = (o[.fillColor] as? NSColor)?.usingColorSpace(.sRGB).map { [$0.redComponent, $0.greenComponent, $0.blueComponent].map(Double.init) }
        return Before(path: u.path, scaling: (o[.imageScaling] as? NSNumber)?.uintValue, clipping: (o[.allowClipping] as? NSNumber)?.boolValue, fill: c)
    }

    /// Displays whose picture could not be put back later: the user should know that before, not after.
    static func risky(on screens: [NSScreen]) -> Bool {
        let moving = movingNow, b = book
        return screens.contains { s in
            guard let u = NSWorkspace.shared.desktopImageURL(for: s) else { return true }; if let n = name(u) { return b[n] == nil }
            return moving || !FileManager.default.fileExists(atPath: u.path) }
    }
    /// Moving system wallpapers cannot be chosen by another app.
    private static var movingNow: Bool {
        let f = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appending(path: "com.apple.wallpaper/Store/Index.plist")
        guard let d = try? Data(contentsOf: f), let p = try? PropertyListSerialization.propertyList(from: d, format: nil) else { return false }
        func any(_ v: Any) -> Bool {
            if let a = v as? [Any] { return a.contains(where: any) }
            guard let m = v as? [String: Any] else { return false }
            if let s = m["Provider"] as? String, !["com.apple.wallpaper.choice.image", "com.apple.wallpaper.choice.color", "default"].contains(s), !s.contains("screen-saver") { return true }
            return m.contains { $0.key != "Idle" && any($0.value) }
        }
        return any(p)
    }

    static func use(_ w: Library.Wallpaper, on screens: [NSScreen]) throws { try alone {
        var bad: [String] = []
        for s in screens {
            let now = NSWorkspace.shared.desktopImageURL(for: s), f = folder.appending(path: "\(w.id)~\(UUID().uuidString.prefix(8)).heic"), n = f.lastPathComponent
            do {
                // The picture is copied out of the app, so that the desktop stays as it is when the app is moved or deleted.
                try FileManager.default.copyItem(at: w.file, to: f)
                book[n] = name(now).map { book[$0] } ?? now.flatMap { before($0, s) }                    // one of ours covered something already: that is what belongs back
                store.synchronize()
                try NSWorkspace.shared.setDesktopImageURL(f, for: s, options: [.imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue, .allowClipping: true])
            } catch { book[n] = nil; try? FileManager.default.removeItem(at: f); bad.append("\(s.localizedName): \(error.localizedDescription)") }
        }
        if !bad.isEmpty { throw Failure(bad.joined(separator: "\n")) }
    } }
    private static func covered(_ s: NSScreen) -> Before? { name(NSWorkspace.shared.desktopImageURL(for: s)).flatMap { book[$0] } }
    static func canRestore(_ screens: [NSScreen]) -> Bool { screens.contains { covered($0) != nil } }
    /// Only where one of our pictures is on the desktop. One display that fails does not stop the others.
    static func restore(_ screens: [NSScreen]) throws { try alone {
        var bad: [String] = []
        for s in screens { guard let b = covered(s) else { continue }
            guard FileManager.default.fileExists(atPath: b.path) else { bad.append(say("\(s.localizedName): the previous wallpaper is no longer at \(b.path). Choose it again in System Settings › Wallpaper.", "\(s.localizedName)：原壁纸文件已不在 \(b.path)，请前往“系统设置 › 墙纸”重新选择。")); continue }
            var how: [NSWorkspace.DesktopImageOptionKey: Any] = [:]; if let v = b.scaling { how[.imageScaling] = v }; if let v = b.clipping { how[.allowClipping] = v }; if let c = b.fill, c.count == 3 { how[.fillColor] = NSColor(srgbRed: c[0], green: c[1], blue: c[2], alpha: 1) }
            do { try NSWorkspace.shared.setDesktopImageURL(URL(filePath: b.path), for: s, options: how) } catch { bad.append("\(s.localizedName): \(error.localizedDescription)") } }
        if !bad.isEmpty { throw Failure(bad.joined(separator: "\n")) }
    } }
}
