// Everything on one screen: the sky, the air, the ledges, and what falls between them. Flakes, Lumps, Frost and Eaves hold the parts.
import AppKit
import simd

/// A desk that is not there: films and tests set the windows, the Dock and the pointer themselves.
final class Pretend { var windows: [Win] = [], offscreen: Set<Int> = [], dock: DockShape?, hand = V2(-999, -999), typing = false, sky: Climate?, ahead = 0.0, left = 0.0, top = 0.0, linked = false, hidden = false, apart = false, calm = false, late: Float = 0 }        // late: how long a frame takes to reach the eye; linked: one of several displays, `left` and `top` are where it begins

final class Scene {
    let screen: NSScreen?, pretend: Pretend?, frame: CGRect, scale: Float, W: Float, H: Float, back: Pane?, under: Pane?, front: Pane?, air: Air, pref = Settings.shared
    var flakes: [Flake] = [], dust: [Dust] = [], lumps: [Lump] = [], shards: [Shard] = [], rests: [Rest] = [], drops: [Drop] = [], icicles: [Icicle] = []
    var banks: [Int: Bank] = [:], frost: [Int: [Feather]] = [:], eaves: [Int: [Drip]] = [:], tanks: [Int: Float] = [:]
    var stack: [Win] = []                                                                              // the windows of this display, from front to back, where they will be when this frame is seen
    var ahead: Int?                                                                                    // the window in use
    var hurry: Float = 1, squall: Float = 0, falling = true, idle = 0, now = 0.0
    var sky = Climate(), sizes = Climate.Sizes(1.5), hand = V2(), handV = V2()
    /// Moved on by the time-lapse, so that a whole round of weather passes in a minute.
    static var shift = 0.0
    /// Set while snow piles up at the push of a button: then it snows, whatever the weather.
    static var piling = false

    private var lastMove = 0.0, lastPoll = 0.0, lastAsk = 0.0, lastRate = -99.0, lastStep = 0.0, lastLook = 0.0, lastCome = 0.0, lastSeen = 0.0, lastTry = 0.0, wasCalm = false, leaving: [Int: Double] = [:], lastFrontHand = -9.0, bareDesk: Float = 1, round = 0, airDt: Float = 0, chain = 0; var tick = 0
    /// What left this small world: carried off by the wind as powder, or fallen below the edge of the screen. As fresh snow.
    var faded: Float = 0, below: Float = 0
    private var bright: [Float] = [], paper: URL?, glow = Uniforms().sky, night: Float = 0, quietFront = true, dock: DockShape?, spell = Climate.Spell.still, marked = 0

    init(_ s: NSScreen, falling f: Bool) {
        screen = s; pretend = nil; falling = f; scale = Float(s.backingScaleFactor); let T = (NSScreen.screens.first ?? s).frame.height
        frame = CGRect(x: s.frame.minX, y: T - s.frame.maxY, width: s.frame.width, height: s.frame.height); W = Float(frame.width); H = Float(frame.height)
        // Behind all windows; behind the Dock, so that icons and their names stay in front of its snow; in front of everything.
        back = Pane(s, level: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1, front: false); under = Pane(s, level: 19, front: true, foot: 360); front = Pane(s, level: 21, front: true); air = Air(W, H)
        now = CACurrentMediaTime(); weather(); wallpaper(); refill(); Scene.all.removeAll { $0.s == nil }; Scene.all.append(Ref(s: self))
    }
    init(_ p: Pretend, width: Double, height: Double, scale k: Float) {
        screen = nil; pretend = p; frame = CGRect(x: p.left, y: p.top, width: width, height: height); scale = k; W = Float(width); H = Float(height); back = nil; under = nil; front = nil; air = Air(W, H)
        weather(); wallpaper(); refill(); if p.linked { Scene.all.append(Ref(s: self)) }
    }
    func close() { Scene.all.removeAll { $0.s === self }; back?.window.close(); under?.window.close(); front?.window.close() }

