import AppKit
import CryptoKit

// Putting icons on folders and taking them off again.
///
/// macOS keeps a folder's custom icon in an invisible file inside it, `Icon\r`. Nothing else in the folder is touched.
/// Every folder that was dressed is remembered by its file number, so it is found again after being renamed or
/// moved, and by a fingerprint of the icon, so an icon somebody else put there is never removed.
enum Folders {
    private struct Record: Codable {
        let path: String
        let node: UInt64, volume: String
        var print: String?                       // nil while the icon is being written
        var was: String?                         // the icon of ours that was there before, until the new one is confirmed
    }

    private enum State { case ours, foreign, bare, unsure }
    private enum Place { case at(URL), gone, unknown }

    private static let store = opt("store").flatMap { UserDefaults(suiteName: $0) } ?? .standard
    private static let key = "folders"
    private static var book: [Record] {
        get {
            guard let d = store.data(forKey: key) else { return [] }
            if let b = try? JSONDecoder().decode([Record].self, from: d) { return b }
            store.set(d, forKey: key + ".unreadable")       // never throw a list away
            return []
        }
        set { store.set(try? JSONEncoder().encode(newValue), forKey: key) }
    }
    static var dressed: Int { book.count }

    static func dress(_ picked: URL, _ picture: NSImage) throws { try alone { store.synchronize(); defer { store.synchronize() }; try change(picked, picture) } }
    private static func change(_ picked: URL, _ picture: NSImage) throws {
        let name = picked.lastPathComponent, f = picked.standardizedFileURL.resolvingSymlinksInPath()
        guard let me = identity(f) else { throw Failure(say("“\(name)” is not a folder.", "“\(name)”不是文件夹。")) }
        let old = book.first { same($0, me) }
        func check() throws {
            guard let now = identity(f), now == me else { throw Failure(say("“\(name)” has just been moved.", "“\(name)”刚刚已被移动。")) }
            switch state(f, old) {
            case .bare, .ours: return
            case .foreign: throw Failure(say("“\(name)” already has a custom icon and was skipped.", "“\(name)”已有自定图标，已跳过。"))
            case .unsure: throw Failure(say("The current icon of “\(name)” is of unknown origin, so it was skipped.", "无法确认“\(name)”当前图标的来源，已跳过。"))
            }
        }
        var r = Record(path: f.path, node: me.node, volume: me.volume, print: nil, was: old?.print ?? old?.was)
        try check()
        put(r)                                                        // written down before anything changes
        let done = NSWorkspace.shared.setIcon(picture, forFile: f.path)
        if done { for _ in 0..<8 { if let now = fingerprint(f) { r.print = now; r.was = nil; put(r); return }; usleep(60_000) }                 // the file may need a moment
            throw Failure(say("The icon of “\(name)” was changed but could not be verified. To remove it later, select the icon in the Finder’s Get Info window and press Delete.", "“\(name)”的图标已更换，但未能完成校验。如需移除，请在访达的“显示简介”窗口中选中图标，然后按下 Delete 键。")) }
        if !done, let old, state(f, old) == .ours { put(old) } else if state(f, nil) == .bare { drop(r) }
        throw Failure(say("macOS did not allow changing the icon of “\(name)”.", "系统不允许更改“\(name)”的图标。"))
    }

    /// Back to the system icon, for folders that still wear ours: all of them, or those given.
    /// Returns what could not be done; those stay on the list.
    @discardableResult static func undress(_ only: [URL]? = nil) -> [String] { alone { store.synchronize(); defer { store.synchronize() }; return back(only) } }
    private static func back(_ only: [URL]?) -> [String] {
        var stuck: [String] = [], todo = book
        if let only {
            let all = todo
            todo = []
            for u in only {
                let f = u.standardizedFileURL.resolvingSymlinksInPath(), me = identity(f)
                if let r = all.first(where: { r in me.map { same(r, $0) } ?? (r.path == f.path) }) { todo.append(r) }
                else if me == nil { stuck.append(say("\(f.path) cannot be found", "找不到 \(f.path)")) }
            }
        }
        for r in todo {
            let name = (r.path as NSString).lastPathComponent
            guard case .at(let f) = find(r) else {
                if case .gone = find(r) { drop(r) }                   // the folder itself was deleted
                else { stuck.append(say("“\(name)” cannot be found. Its disk may not be connected.", "找不到“\(name)”，所在磁盘可能未连接。")) }
                continue
            }
            switch state(f, r) {
            case .bare, .foreign: drop(r)
            case .unsure: stuck.append(say("It is unclear whether this app set the icon of “\(name)”. To remove it, select the icon in the Finder’s Get Info window and press Delete.", "无法确认“\(name)”的图标是否由本应用设置。如需移除，请在访达的“显示简介”窗口中选中图标，然后按下 Delete 键。"))
            case .ours:
                if NSWorkspace.shared.setIcon(nil, forFile: f.path), state(f, nil) == .bare { drop(r) }
                else { stuck.append(say("macOS did not allow changing “\(name)”.", "系统不允许更改“\(name)”。")) }
            }
        }
        return stuck
    }

