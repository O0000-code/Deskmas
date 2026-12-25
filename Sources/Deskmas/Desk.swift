// Where the ledges are: the upper edges of the windows, and the Dock with its icons.
import AppKit

struct Win {
    let id: Int, rect: CGRect, layer: Int
    var alpha: Double = 1
    var visible: Bool { alpha > 0.3 }
}

/// The Dock as it stands now. `rest` is where everything is while no icon is magnified, `now` where it is at this moment; both in points from the top left of the main screen.
struct DockShape: Equatable {
    var rest: CGRect, now: CGRect, slots: [CGRect] = [], items: [CGRect] = []                // one frame per item, at rest and now
    var calm: Bool { slots.isEmpty || items == slots }
    /// Where a point of the resting Dock is now. The icons carry their snow along when they spread out.
    func place(_ x: Double) -> Double {
        if calm { return x - rest.minX + now.minX }
        var a = (rest.minX, now.minX); for (s, i) in zip(slots, items) { let b = (s.midX, i.midX); if x < b.0 { return a.1 + (x - a.0) / max(1, b.0 - a.0) * (b.1 - a.1) }; a = b }
        let b = (rest.maxX, now.maxX); return a.1 + (x - a.0) / max(1, b.0 - a.0) * (b.1 - a.1)
    }
    /// AX reports a padded tile. Its visible artwork is centred in the *current*
    /// tile, including the vertical inset. A settled 87 pt tile on macOS 27
    /// measures about 134 pixels across at 2x. Do not extrapolate from rest.
    static func artwork(in item: CGRect) -> CGRect {
        let side = item.width * 0.77
        return CGRect(x: item.midX - side / 2, y: item.midY - side / 2, width: side, height: side)
    }

    struct Cap: Equatable { var from, to, up, round: Double }
    var caps: [Cap] {
        guard !calm else { return [] }
        return zip(slots, items).compactMap { slot, item in
            guard item.width > 40, item.width > slot.width + 0.2 else { return nil }
            let picture = Self.artwork(in: item)
            let rise = now.minY - picture.minY
            guard rise > 0 else { return nil }
            return Cap(from: picture.minX, to: picture.maxX, up: rise, round: item.width * 0.19)
        }
    }

    /// How far an icon stands out above the glass at x.
    func lift(_ x: Double, _ caps: [Cap]) -> Double {
        var y = 0.0; for c in caps where x > c.from && x < c.to { let e = max(0, c.round - min(x - c.from, c.to - x)); y = max(y, c.up - (c.round - (c.round * c.round - e * e).squareRoot())) }; return y }
}

enum Desk {
    /// Windows from front to back, in points from the top left of the main screen. Needs no permission; titles and contents are not asked for.
    static func windows() -> [Win] {
        let me = ProcessInfo.processInfo.processIdentifier
        return (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []).compactMap { d in
            guard let layer = d[kCGWindowLayer as String] as? Int, (0..<19).contains(layer), let id = d[kCGWindowNumber as String] as? Int,
                  d[kCGWindowOwnerPID as String] as? Int32 != me || layer == 0,
                  let b = d[kCGWindowBounds as String] as? NSDictionary, let r = CGRect(dictionaryRepresentation: b), r.width > 160, r.height > 70 else { return nil }
            // During a close the window can still be on screen, almost transparent, for several frames.
            return Win(id: id, rect: r, layer: layer, alpha: d[kCGWindowAlpha as String] as? Double ?? 0)
        }
    }

    static func exists(_ id: Int) -> Bool {
        let rows = CGWindowListCopyWindowInfo([.optionIncludingWindow], CGWindowID(id)) as? [[String: Any]]
        return rows?.contains { $0[kCGWindowNumber as String] as? Int == id } == true
    }

    // While nothing moves a second thread asks, because the window server may take a whole frame to answer. All screens read the same answer.
    private static let lock = NSLock(), queue = DispatchQueue(label: "windows", qos: .utility)
    private static var heard: [Win] = [], round = 0, asking = false, epoch = 0, askedAt = -9.0
    static func ask() {
        lock.lock(); let free = !asking; asking = true; lock.unlock()
        if free { queue.async { lock.lock(); let e = epoch; lock.unlock(); let w = windows(); lock.lock(); if e == epoch { heard = w; round += 1 }; asking = false; lock.unlock() } }
    }
    /// At once, while something moves. The other screens read this answer too, and an older one that is still on its way is thrown away.
    static func windowsNow(_ r: inout Int, _ frame: Double) -> [Win] {
        if frame == askedAt { lock.lock(); defer { lock.unlock() }; r = round; return heard }        // the other screen has just asked, in this same frame
        let w = windows(); askedAt = frame; lock.lock(); epoch += 1; heard = w; round += 1; r = round; lock.unlock(); return w }
    static func answer(after r: inout Int) -> [Win]? { lock.lock(); defer { lock.unlock() }; if r == round { return nil }; r = round; return heard }