    // MARK: weather and light
    var count: Int { guard falling else { return 0 }
        let snow = sky.R < 0.03 ? 0 : 1150 * (0.85 + 0.6 * Bank.fine) * sizes.count * pow(sky.R / 1.5, 0.45), plates: Float = sky.clear > 0.3 ? 170 * sky.clear : 0; return calmed ? 0 : Int(W * H / 1_900_000 * (snow + plates)) }
    /// People who asked their Mac for less motion get the snow that lies, but nothing that falls by itself.
    var calmed: Bool { pretend?.calm ?? NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    func weather() {
        var c = pretend?.sky ?? Climate.at(Date(timeIntervalSinceNow: Scene.shift), pref.amount); if Scene.piling { c.R = max(2, c.R); c.T = min(-3, c.T); c.clear = 0 }; sky = c; sizes = Climate.Sizes(c.R)
        // A line in the snow every quarter of an hour, and whenever the weather changes: the bank is a record of the day.
        let quarter = Int((Date().timeIntervalSince1970 + Scene.shift + (pretend?.ahead ?? 0)) / 900); if c.spell != spell || quarter != marked { spell = c.spell; marked = quarter; banks.values.forEach { $0.mark() } }
    }
    func refill() { flakes = (0..<count).map { _ in spawn(true) } }

    /// The wallpaper, very coarse: how bright it is behind each flake, its mean colour, and a blurred copy for the look of frosted glass.
    private(set) var blurred: [UInt8]?, paperRound = 0
    func wallpaper(_ given: URL? = nil) {
        guard let u = given ?? opt("wall").map({ URL(filePath: $0) }) ?? screen.flatMap({ NSWorkspace.shared.desktopImageURL(for: $0) }), u != paper else { return }
        paper = u; bright = []; blurred = nil; paperRound += 1; glow = Uniforms().sky; night = 0
        // Pictures in these folders are left alone: reading them would make macOS ask the user for permission.
        let home = FileManager.default.homeDirectoryForCurrentUser.path; if pretend == nil, opt("wall") == nil, ["/Desktop/", "/Documents/", "/Downloads/"].contains(where: { u.path.hasPrefix(home + $0) }) { return }
        guard let s = CGImageSourceCreateWithURL(u as CFURL, nil),
              let i = CGImageSourceCreateThumbnailAtIndex(s, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 200] as CFDictionary) else { return }
        var b = [UInt8](repeating: 0, count: 64 * 40 * 4); let c = CGContext(data: &b, width: 64, height: 40, bitsPerComponent: 8, bytesPerRow: 256, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        let k = max(64 / Double(i.width), 40 / Double(i.height) * Double(W / H) * 40 / 64), w = Double(i.width) * k, h = Double(i.height) * k * 64 / 40 / Double(W / H); c?.interpolationQuality = .high
        c?.draw(i, in: CGRect(x: (64 - w) / 2, y: (40 - h) / 2, width: w, height: h)); let grey = SIMD3<Float>(0.3, 0.59, 0.11); var sum = SIMD3<Float>()
        bright = (0..<2560).map { let q = SIMD3(Float(b[$0 * 4]), Float(b[$0 * 4 + 1]), Float(b[$0 * 4 + 2])) / 255; sum += q; return dot(q, grey) }; blurred = Scene.soften(b)
        let mean = sum / 2560, l = dot(mean, grey), tint = simd_clamp(mean * (0.77 / max(l, 0.05)), SIMD3(repeating: 0.5), SIMD3(repeating: 1)); glow = SIMD4(tint, 0.38); night = 1 - smooth(0.05, 0.45, l)
    }
    /// Blurred again, so that no square of the small picture can be seen.
    private static func soften(_ b: [UInt8]) -> [UInt8] {
        var a = b.map(Float.init), t = a
        for _ in 0..<2 { for (step, n, m) in [(4, 64, 40), (256, 40, 64)] { let other = step == 4 ? 256 : 4
            for r in 0..<m { for i in 0..<n { for c in 0..<3 { var s: Float = 0; for d in -4...4 { s += a[r * other + max(0, min(n - 1, i + d)) * step + c] }; t[r * other + i * step + c] = s / 9 } } }; swap(&a, &t) } }
        return a.map { UInt8(max(0, min(255, $0))) }
    }
    func light(_ p: V2) -> Float { bright.isEmpty ? 0 : bright[min(39, max(0, Int(p.y / H * 40))) * 64 + min(63, max(0, Int(p.x / W * 64)))] }

    // MARK: several displays
    private struct Ref { weak var s: Scene? }
    private static var all: [Ref] = []
    private func others() -> [Scene] { Scene.all.count < 2 ? [] : Scene.all.compactMap(\.s).filter { $0 !== self } }
    /// A window that reaches over two displays has one bank, which both of them show. The display with more of the window looks after it, and never two in one frame.
    /// Who does is settled once in a frame, among the displays that can be seen, so that it is always one and only one.
    func mine(_ d: Bank) -> Bool {
        if Scene.all.count < 2 { return true }; if d.asked == now { return d.owner == ObjectIdentifier(self) }
        func part(_ s: Scene) -> Double { let i = s.frame.intersection(d.rect); return i.isNull ? 0 : i.width * i.height }
        var best = self, most = part(self); for o in others() where o.banks[d.id] === d && o.visible { let b = part(o); if b > most || b == most && o.frame.minX < best.frame.minX { best = o; most = b } }
        d.asked = now; d.owner = ObjectIdentifier(best); return best === self
    }
    /// Where displays have separate Spaces, which is how macOS is set up at first, a window that reaches over two of them is shown on one only: the one with more of it. The other shows nothing, so there must be no snow in the air there.
    private var apart: Bool { Scene.all.count > 1 && (pretend?.apart ?? NSScreen.screensHaveSeparateSpaces) }
    private func shows(_ r: CGRect) -> Bool {
        guard r.intersects(frame) else { return false }; guard apart else { return true }
        func part(_ s: Scene) -> Double { let i = s.frame.intersection(r); return i.isNull ? 0 : i.width * i.height }
        let a = part(self); return !others().contains { let b = part($0); return b > a || b == a && $0.frame.minX < frame.minX }
    }
    /// What flies over the edge of this display goes on flying on the next one.
    /// It gets there after both have had their turn, so that nothing moves twice in one frame.
    private func pass() {
        let near = others().filter(\.visible); if near.isEmpty { return }
        func next(_ p: V2) -> (Scene, V2)? {
            if p.x >= 0, p.x <= W, p.y >= 0, p.y <= H { return nil }; let q = CGPoint(x: frame.minX + Double(p.x), y: frame.minY + Double(p.y))
            return near.first { $0.frame.contains(q) }.map { $0.admit(now); $0.coming.at = now; return ($0, V2(Float(frame.minX - $0.frame.minX), Float(frame.minY - $0.frame.minY))) } }
        lumps.removeAll { var a = $0; guard let (o, d) = next(a.p) else { return false }; a.p += d; o.coming.lumps.append(a); return true }
        dust.removeAll { var a = $0; guard let (o, d) = next(a.p) else { return false }; a.p += d; o.coming.dust.append(a); return true }
        drops.removeAll { var a = $0; guard let (o, d) = next(a.p) else { return false }; a.p += d; o.coming.drops.append(a); return true }
        icicles.removeAll { var a = $0; guard a.bank == nil, let (o, d) = next(a.p) else { return false }; a.p += d; o.coming.icicles.append(a); return true }
    }
    private var coming: (at: Double, lumps: [Lump], dust: [Dust], drops: [Drop], icicles: [Icicle]) = (0, [], [], [], [])
    /// Let in what came over before this frame.
    private func admit(_ t: Double) {
        guard coming.at < t else { return }; lumps += coming.lumps; coming.dust.forEach(add); drops += coming.drops; icicles += coming.icicles; coming = (t, [], [], [], []) }
    /// How far below the edge of the screen things still count: another display may begin there.
    var rim: Float { Scene.all.count > 1 ? 60 : 0 }
    /// Water and ice under a window that lies across two displays are kept by the one that looks after it, and shown by both.
    func water(under d: Bank) -> [Drip]? { eaves[d.id] ?? others().first { $0.banks[d.id] === d && $0.eaves[d.id] != nil }?.eaves[d.id] }
    private func gather(_ d: Bank) { for o in others() where o.banks[d.id] === d || o.banks[d.id] == nil { if let e = o.eaves.removeValue(forKey: d.id) { eaves[d.id] = e }; if let w = o.tanks.removeValue(forKey: d.id) { tanks[d.id] = (tanks[d.id] ?? 0) + w } } }
    /// Snow on windows that are out of sight for a while: on another desktop, or while the displays are being arranged anew. A window finds its snow again by its number.
    private static var stored: [Int: (bank: Bank, frost: [Feather]?, eaves: [Drip]?, tank: Float?, at: Double, live: Bool)] = [:]          // live: it only goes over to another display
    private func store(_ id: Int, live: Bool = false) {
        if let b = banks[id] { let s = Scene.stored[id].flatMap { $0.bank === b ? $0 : nil }, w = (tanks[id] ?? 0) + (s?.tank ?? 0); Scene.stored[id] = (b, frost[id] ?? s?.frost, eaves[id] ?? s?.eaves, w > 0 ? w : nil, clock, live) }          // two displays may hand over the same window
        if Scene.stored.count > 120, let old = Scene.stored.min(by: { $0.value.at < $1.value.at })?.key { Scene.stored[old] = nil } }
    /// The displays are being arranged anew: the next scenes find the snow of this one.
    func handOver() { banks.values.forEach { $0.level() }; for id in banks.keys { store(id) } }
    static func forget() { stored = [:] }
    /// When the user last went to another desktop.
    static var spaceAt = -9.0
    /// This clock goes on while the Mac sleeps.
    private var clock: Double { pretend == nil ? Double(clock_gettime_nsec_np(CLOCK_MONOTONIC)) / 1e9 : now }

    // MARK: ledges
    func place(_ d: Bank) -> V2 { [Float(d.rect.minX - frame.minX), Float(d.rect.minY - frame.minY)] }
    /// How far the ledge has dropped at x because the window's corner is round.
    func sag(_ d: Bank, _ x: Float) -> Float { let e = min(x, Float(d.rect.width) - x), r = d.radius, k = max(0, min(r, r - e)); return r - (r * r - k * k).squareRoot() + 0.4 }
    private func newBank(_ id: Int, _ r: CGRect) -> Bank { let b = Bank(id, r, radius: id == Bank.dock ? 24 : 18, limit: pref.depth.limit); b.looked = now; b.at = clock; return b }

    // State lives only on this screen, never on a shared window bank.
    private var contact = DockContact()

    private func dockMoves(_ dt: Float) {
        let m = hand, near = dock.map { let r = $0.now; return Double(m.x) > r.minX - frame.minX - 60 && Double(m.x) < r.maxX - frame.minX + 60 && Double(m.y) > r.minY - frame.minY - 70 } ?? false
        let d = pref.onDock ? (pretend.map { $0.dock } ?? Desk.dock(near: near || dock?.calm == false)).flatMap { frame.intersects($0.now) && $0.now.maxY <= frame.maxY + 6 && $0.now.maxY > frame.maxY - 60 ? $0 : nil } : nil        // a hidden Dock lies below its display: on top of another one, if there is one
        guard let d else { contact = DockContact(); if let b = banks[Bank.dock] { release(shelf(b), .zero); drop(Bank.dock) }; dock = nil; return }
        guard let b = banks[Bank.dock] else {
            let old = Scene.stored.removeValue(forKey: Bank.dock)?.bank
            let bank = old.flatMap { abs($0.rect.width - d.rest.width) < 3 ? $0 : nil } ?? newBank(Bank.dock, d.rest)
            banks[Bank.dock] = bank; dock = d
            contact.align(shelf(bank), now)
            return
        }
        if abs(b.rect.width - d.rest.width) >= 3 {
            widen(b, d.rest)
            // After a change in icon count, lay out the street for the new width.
            if pref.village { b.stands = nil }
        } else { b.rect.origin = d.rest.origin }
        let changed = d != dock
        guard changed || contact.moving else { return }
        let reset = dock?.rest != d.rest || dock?.slots != d.slots || now - lastStep > 0.20
        dock = d
        let l = shelf(b)
        if reset || calmed || dt <= 0 {
            contact.align(l, now)
        } else if let detached = contact.update(l, changed: changed, now: now, dt: dt) {
            shedDock(l, detached)
        }
        b.awake = max(b.awake, 0.05); lastFrontHand = now
    }

    /// When something last moved, on any display: then all of them look at the same moment.
    private static var moved = -9.0

    private func poll(_ dt: Float) {
        if tick % 60 == 1 || dock != nil || pretend != nil { dockMoves(dt) }
        // Every frame while something moves, at once after a key (window managers), ten times a second while somebody is at the desk, three times when nobody is: asking costs more than drawing.
        var got: [Win]? = nil
        if let p = pretend { got = p.windows } else if now - max(lastMove, Scene.moved) < 1 || NSEvent.pressedMouseButtons != 0 || opt("hand") != nil { got = Desk.windowsNow(&round, now) } else {
            got = Desk.answer(after: &round)
            let since = { (t: CGEventType) in CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: t) }
            // A click on the close button starts the fade on mouse-up, after the synchronous polls stop.
            let gap = since(.keyDown) < 0.5 || since(.leftMouseUp) < 0.2 ? 0.03 : since(CGEventType(rawValue: ~0)!) > 3 ? 0.33 : 0.1
            if now - lastAsk > gap { lastAsk = now; Desk.ask() }
        }
        guard let got else { return }; let all = got.filter(\.visible)
        let list = apart ? all.filter { shows($0.rect) } : all; if pretend == nil { Scene.moved = max(Scene.moved, lastMove) }
        let gap = Float(max(now - lastPoll, 1 / 120)); lastPoll = now
        let order = list.filter { $0.rect.intersects(frame) }; var seen: Set<Int> = [Bank.dock]; ahead = order.first { $0.layer == 0 }?.id
        if pref.onWindows { for w in order where w.layer == 0 && w.rect.minY > frame.minY + 44 && w.rect.minY < frame.maxY - 60 { seen.insert(w.id); follow(w, gap) } }
        lost(banks.keys.filter { !seen.contains($0) }, still: seen.count - 1, got)

        if now - lastLook > 0.4 { lastLook = now; bareDesk = uncovered(order) }

        // Snow is only drawn where no window lies in front of the ledge. The same for the water under the window.
        let soon = list.map { w in let a = banks[w.id].map(ahead) ?? .zero; return a == .zero ? w : Win(id: w.id, rect: w.rect.offsetBy(dx: Double(a.x), dy: Double(a.y)), layer: w.layer) }
        stack = soon
        func cover(_ all: [Win], _ i: Int, _ seen: inout [Float]) {
            let w = all[i], n = seen.count; for c in 0..<n { seen[c] = 1.5 }                                 // half a column outside the edge of the other window is 1, on the edge 0.5: so the snow ends exactly there
            for o in all[..<i] where o.rect.minY <= w.rect.minY + 2 && o.rect.maxY > w.rect.minY - 18 && o.rect.maxX > w.rect.minX && o.rect.minX < w.rect.maxX {
                let a = Float(o.rect.minX - w.rect.minX) / 2, b = Float(o.rect.maxX - w.rect.minX) / 2, lo = max(0, Int(max(0, a)) - 2), hi = min(n - 1, Int(min(Float(n), b)) + 2)
                if lo <= hi { for c in lo...hi { let x = Float(c); seen[c] = min(seen[c], max(-0.5, 0.5 + max(a - x, x - b))) } } }
        }
        let moving = banks.values.contains { $0.aim != .zero }; var now0: [Float] = []
        for (i, w) in soon.enumerated() { guard let d = banks[w.id] else { continue }
            cover(soon, i, &d.seen); if moving { now0 = d.seen; cover(list, i, &now0) }                      // drawn where the windows will be, but what falls meets them where they are
            for c in d.open.indices { d.open[c] = (moving ? now0[c] : d.seen[c]) > 0.5 }
            func shut(_ all: [Win], _ x: Float) -> Bool { let r = all[i].rect, p = CGPoint(x: r.minX + Double(x), y: r.maxY + 5); return r.maxY >= frame.maxY - 14 || (dock.map { $0.now.insetBy(dx: 0, dy: -16).contains(p) } ?? false) || all[..<i].contains { $0.rect.contains(p) } }
            if var e = eaves[w.id] { for k in e.indices { e[k].hid = shut(soon, e[k].x); e[k].shut = moving ? shut(list, e[k].x) : e[k].hid }; eaves[w.id] = e } }
    }