    private static func put(_ r: Record) { var b = book; b.removeAll { same($0, (r.node, r.volume)) }; b.append(r); book = b }
    private static func drop(_ r: Record) { book.removeAll { same($0, (r.node, r.volume)) } }
    private static func same(_ a: Record, _ b: (node: UInt64, volume: String)) -> Bool { a.node == b.node && a.volume == b.volume }

    /// File number and volume of a real folder; nil for anything else.
    private static func identity(_ f: URL) -> (node: UInt64, volume: String)? {
        var s = stat()
        guard lstat(f.path, &s) == 0, s.st_mode & S_IFMT == S_IFDIR else { return nil }
        let v = try? URL(filePath: f.path).resourceValues(forKeys: [.volumeUUIDStringKey]).volumeUUIDString
        return (UInt64(s.st_ino), v ?? "dev\(s.st_dev)")
    }

    /// The folder this record speaks of, wherever it is now. Only the file number counts: a copy at the old place is not it.
    private static func find(_ r: Record) -> Place {
        func here(_ f: URL) -> Bool { identity(f).map { same(r, $0) } ?? false }
        let old = URL(filePath: r.path)
        if here(old) { return .at(old) }
        // Renamed or moved: ask the file system for the file with this number.
        let disks = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: [.volumeUUIDStringKey]) ?? []
        var s = stat()
        guard let m = disks.first(where: { (try? $0.resourceValues(forKeys: [.volumeUUIDStringKey]).volumeUUIDString) == r.volume }),
              stat(m.path, &s) == 0 else { return .unknown }
        let dev = s.st_dev
        if stat("/.vol/\(dev)/2", &s) != 0 { return .unknown }        // this disk cannot be asked by number
        let fd = open("/.vol/\(dev)/\(r.node)", O_EVTONLY)
        guard fd >= 0 else { return errno == ENOENT ? .gone : .unknown }
        defer { close(fd) }
        var buf = [CChar](repeating: 0, count: Int(MAXPATHLEN))
        guard fcntl(fd, F_GETPATH, &buf) == 0 else { return .unknown }
        let f = URL(filePath: String(cString: buf))
        return here(f) ? .at(f) : .unknown
    }

    private static func file(_ f: URL) -> String { f.path + "/Icon\r" }

    private static func fingerprint(_ f: URL) -> String? {
        guard let d = try? Data(contentsOf: URL(filePath: file(f) + "/..namedfork/rsrc")), !d.isEmpty else { return nil }
        return SHA256.hash(data: d).map { String(format: "%02x", $0) }.joined()
    }

    private static func state(_ f: URL, _ r: Record?) -> State {
        // Finder's own folder colours and symbols live in an attribute instead of a file.
        var names = [CChar](repeating: 0, count: 65536)
        let n = listxattr(f.path, &names, names.count, 0)
        guard n >= 0 else { return .unsure }
        let tinted = names.prefix(n).split(separator: 0).contains { String(cString: Array($0) + [0]).hasPrefix("com.apple.icon.folder") }
        var s = stat()
        if lstat(file(f), &s) != 0 { return errno != ENOENT ? .unsure : tinted ? .foreign : .bare }
        guard let r else { return .foreign }
        guard let now = fingerprint(f) else { return .unsure }
        if now == r.print || now == r.was { return tinted ? .unsure : .ours }
        return r.print == nil ? .unsure : .foreign
    }
}