    // The Dock is asked on a thread of its own: once a second, and every frame while the pointer is near it. If it hangs, the snow does not; while it does not answer, the last answer counts.
    private static let dockQueue = DispatchQueue(label: "dock", qos: .userInteractive); private static var dockHeard: DockShape?, dockAsking = false, dockAt = -9.0, dockTold = false
    static func dock(near: Bool) -> DockShape? {
        if opt("screen") != nil { if !dockTold { dockTold = true; dockHeard = askDock() ?? nil }; return dockHeard }
        lock.lock(); defer { lock.unlock() }; let t = ProcessInfo.processInfo.systemUptime
        if !dockAsking, t - dockAt > (near ? 0.012 : 0.9) { dockAsking = true; dockAt = t; dockQueue.async { let a = askDock(); lock.lock(); if let a { dockHeard = a }; dockAsking = false; lock.unlock() } }
        return dockHeard
    }
    /// Where the icon of an app rests in the Dock, if it has one there and jumps when its app starts.
    static func icon(of app: URL, _ then: @escaping (ClosedRange<Double>) -> Void) {
        if CFPreferencesCopyAppValue("launchanim" as CFString, "com.apple.dock" as CFString) as? Bool == false { return }
        dockQueue.async { guard let kids = self.app?.kids, slots.count == kids.count else { return }
            for (k, s) in zip(kids, slots) { var v: CFTypeRef?; if AXUIElementCopyAttributeValue(k, kAXURLAttribute as CFString, &v) == .cannotComplete { return }; if let u = v as? URL, u.standardizedFileURL.path == app.standardizedFileURL.path { DispatchQueue.main.async { then(s.minX...s.maxX) }; return } } }
    }
    private static var slots: [CGRect] = [], restRect = CGRect.zero, app: (pid: pid_t, list: AXUIElement, kids: [AXUIElement], at: Double)?
    /// Only the Accessibility interface knows where the Dock is; without the permission the Dock simply gets no snow. nil: no answer. .some(nil): there is none to put snow on.
    private static func askDock() -> DockShape?? {
        if let a = opt("dock")?.split(separator: ",").compactMap({ Double($0) }), a.count == 4, let s = NSScreen.screens.first(where: { Double($0.frame.width) == opt("screen").flatMap(Double.init) }) {
            let r = CGRect(x: s.frame.minX + a[0], y: (NSScreen.screens.first ?? s).frame.height - s.frame.minY - a[1], width: a[2], height: a[3]), n = opt("icons").flatMap(Int.init) ?? 0, w = (r.width - 18) / Double(max(1, n)), i = (0..<n).map { CGRect(x: r.minX + 9 + Double($0) * w, y: r.minY - 5, width: w, height: w + 8) }; return .some(DockShape(rest: r, now: r, slots: i, items: i)) }
        guard opt("screen") == nil, AXIsProcessTrusted(), let p = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first else { return .some(nil) }
        func get(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
        func frame(_ e: AXUIElement) -> CGRect? { var v: CFArray?; guard AXUIElementCopyMultipleAttributeValues(e, [kAXPositionAttribute, kAXSizeAttribute] as CFArray, [], &v) == .success, let a = v as? [AnyObject], a.count == 2, a.allSatisfy({ CFGetTypeID($0) == AXValueGetTypeID() }) else { return nil }
            var o = CGPoint.zero, s = CGSize.zero; guard AXValueGetValue(a[0] as! AXValue, .cgPoint, &o), AXValueGetValue(a[1] as! AXValue, .cgSize, &s) else { return nil }; return CGRect(origin: o, size: s) }
        let t = ProcessInfo.processInfo.systemUptime
        if app?.pid != p.processIdentifier || t - (app?.at ?? 0) > 1 {                       // which icons there are changes rarely
            let e = AXUIElementCreateApplication(p.processIdentifier); AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), 0.25)        // for every element this app asks

            guard let l = (get(e, kAXChildrenAttribute) as? [AXUIElement])?.first else { app = nil; return nil }; app = (p.processIdentifier, l, get(l, kAXChildrenAttribute) as? [AXUIElement] ?? [], t) }
        guard let app, var r = frame(app.list) else { app = nil; return nil }
        if r.width <= r.height { return .some(nil) }
        r.origin.y += 5                                            // measured on macOS 27: the visible glass sits 5 points below the frame it reports
        var items: [CGRect] = []; for k in app.kids { guard let f = frame(k) else { break }; items.append(f) }                       // no answer once: do not wait for all the others
        guard items.count == app.kids.count, !items.isEmpty else { return slots.isEmpty ? .some(DockShape(rest: r, now: r)) : nil }        // half an answer is none
        let w = items.map(\.width).filter { $0 > 40 }
        if (w.max() ?? 0) - (w.min() ?? 0) < 0.8 { slots = items; restRect = r } else if slots.count != items.count { return nil }                        // an icon came or went while the pointer is there: wait until it is quiet
        return .some(DockShape(rest: restRect, now: r, slots: slots, items: items))
    }
}