    /// How much of the desk the windows leave open, from 0 to 1. The system calls a desk seen even when only the menu bar shines through.
    private func uncovered(_ all: [Win]) -> Float {
        let n = 24, rects = all.filter { $0.layer == 0 }.map(\.rect); if rects.isEmpty { return 1 }; var open = 0
        for i in 0..<n { for j in 0..<n { let p = CGPoint(x: frame.minX + frame.width * (Double(i) + 0.5) / Double(n), y: frame.minY + frame.height * (Double(j) + 0.5) / Double(n)); if !rects.contains(where: { $0.contains(p) }) { open += 1 } } }
        return Float(open) / Float(n * n)
    }

    /// A window that this display did not have a moment ago. True if it is on its way over from another one: then it goes on moving as it did.
    private func come(_ w: Win) -> Bool {
            lastCome = now
            if let s = Scene.stored.removeValue(forKey: w.id) {
                let b = s.bank; banks[w.id] = b; frost[w.id] = s.frost; eaves[w.id] = s.eaves; tanks[w.id] = s.tank
                if s.live, apart, clock - s.at < 0.25 { b.asked = now; b.owner = ObjectIdentifier(self); return true }
                rest(b); if b.h.count != Bank.columns(w.rect.width) { if abs(b.rect.maxX - w.rect.maxX) > 1 { b.rect.origin = w.rect.origin }; widen(b, w.rect) } else { b.rect = w.rect }      // it may lie somewhere else by now: that is no change of its left edge
            } else if let o = others().first(where: { $0.banks[w.id] != nil }), let b = o.banks[w.id] {
                if far(b.rect, w.rect) { o.release(o.shelf(b), .zero); o.drop(w.id); banks[w.id] = newBank(w.id, w.rect) } else { banks[w.id] = b; frost[w.id] = o.frost[w.id]; if apart { b.asked = now; b.owner = ObjectIdentifier(self); return true } }
            } else { banks[w.id] = newBank(w.id, w.rect) }
            return false
    }
    private func rest(_ d: Bank) { d.vel = .zero; d.aim = .zero; d.pull = .zero; d.still = 9; d.looked = now }

