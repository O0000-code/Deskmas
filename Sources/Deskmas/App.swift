// The app: a snowflake in the menu bar, the snow on every screen, and one window for the rest.
import AppKit
import Combine
import IOKit.ps
import SwiftUI

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate, ObservableObject {
    /// Time can run faster for a while: to pile up snow at once, or to see a whole round of weather in a minute.
    enum Rush { case none, fill, round }
    @Published private(set) var rush = Rush.none; private var rushEnd = 0.0
    private var offSince = 0.0, scenes: [Scene] = [], item: NSStatusItem!, link: CADisplayLink?, last = 0.0, power = 0.0, bag: Set<AnyCancellable> = [], window: NSWindow?, frames = 0, full = true
    private let pref = Settings.shared
    private var battery: Bool { IOPSGetProvidingPowerSourceType(nil)?.takeUnretainedValue() as String? == kIOPSBatteryPowerValue }

    func applicationDidFinishLaunching(_ n: Notification) {
        if opt("store") == nil, let id = Bundle.main.bundleIdentifier, case let others = NSRunningApplication.runningApplications(withBundleIdentifier: id).filter({ $0 != .current }), !others.isEmpty {
            if let same = others.first(where: { $0.bundleURL?.standardizedFileURL == Bundle.main.bundleURL.standardizedFileURL }) { same.activate(); exit(0) }                                     // one snowfall is enough
            for o in others { let p = o.processIdentifier; o.terminate(); for _ in 0..<40 where kill(p, 0) == 0 { usleep(50_000) }; if kill(p, 0) == 0 { o.forceTerminate() } } }                                                                     // another copy, an older one as a rule: this one takes over. A copy with a sheet open does not quit when it is asked to
        if Install.offer() { return }
        NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main) { ($0.object as? NSWindow)?.preventsApplicationTerminationWhenModal = false }          // Quit means quit, even while the welcome is open
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength); item.button?.image = NSImage(systemSymbolName: "snowflake", accessibilityDescription: appName)
        let m = NSMenu(); m.delegate = self; item.menu = m
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(spaceChanged), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        pref.$snowing.removeDuplicates().dropFirst().receive(on: RunLoop.main).sink { [weak self] on in if on { Climate.begin(); self?.begin() } }.store(in: &bag)
        pref.$village.removeDuplicates().dropFirst().receive(on: RunLoop.main).sink { [weak self] on in if on { self?.begin() } }.store(in: &bag)
        pref.$decor.combineLatest(pref.$school, pref.$pieces).receive(on: RunLoop.main).sink { [weak self] on, s, _ in Trim.shared.dress(on ? s : nil, Settings.shared.chosen(s)); if on { self?.begin() } }.store(in: &bag)
        pref.$amount.removeDuplicates().dropFirst().sink { _ in Climate.begin() }.store(in: &bag)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(launching(_:)), name: NSWorkspace.willLaunchApplicationNotification, object: nil)
        Climate.begin(); if awake { begin() }
        pref.$sound.removeDuplicates().receive(on: RunLoop.main).sink { [weak self] on in self?.ears(on) }.store(in: &bag)
        if let s = opt("fill").flatMap(Double.init) { fill(s) }; if argv.contains("--lapse") { lapse() }
        if let s = opt("seconds").flatMap(Double.init) { DispatchQueue.main.asyncAfter(deadline: .now() + s) { NSApp.terminate(nil) } }
        if let s = opt("close").flatMap(Double.init) { DispatchQueue.main.asyncAfter(deadline: .now() + s) { self.window?.performClose(nil) } }
        if let s = opt("stop").flatMap(Double.init) { DispatchQueue.main.asyncAfter(deadline: .now() + s) { self.pref.snowing = false } }
        if argv.contains("--menu"), let c = NSScreen.screens.first(where: { Double($0.frame.width) == opt("screen").flatMap(Double.init) }) { DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.menuNeedsUpdate(m); (m.items.first { $0.title.hasPrefix(opt("menu") ?? "-") }?.submenu ?? m).popUp(positioning: nil, at: NSPoint(x: c.frame.midX - 140, y: c.frame.maxY - 60), in: nil) } }          // for a picture of the menu
        if opt("seconds") == nil && !UserDefaults.standard.bool(forKey: "greeted") || argv.contains("--window") { if !UserDefaults.standard.bool(forKey: "greeted"), !argv.contains("--window") { welcome = true }; UserDefaults.standard.set(true, forKey: "greeted"); showWindow() }
    }
    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool { showWindow(); return false }

    // MARK: snow
    /// Something is switched on that lives on the desk.
    private var awake: Bool { pref.snowing || pref.village || pref.decor }
    private func begin() { if scenes.isEmpty { rebuild() } }
    private var layout: String { NSScreen.screens.map { "\($0.frame) \($0.backingScaleFactor)" }.joined() }; private var laidOut = ""
    @objc private func screensChanged() { if awake || !scenes.isEmpty, layout != laidOut || scenes.isEmpty { rebuild() } }          // the Dock and the menu bar report here too
    @objc private func spaceChanged() { Scene.spaceAt = CACurrentMediaTime(); scenes.forEach { $0.idle = 0; $0.wallpaper() } }          // windows with snow on them may be there again
    private func rebuild() {
        if awake { scenes.forEach { $0.handOver() } } else { Scene.forget() }; end(); guard awake else { return }
        guard GPU.kit != nil else { pref.snowing = false; pref.village = false; pref.decor = false; let a = NSAlert(); a.messageText = say("Snow isn’t supported on this Mac.", "此 Mac 无法显示下雪效果。"); a.informativeText = say("Wallpapers and folder icons still work.", "壁纸和文件夹图标仍可正常使用。"); a.runModal(); return }
        laidOut = layout; let falls = falling
        let only = opt("screen").flatMap(Double.init)
        scenes = NSScreen.screens.filter { only == nil || $0.frame.width == only }.map { Scene($0, falling: falls) }
        last = CACurrentMediaTime(); power = 0; frames = 0
        link = scenes.first?.front?.window.contentView?.displayLink(target: self, selector: #selector(tick)); link?.add(to: .main, forMode: .common)
    }
    private func end() { link?.invalidate(); link = nil; scenes.forEach { $0.close() }; scenes = [] }

    private var falling: Bool { pref.snowing && !(pref.restOnBattery && battery) }

    @objc private func tick() {
        let now = CACurrentMediaTime(), dt = Float(min(0.05, max(0.001, now - last))); last = now; hurryOn(now, dt)
        if now - power > 5 { power = now
            full = opt("fps").map { $0 == "60" } ?? !ProcessInfo.processInfo.isLowPowerModeEnabled
            let falls = falling; scenes.forEach { $0.falling = falls } }
        let want = full && scenes.contains(where: \.lively) ? 60 : 30                          // thirty frames a second in Low Power Mode, and while windows hide the falling snow and nothing moves
        if want != frames { frames = want; link?.preferredFrameRateRange = want == 60 ? .init(minimum: 30, maximum: 60, preferred: 60) : .init(minimum: 24, maximum: 30, preferred: 30) }
        for s in scenes { if !pref.snowing { s.falling = false }; if s.falling || !s.bare { s.idle = 0 } else if s.visible { s.idle += 1 }; if s.idle < 60 { s.step(dt, now) } }          // on battery, once everything is gone, nothing is computed
        if awake { offSince = now } else if scenes.allSatisfy(\.bare) || now - offSince > 60 && scenes.allSatisfy({ $0.bare || !$0.visible }) || now - offSince > 150 { end(); Scene.forget() }       // melted, also on displays that nobody can see: nothing left to do
    }
    /// Half an hour of snow in a few seconds.
    func fill(_ seconds: Double = 8) { start(.fill, seconds, 220) }
    /// A hundred minutes of weather in one.
    func lapse() { start(.round, 60, 100) }
    private func start(_ r: Rush, _ seconds: Double, _ pace: Float) { pref.snowing = true; begin(); rush = r; rushEnd = CACurrentMediaTime() + seconds; Scene.piling = r == .fill; scenes.forEach { $0.hurry = pace } }
    private func hurryOn(_ now: Double, _ dt: Float) {
        guard rush != .none else { return }; if rush == .round { Scene.shift += Double(dt) * 100 }
        if now > rushEnd || !pref.snowing { rush = .none; Scene.piling = false; scenes.forEach { $0.hurry = 1 } }
    }
    /// An icon that jumps because its app is starting throws off its snow.
    @objc private func launching(_ n: Notification) {
        guard pref.snowing && pref.onDock || pref.decor, let u = (n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleURL else { return }
        Desk.icon(of: u) { [weak self] r in if self?.pref.snowing == true { self?.scenes.forEach { $0.hop(r) } }; Trim.shared.hop(r) }
    }
    func blow() { let f: Float = 150 * (Bool.random() ? 1 : -1); scenes.forEach { $0.squall = f }; DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { self.scenes.forEach { $0.squall = 0 } } }
    func shakeOff() { scenes.forEach { $0.shakeOff() } }

    // MARK: sound
    private var ear: Timer?
    /// Ten times a second the sound hears what the first display is doing. There is no timer while it is off.
    private func ears(_ on: Bool) {
        if on, ear == nil { let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.listen() }; t.tolerance = 0.03; RunLoop.main.add(t, forMode: .common); ear = t } }
    private func listen() {
        let now = CACurrentMediaTime(); Sound.shared.desk = scenes.first?.heard(now) ?? Sound.Desk()
        Sound.shared.tick(0.1, now); if !pref.sound, !Sound.shared.running { ear?.invalidate(); ear = nil }
    }

    // MARK: menu and window
    /// From what one does every day to what one does once: on or off, how it looks, something to play with, the desk itself. Every line that opens a list says what is chosen in it.
    func menuNeedsUpdate(_ m: NSMenu) {
        m.removeAllItems(); m.autoenablesItems = false; let pref = pref, on = pref.snowing
        let head = NSMenuItem(), view = NSHostingView(rootView: MenuHead().environmentObject(pref)); view.frame.size = NSSize(width: max(270, view.fittingSize.width), height: view.fittingSize.height); view.autoresizingMask = .width; head.view = view; m.addItem(head)
        if DockAccess.shared.missing { m.add(say("Allow snow on the Dock…", "允许程序坞积雪…"), "exclamationmark.triangle") { [self] in showWindow(.place, guide: true) } }

        m.title(say("Snow", "雪景"))
        m.list(say("Look", "外观"), "snowflake", pref.look.title) { l in l.choose(Look.allCases, pref.look, \.title) { pref.look = $0 } }
        m.list(say("Weather", "天气"), "cloud.snow", pref.amount.title) { l in
            l.title(say("Snowfall", "降雪")); l.choose(Amount.allCases, pref.amount, \.title) { pref.amount = $0 }
            l.title(say("Snow type", "雪质")); l.choose(Feel.allCases, pref.feel, \.title) { pref.feel = $0 }
            l.title(say("Depth", "积雪厚度")); l.choose(Depth.allCases, pref.depth, \.title) { pref.depth = $0 }
            l.title(say("Wind", "风力")); l.choose(Breeze.allCases, pref.breeze, \.title) { pref.breeze = $0 } }
        m.list(say("Sound", "声音"), pref.sound ? "speaker.wave.2" : "speaker.slash", pref.sound ? pref.place == .none ? say("On", "开") : pref.place.title : say("Off", "关")) { l in
            l.add(say("Enable sound", "启用声音"), on: pref.sound) { pref.sound.toggle() }
            l.title(say("Ambience", "环境音")); l.choose(Place.allCases, pref.sound ? pref.place : nil, \.title) { pref.place = $0; pref.sound = true }
            l.title(say("Music", "音乐")); l.choose(Tune.allCases, pref.sound ? pref.tune : nil, \.title) { pref.tune = $0; if $0 != .none { pref.sound = true } } }
        m.add(say("Winter village", "雪里人家"), "house", on: pref.village) { pref.village.toggle() }

        m.list(say("Decorations", "装饰"), "gift", pref.decor ? pref.school.title : say("Off", "关")) { l in
            l.add(say("Show decorations", "显示装饰"), on: pref.decor) { pref.decor.toggle() }
            l.title(say("Style", "风格")); l.choose(School.allCases, pref.decor ? pref.school : nil, \.title) { pref.school = $0; pref.decor = true }
            l.title(say("Lamps and candles", "灯光")); l.choose(Lamps.allCases, pref.decor ? pref.lamps : nil, \.title) { pref.lamps = $0 }
            l.addItem(.separator()); l.add(say("Choose decorations…", "选取装饰…"), nil) { [self] in showWindow(.trim) } }

        m.title(say("Quick actions", "快捷操作"))
        m.add(say("Pile up snow", "快速积雪"), "arrow.down.to.line", enabled: rush == .none) { [self] in fill() }
        m.add(say("Gust of wind", "吹一阵风"), "wind", enabled: on) { [self] in blow() }
        m.add(say("Shake off snow", "抖落积雪"), "arrow.up.and.down", enabled: on) { [self] in shakeOff() }
        m.add(say("Fast-forward the weather", "快进天气"), "goforward", enabled: rush == .none) { [self] in lapse() }

        m.title(say("Desktop", "桌面"))
        m.add(say("Wallpapers…", "壁纸…"), "photo") { [self] in showWindow(.wallpapers) }
        m.add(say("Folder icons…", "文件夹图标…"), "folder") { [self] in showWindow(.icons) }
        m.addItem(.separator())
        m.add(say("Settings…", "设置…"), "gearshape", key: ",") { [self] in showWindow() }
        m.add(say("Quit \(appName)", "退出\(appName)"), "power", key: "q") { NSApp.terminate(nil) }
    }
    /// Which page the window shows. The menu can ask for one.
    @Published var page: Page? = opt("page").flatMap(Page.init) ?? .look
    @Published var guide = false
    @Published var sources = opt("sources") != nil
    @Published var welcome = opt("welcome") != nil
    func showWindow(_ p: Page? = nil, guide g: Bool = false) {
        if let p { page = p }; if g { DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self.guide = true } }
        if window == nil {
            let c = NSHostingController(rootView: MainView().environmentObject(self).environmentObject(pref)); let w = NSWindow(contentViewController: c)
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]; w.isReleasedWhenClosed = false; w.titlebarAppearsTransparent = true
            w.setContentSize(NSSize(width: 1020, height: 700)); w.contentMinSize = NSSize(width: 860, height: 560); w.center(); w.delegate = self; window = w
            $page.sink { [weak c] in c?.title = ($0 ?? .look).title }.store(in: &bag)          // the window takes its title from the controller, not from SwiftUI
            if let s = opt("screen").flatMap(Double.init), let c = NSScreen.screens.first(where: { $0.frame.width == s }) { w.setFrameOrigin(NSPoint(x: c.frame.midX - w.frame.width / 2, y: c.frame.midY - w.frame.height / 2)) }
        }
        if opt("screen") == nil || argv.contains("--regular") { inDock(true) }; if opt("screen") == nil { NSApp.activate(ignoringOtherApps: true); window?.makeKeyAndOrderFront(nil) } else { window?.orderFrontRegardless() }
    }
    func windowWillClose(_ n: Notification) { inDock(false) }
    /// While the window is open the app stands in the Dock and in the app switcher like any other, so that the window can be found again. Afterwards only the snowflake in the menu bar is left.
    private func inDock(_ on: Bool) {
        if on, NSApp.mainMenu == nil {
            let bar = NSMenu(); func menu(_ t: String, _ f: (NSMenu) -> Void) { let i = NSMenuItem(), m = NSMenu(title: t); f(m); i.submenu = m; bar.addItem(i) }
            func line(_ m: NSMenu, _ t: String, _ a: Selector, _ k: String, _ mask: NSEvent.ModifierFlags = .command) { let i = NSMenuItem(title: t, action: a, keyEquivalent: k); i.keyEquivalentModifierMask = mask; m.addItem(i) }
            menu(appName) { m in line(m, say("Hide \(appName)", "隐藏\(appName)"), #selector(NSApplication.hide(_:)), "h"); line(m, say("Hide Others", "隐藏其他"), #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]); m.addItem(.separator()); line(m, say("Quit \(appName)", "退出\(appName)"), #selector(NSApplication.terminate(_:)), "q") }
            menu(say("Window", "窗口")) { m in line(m, say("Close", "关闭"), #selector(NSWindow.performClose(_:)), "w"); line(m, say("Minimize", "最小化"), #selector(NSWindow.performMiniaturize(_:)), "m"); line(m, say("Zoom", "缩放"), #selector(NSWindow.performZoom(_:)), "") }
            NSApp.mainMenu = bar }
        NSApp.setActivationPolicy(on ? .regular : .accessory)
    }
}
private final class Item: NSMenuItem {
    let f: (() -> Void)?
    init(_ t: String, _ f: (() -> Void)?) { self.f = f; super.init(title: t, action: #selector(go), keyEquivalent: ""); target = self }
    required init(coder: NSCoder) { fatalError() }
    @objc func go() { f?() }
}
private extension NSMenu {
    @discardableResult func add(_ t: String, _ symbol: String? = nil, on: Bool = false, enabled: Bool = true, key: String = "", _ f: (() -> Void)?) -> NSMenuItem {
        let i = Item(t, f); i.state = on ? .on : .off; i.isEnabled = enabled && f != nil; i.keyEquivalent = key; if let symbol { i.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil) }; addItem(i); return i }
    func title(_ t: String) { addItem(.sectionHeader(title: t)) }
    func list(_ t: String, _ symbol: String, _ now: String, _ fill: (NSMenu) -> Void) {
        let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""), l = NSMenu(title: t); l.autoenablesItems = false; fill(l); i.submenu = l; i.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        let s = NSMutableAttributedString(string: t, attributes: [.font: NSFont.menuFont(ofSize: 0)]); s.append(NSAttributedString(string: "   " + now, attributes: [.font: NSFont.menuFont(ofSize: 0), .foregroundColor: NSColor.secondaryLabelColor])); i.attributedTitle = s; addItem(i) }
    func choose<T: Equatable>(_ all: [T], _ now: T?, _ name: (T) -> String, _ pick: @escaping (T) -> Void) { for a in all { add(name(a), on: a == now) { pick(a) } } }
}
/// The first line of the menu: the switch, and what the sky is doing.
struct MenuHead: View {
    @EnvironmentObject var pref: Settings
    var body: some View {
        let w = Climate.words(Date(timeIntervalSinceNow: Scene.shift), pref.amount)
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(say("Let it snow", "下雪")).fontWeight(.semibold)
                Text(pref.snowing ? [w.now, w.next].compactMap { $0 }.joined(separator: say(", ", "，")) : say("Off", "已关闭")).font(.subheadline).foregroundStyle(.secondary).lineLimit(1) }
            Spacer(minLength: 16)
            Toggle(say("Let it snow", "下雪"), isOn: $pref.snowing).toggleStyle(MenuSwitch())
        }.padding(.horizontal, 14).padding(.vertical, 7)
    }
}
/// A menu is never the active window, and there the system draws a switch in grey, whether it is on or off. This one keeps its colour.
struct MenuSwitch: ToggleStyle {
    func makeBody(configuration c: Configuration) -> some View {
        Capsule().fill(c.isOn ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.quaternary)).frame(width: 36, height: 20)
            .overlay(alignment: c.isOn ? .trailing : .leading) { Capsule().fill(.white).shadow(color: .black.opacity(0.2), radius: 1, y: 0.5).frame(width: 21, height: 16).padding(2) }
            .animation(.snappy(duration: 0.18), value: c.isOn).contentShape(Capsule()).onTapGesture { c.isOn.toggle() }
            .accessibilityRepresentation { Toggle(isOn: c.$isOn) { c.label } } }
}