    private func follow(_ w: Win, _ gap: Float) {
        if banks[w.id] == nil, !come(w) { return }
        guard let d = banks[w.id], d.followed != now, mine(d) else { return }; d.followed = now
        if d.h.count != Bank.columns(w.rect.width) || abs(d.rect.width - w.rect.width) > 0.01 {
            lastMove = now; widen(d, w.rect); rest(d); return
        }
        // The system may report the same place twice, and then a step twice as long. So speed is counted from where the window last was seen to move, and one look at which it stands still does not mean that it has stopped.
        let span = Float(max(now - d.looked, 1 / 120)), v = V2(Float(w.rect.minX - d.rect.minX), Float(w.rect.minY - d.rect.minY)) / span
        d.rect.size = w.rect.size                                                            // only its lower edge may have moved
        if v == .zero { d.still += 1; if d.still == 1, d.vel != .zero { return }; d.aim = .zero } else { lastMove = now; aim(d, v, span) }; d.looked = now
        if v == .zero, d.vel == .zero { d.pull *= max(0, 1 - gap * 20); if length(d.pull) < 5 { d.pull = .zero }; return }
        let was = d.vel, next = v == .zero ? was * max(0, 1 - gap * 22) : was + (v - was) * min(1, span * 26); d.vel = length(next) < 3 ? .zero : next
        d.pull += ((d.vel - was) / (v == .zero ? gap : span) - d.pull) * 0.6
        let jump = v - was
        // Too sudden to hold on: the whole bank stays behind in the air. The same if the ledge drops away faster than snow can fall.
        if length(jump) > 1500 || (jump.y > 520 && abs(v.x) < 4000) { release(shelf(d), was) } else if length(jump) > 620 { release(shelf(d), was, share: (length(jump) - 620) / 1400) }
        d.rect = w.rect
    }

    /// What is drawn now is seen a moment later, and by then a window that moves is somewhere else. So its snow is drawn where the window will be.
    private func aim(_ d: Bank, _ v: V2, _ span: Float) { let new = d.still > 1 || d.aim == .zero; d.still = 0; d.aim = length(v) > 4000 ? .zero : new ? v * 0.5 : d.aim + (v - d.aim) * min(1, span * 30) }
    static let lead = opt("lead").flatMap(Float.init).flatMap { (0...0.2).contains($0) ? $0 : nil } ?? 0.033
    func ahead(_ d: Bank) -> V2 { d.aim * (pretend?.late ?? Scene.lead) }

    /// Not carried but put somewhere else, by a key: no snow can hold on to that.
    private func far(_ a: CGRect, _ b: CGRect) -> Bool { hypot(a.minX - b.minX, a.minY - b.minY) > 300 }

    private func widen(_ d: Bank, _ r: CGRect) {
        gather(d); let spills = d.resize(r), o = place(d)
        for s in spills { crumble([o.x + s.x, o.y], s.area, s.vel, d.id) }
        refit(d); let dx = d.shifted, w = Float(r.width)
        if let a = d.stands { d.stands = a.compactMap { var t = $0; t.x += dx; return t.x - t.reach.l > 8 && t.x + t.reach.r < w - 8 ? t : nil }; if d.stands!.isEmpty { d.stands = nil } }          // houses stay where they stand; when none is left a new hamlet grows
        for s in others() + [self] where s.banks[d.id] === d {                         // what sticks to the snow stays where it is; beyond the new edge it has nothing to hold on to
            s.rests = s.rests.compactMap { var a = $0; if a.bank == d.id { a.x += dx; if a.x < 0 || a.x > w { return nil } }; return a }
            for i in s.icicles.indices where s.icicles[i].bank == d.id { s.icicles[i].x += dx; if s.icicles[i].x < 0 || s.icicles[i].x > w { s.icicles[i].bank = nil; s.icicles[i].v = .zero } } }
        if let e = eaves[d.id] { eaves[d.id] = e.compactMap { var s = $0; s.x += dx; if s.x > 14, s.x < w - 14 { return s }; if s.ice > 1.5 { snapOff(&s, shelf(d), .zero) }; return nil }; if eaves[d.id]!.isEmpty { eaves[d.id] = nil } }
    }

    /// Windows that are gone. One that was closed or put away drops its snow. When the user goes to another desktop, all of them leave at once
    /// and still exist: their snow is kept until they come back. (One window alone that goes while another comes: the same.)
    private func lost(_ ids: [Int], still: Int, _ windows: [Win]) {
        if !leaving.isEmpty { leaving = leaving.filter { ids.contains($0.key) } }; if ids.isEmpty { return }
        for id in ids { guard let d = banks[id] else { continue }
            if let o = others().first(where: { $0.banks[id] === d }) {                                   // it has gone over to the other display, and all that belongs to it
                if let e = eaves[id], o.eaves[id] == nil { o.eaves[id] = e }; if let w = tanks[id] { o.tanks[id] = (o.tanks[id] ?? 0) + w }
                drop(id); continue }
            let w = windows.first { $0.id == id }
            if let w, w.visible {
                if pref.onWindows, !shows(w.rect), !far(d.rect, w.rect) { store(id, live: true) } // the other display has not looked yet
                else { release(shelf(d), d.vel) }
                drop(id); continue
            }
            // An on-screen window fading through the visibility threshold has already lost its
            // support. Only an absent window number could belong to a different Space.
            if w == nil, pref.onWindows, pretend?.offscreen.contains(id) ?? Desk.exists(id) {
                if ids.count > 1 || still == 0 || now - lastCome < 1 || now - Scene.spaceAt < 1.5 { store(id); drop(id); continue }
                // One window alone: put away, or the only one of its desktop? The system says so a moment later.
                let since = leaving[id] ?? now; leaving[id] = since; lastMove = now; if now - since < 0.2 { continue }
            }
            release(shelf(d), d.vel, closing: pref.onWindows); drop(id) }
    }
    private func drop(_ id: Int) { banks[id] = nil; frost[id] = nil; eaves[id] = nil; tanks[id] = nil; rests.removeAll { $0.bank == id }; icicles.removeAll { $0.bank == id }; leaving[id] = nil }
    /// From the top of the screen downwards, one ledge after the other: what falls is still in the air when the next one lets go.
    func shakeOff() { for d in banks.values { release(shelf(d), .zero, late: Float(d.rect.minY - frame.minY) / H * 1.1) } }
    /// An icon of the Dock jumps: most of its snow goes up, and some of that comes down on the Dock again.
    func hop(_ r: ClosedRange<Double>) {
        guard let k = dock, let b = banks[Bank.dock], k.rest.minX >= frame.minX - 1, k.rest.maxX <= frame.maxX + 1 else { return }
        let a = b.column(Float(r.lowerBound - k.rest.minX)), e = b.column(Float(r.upperBound - k.rest.minX)); guard e > a + 4 else { return }
        release(shelf(b), [0, -250], part: a..<e, leave: 1.2, back: true); lastFrontHand = now
    }
    var bare: Bool { !pref.village && !Trim.shared.isOut && banks.values.allSatisfy { $0.stands == nil } && clean }
    /// There is no snow left, neither in the air nor on anything.
    var clean: Bool { coming.lumps.isEmpty && coming.dust.isEmpty && coming.drops.isEmpty && coming.icicles.isEmpty && flakes.isEmpty && lumps.isEmpty && dust.isEmpty && shards.isEmpty && drops.isEmpty && eaves.isEmpty && banks.values.allSatisfy { ($0.h.max() ?? 0) < 0.12 } && frost.values.allSatisfy { $0.allSatisfy { $0.len < 0.5 } } }

    var visible: Bool { front.map { $0.visible || back!.visible } ?? (pretend?.hidden != true) }
    /// Something is in view that needs the full frame rate. Snow in front of the windows always does; behind them, only while a good part of the desk is open.
    var lively: Bool { visible && (!quietFront || !flakes.isEmpty && (pref.inFront || (back?.visible ?? true) && bareDesk > 0.12) || Trim.shared.rush(self)) }

    func shelf(_ d: Bank) -> Shelf {
        if d.id == Bank.dock, let k = dock { let x0 = Float(k.now.minX - frame.minX); return Shelf(d: d, o: [x0, Float(k.now.minY - frame.minY)], w: Float(k.now.width), at: k.calm ? nil : d.h.indices.map { Float(k.place(k.rest.minX + Double($0) * 2) - frame.minX) }, caps: k.caps.map { var c = $0; c.from -= frame.minX; c.to -= frame.minX; return c }) }
        return Shelf(d: d, o: place(d), w: Float(d.rect.width), at: nil)
    }

    // MARK: things that happen by themselves
    var typing: Bool { pretend?.typing ?? (CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown) < 2.5) }
    /// All displays keep the same quiet between two falls.
    private static var fell = 0.0; private var fellHere = 0.0
    /// The same for icicles that come off by themselves.
    static var lastIce = 0.0
    private var lastFall: Double { get { pretend?.linked == false ? fellHere : Scene.fell } set { if pretend?.linked == false { fellHere = newValue } else { Scene.fell = newValue } } }

    /// The world is never finished: what gets too heavy begins to move. One thing at a time, with quiet between, and not on the window somebody is typing in. (Slides.swift says how it moves.)
    private func happen(_ dt: Float, _ ledges: [Shelf]) {
        if now - lastFall > 8 { chain = 0 }; lastTry += Double(dt); if Scene.piling { lastFall = now }                                          // snow that is piled up on demand stays, for a start
        guard lastTry > 0.4, pref.snowing, !calmed, !Scene.piling else { return }; lastTry = 0
        let rest = max(2.2, 34 / Double(max(1, hurry)))
        for l in ledges.shuffled() where l.d.slides.isEmpty && mine(l.d) && !(typing && l.d.id == ahead) {
            // Snow that is hit from above may follow at once, but not more than three times in a row. Otherwise there is quiet between two falls, less of it where far too much has piled up.
            guard let (s, load) = l.d.overload(sky.T) else { continue }; let hit = l.d.jolt > 0.05 && chain < 3
            if !hit, now - lastFall < rest / Double(pow(max(1, load / 2), 3)) || l.d.id == Bank.dock && dock?.calm == false { continue }
            chain = hit ? chain + 1 : 0; l.d.slides.append(s); lastFall = now; return
        }
        if rnd(0, 1) < 0.05 * min(6, hurry), let l = ledges.randomElement(), mine(l.d), l.d.slides.isEmpty, !(typing && l.d.id == ahead), let s = l.d.trickle(sky.T) { l.d.slides.append(s) }
        if now - lastFall > rest * 2.4, let l = ledges.randomElement(), mine(l.d), !(typing && l.d.id == ahead), tooLong(l) { lastFall = now }
    }

    /// The Mac slept, or the desk was not in sight for long: the weather went on.
    private func meanwhile(_ seconds: Double, _ banks: [Bank]) {
        let steps = min(48, max(1, Int(seconds / 600))); var fallen: Float = 0, thaw: Float = 0
        for k in (0..<steps).reversed() { let c = Climate.at(Date(timeIntervalSinceNow: Scene.shift - seconds * Double(k) / Double(steps)), pref.amount), minutes = Float(seconds / 60 / Double(steps)); if c.T > 0.3 { thaw += minutes * c.T * 0.4; fallen = max(0, fallen - minutes * c.T * 0.4) } else { fallen += minutes * c.R * 0.5 } }
        if !falling { fallen = 0 }; if !pref.snowing { thaw = 999 }                                                     // switched off before: all of it has melted
        for d in banks { d.sleep(fallen: min(fallen, d.limit * 0.8), thaw: thaw) }
        if pref.snowing, sky.clear > 0.4, sky.T < -3 { for d in banks { let was = hurry; hurry = 60; for _ in 0..<Int(min(60, seconds / 10)) { grow(d, 0.1) }; hurry = was } }
    }

}

// MARK: one frame

extension Scene {
    func step(_ dt: Float, _ time: Double) {
        guard visible else { return }                                                           // full-screen apps, locked screen: nobody sees it
        now = time; admit(now); tick += 1; if now - lastRate > (hurry > 1 ? 0.1 : 2) { lastRate = now; weather(); if tick % 12 == 1 { wallpaper() }; let deep = pref.depth.limit; for d in banks.values { d.limit = deep * (d.id == ahead ? 0.8 : 1) } }
        let m = pretend?.hand ?? script() ?? { let l = NSEvent.mouseLocation; return V2(Float(l.x - frame.minX), Float((NSScreen.screens.first?.frame.height ?? 0) - l.y - frame.minY)) }()
        let gone = now - lastStep; if gone > 0.25 { hand = m; handV = .zero }                             // after a pause the pointer has not moved, it is just somewhere else
        let from = hand, hv = (m - hand) / dt; hand = m; poll(dt); lastStep = now
        let real = clock; if lastSeen > 0, real - lastSeen > 900 {                                       // what was in the air has long come down, and so has what fell when a window went away meanwhile
            faded += lumps.reduce(0) { $0 + $1.load * $1.grains.reduce(0) { $0 + $1.r * $1.r * 2.4 } } + dust.reduce(0) { $0 + $1.area }
            lumps = []; dust = []; drops = []; shards = []; icicles = []; banks.values.forEach { $0.level() }; if pretend == nil, real - lastSeen > 3600 { Climate.begin() } }; lastSeen = real                          // whoever comes back after a long time finds it snowing
        for d in banks.values where d.lived != now && real - d.at > 900 && mine(d) { meanwhile(real - d.at, [d]); d.at = real }          // nobody has looked after this snow for long, wherever it was: the weather went on there too
        let calm = calmed; if calm != wasCalm { wasCalm = calm; if calm { flakes = []; air.still(); banks.values.forEach { $0.level() } } }
        handV += ((length(hv) < 9000 ? hv : .zero) - handV) * 0.35
        let here = pref.pointer && m.x > 0 && m.x < W && m.y > 0 && m.y < H, fast = here && length(handV) > 420
        if fast, !calm { air.push(m, handV * 0.35, radius: 30, min(0.35, length(handV) / 5000)) }

        let busy = now - lastMove < 1 || fast || !lumps.isEmpty; airDt = calm ? 0 : airDt + dt                            // calm air changes slowly: every third frame is enough
        if !calm, busy || tick % 3 == 0 {
            let bodies = banks.values.filter { $0.id != Bank.dock }.map { let o = place($0); return Air.Body(x0: o.x, y0: o.y, x1: o.x + Float($0.rect.width), y1: o.y + Float($0.rect.height), vel: $0.vel) }
            let parts = max(1, min(3, (airDt / 0.05).rounded(.up)))                                      // at thirty frames a second two short steps, not a slower wind
            for _ in 0..<Int(parts) { air.step(min(0.05, airDt / parts), now, gust: Climate.gust(now, pref.breeze) + squall, bodies) }; airDt = 0 }

        let ledges = banks.values.sorted { $0.rect.minY < $1.rect.minY }.map(shelf)
        fall(dt, ledges); happen(dt, ledges)
        let thaw: Float = pref.snowing ? 0 : 1                                                          // switched off: what lies there melts, it does not vanish
        let heat: Float = [.nominal: 0, .fair: 2, .serious: 6, .critical: 9][ProcessInfo.processInfo.thermalState] ?? 0    // a Mac that works hard warms its Dock
        var departures: [(Shelf, Spill)] = []
        for l in ledges {
            if here { stroke(l, from, m) }
            grow(l.d, dt); if frost[l.d.id] != nil { let j = length(l.d.pull); if j > 2600 { snap(l, l.d.vel, min(0.25, (j - 2600) / 60000)) } }
            guard l.d.lived != now, mine(l.d) else { continue }; l.d.lived = now; l.d.at = real
            if l.d.id != Bank.dock { gather(l.d) }                                                             // this display may just have taken the window over
            let T = sky.T + (l.d.id == Bank.dock ? heat : l.d.id == ahead ? 0.6 : 0)                          // the window in use is a little warmer than the others
            let spills = l.d.step(dt, T, thaw: thaw, hurry: hurry) { coord in
                guard !calm else { return 0 }
                let position = l.at == nil ? l.o.x + coord : l.x(l.d.column(coord))
                return self.air.wind([position, l.o.y - 16]).x - l.d.vel.x
            }
            for event in spills {
                if event.lip { spill(event, l) } else { departures.append((l, event)) }
            }
            dwell(dt, l); drip(dt, l); rattle(l, m, here)
        }
        Trim.shared.step(self, dt); tumble(dt, ledges); drift(dt, ledges); rain(dt, ledges)
        // These grains left at the end of this tick. Show their contact once
        // before the next wind step can move them several pixels away.
        for (ledge, event) in departures { spill(event, ledge) }
        pass()
        if front != nil { show(ledges, thaw) }
    }

    /// What the weather of this display sounds like now.
    func heard(_ now: Double) -> Sound.Desk {
        let wet = sky.T > 0.3 || !pref.snowing; return Sound.Desk(snow: falling ? min(1, (sky.R / 2.5).squareRoot()) : 0, wind: pref.snowing ? Climate.gust(now, pref.breeze) + squall : 0, thaw: wet && !banks.isEmpty && !eaves.isEmpty ? 0.7 : 0) }
    /// Something can be heard at x on this display. On several displays the sound goes from the left edge of the first to the right edge of the last one.
    func sound(_ n: Sound.Noise, _ x: Float, _ power: Float) {
        guard pref.sound, pretend == nil || Sound.shared.offline else { return }; var a = frame.minX, b = frame.maxX; for o in others() { a = min(a, o.frame.minX); b = max(b, o.frame.maxX) }
        Sound.shared.hit(n, Float((frame.minX + Double(x) - a) / max(1, b - a)) * 2 - 1, power) }

    /// The wind separates grains by velocity after they leave the snow.
    private func blow(_ event: Spill, from ledge: Shelf, column: Int) {
        let source = ledge.x(column)
        let layer = ledge.snowLayer(source)
        // Keep hidden or subpixel powder in the mass balance without
        // drawing a brighter grain in front of the occluding window.
        guard ledge.d.open[column], ledge.d.seen[column] > 0.5, layer.depth * scale >= 1 else {
            faded += event.area
            return
        }
        let origin = V2(source, ledge.o.y - layer.top) + ahead(ledge.d)
        var remaining = event.area
        while remaining > 0 {
            let grain = min(remaining, rnd(0.3, 1.3))
            remaining -= grain
            let velocity = V2(event.vel.x * rnd(0.8, 1.1), -event.vel.y)
            add(Dust(p: origin, v: velocity, size: rnd(0.36, 0.82), fall: rnd(4, 40),
                     tau: 0.09, life: rnd(0.7, 2.6), tone: rnd(0.8, 1), area: grain))
        }
    }

    /// Snow that has just left a bank.
    func spill(_ s: Spill, _ l: Shelf) {
        let c = l.d.column(s.x), x = s.x < 0 ? l.o.x + s.x : s.x >= Float(l.d.h.count) * 2 - 3 ? l.o.x + l.w : l.x(c)
        if s.blown { blow(s, from: l, column: c); return }
        if !s.lip, s.tool == nil {
            // A side slide leaves at its last visible contact, before the glass curves away.
            guard let origin = l.slideExit(left: s.x < 0, scale: scale) else {
                if l.d.id == Bank.dock {
                    below += s.area
                } else {
                    // Snow that passed behind a window can still reach a lower ledge.
                    let lower = banks.values.filter { $0.rect.minY > l.d.rect.minY }
                    let grain = Dust(p: [x, l.o.y], v: .zero, area: s.area)
                    sift(grain, lower.sorted { $0.rect.minY < $1.rect.minY }.map(shelf))
                }
                return
            }
            crumble(origin + ahead(l.d), s.area, [s.vel.x * rnd(0.8, 1.15), -s.vel.y], l.d.id, attached: true)
            return
        }
        if let t = s.tool { spray([l.o.x + t.x, l.o.y - t.y], [s.vel.x, -s.vel.y], s.area, l.d.bond[c], l.d.id); return }
        if s.lip { sound(.slide, x, smooth(1, 60, s.area)); crumble([x, l.o.y - l.d.base[c] + (s.low > 0 ? s.low : 6)], s.area, [s.vel.x, -s.vel.y], l.d.id, late: s.low > 0 ? 0 : rnd(0, 0.3), size: s.size); if s.size.x > 12 { snap(l, .zero, 9, s.x - s.size.x / 2...s.x + s.size.x / 2) } }
    }

    /// The pointer goes through snow like a finger.
    private func stroke(_ l: Shelf, _ a: V2, _ b: V2) {
        let way = length(b - a); guard way > 0.2, way < 900 else { return }
        let r: Float = 6.5, top = (l.d.h.max() ?? 0) + (l.at == nil ? 0 : 20), y = l.o.y; if top < 0.6 || max(a.x, b.x) < l.o.x - r || min(a.x, b.x) > l.o.x + l.w + r || min(a.y, b.y) > y + 3 || max(a.y, b.y) < y - top - r { return }
        // Only the part of the way that lies above the ledge, and only where no window is in front.
        func c(_ p: V2) -> V2 { [l.local(p.x), y - p.y] }
        var p = c(a), q = c(b); let low: Float = 1.5; if p.y < low, q.y < low { return }
        if p.y < low { p += (q - p) * ((low - p.y) / (q.y - p.y)) } else if q.y < low { q += (p - q) * ((low - q.y) / (p.y - q.y)) }
        guard l.d.open[l.d.column((p.x + q.x) / 2)] else { return }
        let c0 = l.d.column((p.x + q.x) / 2), into = min(1, (l.d.base[c0] + l.d.h[c0] - min(p.y, q.y) + r) / 14)                                 // how deep the finger is in
        if into > 0.1 { sound(l.d.bond[c0] > 0.45 || pref.feel == .clumps ? .crunch : .brush, l.o.x + q.x, into * (0.10 + 0.9 * smooth(30, 1500, length(handV)))) }
        for s in l.d.plough(p, q, r, speed: length(handV)) { spill(s, l) }; lastFrontHand = now
    }

    private static let born = CACurrentMediaTime()
    static func start() { _ = born }
    /// Tests can move an imaginary pointer: --hand x0,y0,x1,y1,start,seconds
    private func script() -> V2? {
        guard let a = opt("hand")?.split(separator: ",").compactMap({ Float($0) }), a.count == 6 else { return opt("screen") == nil ? nil : [-999, -999] }
        let t = Float(now - Scene.born) - a[4]; if t < 0 || t > a[5] { return [-999, -999] }
        let s = 0.5 - 0.5 * cos(t / a[5] * .pi * 4); return [a[0] + (a[2] - a[0]) * s, a[1] + (a[3] - a[1]) * s]
    }

    // MARK: drawing
    var uniforms: Uniforms { let dark = NSApp?.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return Uniforms(size: [W, H], scale: scale, time: Float(now.truncatingRemainder(dividingBy: 4096)), dark: dark ? 0.45 : 0.4 * night, look: pref.look.style, bank: Float(pref.look.number), craft: pref.look.craft, sky: glow) }

    /// What there is to draw: behind the windows, behind the Dock, and in front of everything.
    func pictures(_ ledges: [Shelf], front all: Bool = true) -> (back: Drawing, under: Drawing, front: Drawing) {
        var b = Drawing(), u = Drawing(), f = Drawing(); let air = flakes.isEmpty ? [] : drawFlakes()
        if pref.inFront { f.flakes = air } else { b.flakes = air }
        guard all else { return (b, u, f) }; let ledges = ledges.map { l in let a = ahead(l.d); return a == .zero ? l : Shelf(d: l.d, o: l.o + a, w: l.w, at: l.at) }
        // From the window farthest behind to the one in front, so that the snow of a window never lies over what stands on one before it.
        let place = Dictionary(stack.enumerated().map { ($1.id, $0) }) { a, _ in a }, trim = Trim.shared.easels(self); f.high = trim?.dock
        for l in ledges.sorted(by: { place[$0.d.id] ?? .max > place[$1.d.id] ?? .max }) { if l.d.id == Bank.dock { l.draw(into: &u, strata: pref.look.layered); continue }
            let t = trim?.on[l.d.id]; f.homes += drawHomes([l]); f.stems += drawFrost([l]); l.draw(into: &f, strata: pref.look.layered); f.steps.append(.init(homes: f.homes.count, low: t?.low, stems: f.stems.count, banks: f.banks.count, high: t?.high)) }
        let e = drawEaves(ledges); f.cones = e.cones; let low = ledges.filter { $0.d.id == Bank.dock }; u.homes = drawHomes(low); u.stems = drawFrost(low, loose: false)
        drawPieces(into: &f); f.flakes += e.drops
        return (b, u, f)
    }

    /// Something in front of the windows moves.
    func stirs(_ ledges: [Shelf]) -> Bool {
        !lumps.isEmpty || !shards.isEmpty || !drops.isEmpty || dust.contains { $0.p.x > -9 && $0.p.x < W + 9 && $0.p.y > -9 && $0.p.y < H + 9 } || icicles.contains { $0.bank == nil } || (pref.inFront && !flakes.isEmpty) || now - lastMove < 1 || now - lastFrontHand < 0.4 || ledges.contains { $0.d.awake > 0.3 } }

    /// The falling snow lies behind the windows: when they cover the desk it is not drawn. The front is redrawn often only while something in it moves.
    private func show(_ ledges: [Shelf], _ thaw: Float) {
        guard let back, let under, let front else { return }
        let pace = Trim.shared.pace(self), moving = thaw > 0 && (!clean || banks.values.contains { $0.stands?.contains { $0.up > 0 && $0.up < 1 || $0.cap > 0 } == true }) || hurry > 1 || pace == 3 || stirs(ledges)
        let draw = moving || pace == 2 || pace == 1 && tick % 3 == 0 || !quietFront || tick % (rests.isEmpty && eaves.isEmpty ? 10 : 4) == 0, p = pictures(ledges, front: draw), u = uniforms
        if let b = blurred { back.paper(b, paperRound); under.paper(b, paperRound); front.paper(b, paperRound) }
        if pref.inFront || back.visible || p.back.flakes.isEmpty { back.draw(u, p.back) }
        if draw { front.draw(u, p.front); under.draw(u, p.under) }
        quietFront = !moving
    }
}

/// A ledge as the falling things see it. Its columns stand two points apart, except on a Dock whose icons have spread out: then `at` says where each one is.
struct Shelf { let d: Bank, o: V2, w: Float, at: [Float]?; var caps: [DockShape.Cap] = []
    func x(_ c: Int) -> Float { at.map { $0[max(0, min($0.count - 1, c))] } ?? o.x + Float(c) * 2 }
    /// From a place on the screen to a place along the resting ledge.
    func local(_ x: Float) -> Float {
        guard let at, at.count > 2 else { return x - o.x }; if x <= at[0] { return x - at[0] }; if x >= at[at.count - 1] { return Float(at.count - 1) * 2 + x - at[at.count - 1] }
        var a = 0, b = at.count - 1; while b - a > 1 { let m = (a + b) / 2; if at[m] <= x { a = m } else { b = m } }; return (Float(a) + (x - at[a]) / max(0.01, at[b] - at[a])) * 2
    }
    // Only a spreading Dock stretches the two-point material columns. The
    // collision surface and the single rendered bank use the same Jacobian.
    func thicknessScale(_ i: Int) -> Float {
        guard let at, at.count > 1 else { return 1 }
        let j = min(i, at.count - 2)
        return 2 / max(1.2, at[j+1] - at[j])
    }
    func sample(_ x: Float) -> (Int, Float) {
        let u = max(0, local(x) / 2), i = min(d.h.count - 2, Int(u))
        return (i, min(1, u - Float(i)))
    }
    /// Rounded ledges use the same arc and loss of cover as
    /// bankSlice in fresh.metal. Distances here are on screen after stretching.
    func snowLayer(_ position: Float) -> (top: Float, depth: Float) {
        let (index, fraction) = sample(position)
        let left = (1 - fraction) * thicknessScale(index)
        let right = fraction * thicknessScale(index + 1)
        var depth = d.h[index] * left + d.h[index + 1] * right
        var base = d.base[index] * (1 - fraction) + d.base[index + 1] * fraction
        base -= d.sink[index] * left + d.sink[index + 1] * right
        let inset = max(0, min(position - o.x, o.x + w - position))
        let radius = d.radius
        if inset < radius {
            let offset = radius - inset
            base -= radius - sqrt(max(0, radius * radius - offset * offset))
            let end = 1 - min(1, max(0, (inset / radius - 0.12) / 0.58))
            depth *= 1 - end * end * end
        }
        return (base + depth, depth)
    }

    func slideExit(left: Bool, scale: Float) -> V2? {
        for offset in d.h.indices {
            let column = left ? offset : d.h.count - 1 - offset
            let position = x(column)
            let inset = left ? position - o.x : o.x + w - position
            guard inset <= d.radius, d.open[column], d.seen[column] > 0.5 else { return nil }
            if inset <= 0.12 * d.radius { continue }
            // Do not bridge a dry gap to borrow a more distant pile.
            guard d.h[column] > 0.15 else { return nil }
            let layer = snowLayer(position)
            if layer.depth * scale >= 1 { return [position, o.y - layer.top] }
        }
        return nil
    }
    /// Height of the snow surface under x on the screen.
    func top(_ x: Float) -> (y: Float, column: Int)? {
        guard x > o.x, x < o.x + w else { return nil }
        let c = d.column(local(x))
        guard d.open[c] else { return nil }
        let curved = min(x - o.x, o.x + w - x) < d.radius
        return (o.y - (at == nil && !curved ? d.top(c) : snowLayer(x).top), c)
    }

    func draw(into p: inout Drawing, strata: Bool) {
        guard let top = d.h.max(), top > 0.15 else { return }
        if top < 1.6 && length(d.vel) > 40 { return }                         // a mere film would trail behind a fast window as a bright line
        let first = UInt32(p.columns.count), high = d.base.max() ?? 0, low = min(at == nil ? d.base.min() ?? 0 : 0, -(d.sink.max() ?? 0))
        p.banks.append(Ledge(origin: o, width: w, radius: d.radius, first: first, count: 0, top: top * 1.35 + 5 + high, seed: d.seed, lean: d.lean, slip: d.slip, low: low))
        /// Any extra depth at the contact is tucked behind the icon.
        func add(_ i: Int, _ f: Float = 0, more: Float = 0) {
            let k = thicknessScale(i)
            func read(_ i: Int) -> Column { let k = thicknessScale(i); return Column(a: [d.h[i] * k, d.lip[i], d.seen[i], d.base[i] - d.sink[i] * k], b: [d.den[i] / Bank.packed, d.bond[i], d.wet, d.crust[i]]) }
            var c = read(i); if f > 0 { let e = read(i + 1); c.a += (e.a - c.a) * f; c.b += (e.b - c.b) * f }; let deep = more * smooth(0.1, 0.8, c.a.x); c.a.x += deep; c.a.w -= deep; p.columns.append(c)
            if strata { var a = SIMD4<Float>(), b = SIMD4<Float>(); for j in 0..<min(8, d.lines.count) { let y = min(d.h[i], d.lines[j][i]) * k + deep; if j < 4 { a[j] = y } else { b[j - 4] = y } }; p.lines.append(a); p.lines.append(b) } }
        if at == nil { for i in d.h.indices { add(i) } } else {
            // A lifted column leaves its old spot. Extend its underside only
            // behind the round icon, without changing the height of the crest.
            let n = Int(w / 2) + 1
            for j in 0..<n {
                let u = o.x + Float(j) * 2, (i, t) = sample(u)
                let y = d.base[i] * (1 - t) + d.base[i+1] * t
                var overlap: Float = 0
                if y > 0 {
                    let c = contactAt(u)
                    if c.height > 0 && y-c.height < 4 {
                        overlap = min(y, max(0, y-c.height) + 1 + 3 * abs(c.slope) / sqrt(1+c.slope*c.slope))
                    }
                }
                add(i, t, more: overlap)
            }
        }
        p.banks[p.banks.count - 1].count = UInt32(p.columns.count) - first
    }
}
