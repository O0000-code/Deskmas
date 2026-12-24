// The one window. On the left the snow, the desk, the app; every page answers one question.
import Combine
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

enum Page: String, CaseIterable, Identifiable { case look, weather, place, sound, trim, wallpapers, icons, general
    var id: Self { self }
    var title: String { switch self { case .look: say("Look", "外观"); case .weather: say("Weather", "天气"); case .place: say("Placement", "位置"); case .sound: say("Sound", "声音"); case .trim: say("Decorations", "装饰"); case .wallpapers: say("Wallpapers", "壁纸"); case .icons: say("Folder icons", "文件夹图标"); case .general: say("General", "通用") } }
    var symbol: String { switch self { case .look: "snowflake"; case .weather: "cloud.snow"; case .place: "macwindow"; case .sound: "speaker.wave.2"; case .trim: "gift"; case .wallpapers: "photo"; case .icons: "folder"; case .general: "gearshape" } }
}

struct MainView: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings; @ObservedObject private var access = DockAccess.shared
    private let groups: [(String, [Page])] = [(say("Snow", "雪景"), [.look, .weather, .place, .sound]), (say("Desktop", "桌面"), [.trim, .wallpapers, .icons]), (say("App", "应用"), [.general])]
    var body: some View {
        NavigationSplitView {
            List(selection: $app.page) { ForEach(groups, id: \.0) { g in Section(g.0) { ForEach(g.1) { p in Label(p.title, systemImage: p.symbol).badge(p == .place && access.missing ? Text("!") : nil).tag(p) } } } }
                .safeAreaInset(edge: .top, spacing: 0) { SnowSwitch().padding(.horizontal, 12).padding(.vertical, 8) }
                .navigationSplitViewColumnWidth(min: 196, ideal: 212, max: 250)
        } detail: {
            switch app.page ?? .look { case .look: LookPage(); case .weather: WeatherPage(); case .place: PlacePage(); case .sound: SoundPage(); case .trim: TrimPage(); case .wallpapers: WallpaperPage(); case .icons: IconPage(); case .general: GeneralPage() }
        }
        .sheet(isPresented: $app.guide) { DockGuide().environmentObject(pref) }
        .sheet(isPresented: $app.sources) { Sources() }
        .sheet(isPresented: $app.welcome) { Welcome().environmentObject(app).environmentObject(pref) }
    }
}

/// Always in sight, whatever page is open: is it snowing, and what comes next.
private struct SnowSwitch: View {
    @EnvironmentObject var pref: Settings; @State private var sky = Climate.words(Date(timeIntervalSinceNow: Scene.shift), Settings.shared.amount)
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack { Text(say("Let it snow", "下雪")).fontWeight(.semibold); Spacer(); Toggle(say("Let it snow", "下雪"), isOn: $pref.snowing).toggleStyle(.switch).labelsHidden().controlSize(.small) }
            Text(pref.snowing ? sky.now : say("Off. Snow on the desktop will melt.", "已关闭，积雪会逐渐融化")).font(.subheadline).foregroundStyle(.secondary)
            if pref.snowing, let n = sky.next { Text(n).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
            .onReceive(clock) { _ in sky = Climate.words(Date(timeIntervalSinceNow: Scene.shift), pref.amount) }
    }
}

/// The first time: what it does, where it is, and one button.
struct Welcome: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings; @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 0) {
            Picture(url: resource("welcome.jpg"), width: 1000).frame(width: 520, height: 210).clipped()
            VStack(alignment: .leading, spacing: 18) {
                Text(say("Welcome to \(appName)", "欢迎使用\(appName)")).font(.title).fontWeight(.semibold)
                VStack(alignment: .leading, spacing: 14) {
                    row("macwindow", say("Snow on your windows", "窗口积雪"), say("Drag or shake a window, or push the snow with the pointer.", "拖动或摇晃窗口，也可以用指针推开积雪。"))
                    row("dock.rectangle", say("Snow on the Dock", "程序坞积雪"), say("Requires the Accessibility permission. You can allow it later.", "需要“辅助功能”权限，可以稍后再授权。"))
                    row("gift", say("Decorations", "装饰"), say("Ten styles of things that hang, stand on windows and sit on the Dock. Switch them on in Decorations.", "十种风格的挂饰、窗口摆件和程序坞帽子，可在“装饰”页面开启。"))
                    row("menubar.arrow.up.rectangle", say("The snowflake in the menu bar", "菜单栏图标"), say("Turn snow on or off, change the look, or open this window.", "点按雪花图标，可随时开关下雪、更换外观或打开此窗口。")) }
                HStack { Spacer(); Button(say("Not now", "稍后")) { dismiss() }.keyboardShortcut(.cancelAction); Button(say("Let it snow", "开始下雪")) { dismiss(); app.fill(); if DockAccess.shared.missing { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { app.guide = true } } }.keyboardShortcut(.defaultAction) }
            }.padding(24)
        }.frame(width: 520)
    }
    private func row(_ s: String, _ a: String, _ b: String) -> some View { HStack(alignment: .top, spacing: 14) { Image(systemName: s).font(.title3).foregroundStyle(.secondary).frame(width: 28); VStack(alignment: .leading, spacing: 2) { Text(a).fontWeight(.medium); Text(b).foregroundStyle(.secondary) } } }
}

// MARK: snow
/// What scrolls goes under the title, not over it.
extension View { func underTitle() -> some View { safeAreaInset(edge: .top, spacing: 0) { Divider().background(.bar) } } }
/// Something to play with, on every page about the snow.
private struct TryIt: ToolbarContent {
    @ObservedObject var app: App; @ObservedObject var pref: Settings
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button { app.fill() } label: { Label(app.rush == .fill ? say("Piling up…", "正在积雪…") : say("Pile up snow", "快速积雪"), systemImage: "arrow.down.to.line") }.disabled(app.rush != .none)
            Button { app.blow() } label: { Label(say("Gust of wind", "吹一阵风"), systemImage: "wind") }.disabled(!pref.snowing)
            Button { app.shakeOff() } label: { Label(say("Shake off snow", "抖落积雪"), systemImage: "arrow.up.and.down") }.disabled(!pref.snowing)
        }
    }
}
/// On every other page: where the pictures come from. With it the title bar has the same height everywhere.
struct Origin: ToolbarContent {
    @ObservedObject var app: App
    var body: some ToolbarContent { ToolbarItem(placement: .primaryAction) { Button { app.sources = true } label: { Label(say("Sources and licences", "素材来源与许可"), systemImage: "info.circle") }.help(say("Sources and licences", "素材来源与许可")) } }
}
private struct LookPage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings
    @ObservedObject private var access = DockAccess.shared
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170, maximum: 260), spacing: 16)], spacing: 18) { ForEach(Look.allCases) { l in LookCard(look: l, on: pref.look == l) { pref.look = l } } }
                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: $pref.village) {
                        Text(say("Winter village", "雪里人家"))
                        Text(say("Houses and firs appear on windows and the Dock, even when it stops snowing.", "小屋和冷杉会出现在窗口和程序坞上方，雪停了也会保留。"))
                    }.toggleStyle(.switch)
                    if pref.village && (!pref.onDock || !access.allowed) {
                        HStack {
                            Text(pref.onDock ? say("The town needs Accessibility access.", "显示程序坞小镇需要辅助功能权限。") : say("The Dock is off in Placement.", "你在“位置”里关闭了程序坞，小镇也会隐藏。"))
                                .font(.subheadline).foregroundStyle(.secondary)
                            Spacer()
                            Button(access.allowed ? say("Show on Dock", "在程序坞显示") : say("Allow…", "授权…")) {
                                pref.onDock = true
                                if !access.allowed { app.guide = true }
                            }
                        }
                    }
                }.padding(14).background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 10))
            }.padding(20)
        }.underTitle().navigationTitle(Page.look.title).navigationSubtitle(say("Changes only how snow is drawn, not how it falls or piles up.", "仅改变绘制风格，不影响飘落和堆积效果")).toolbar { TryIt(app: app, pref: pref) }
    }
}
private struct WeatherPage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings
    var body: some View {
        Form {
            Section(say("Snowfall", "降雪")) {
                Picker(selection: $pref.amount) { ForEach(Amount.allCases) { a in VStack(alignment: .leading, spacing: 2) { Text(a.title); Text(a.note).font(.subheadline).foregroundStyle(.secondary) }.padding(.vertical, 2).tag(a) } } label: { EmptyView() }.pickerStyle(.radioGroup).labelsHidden()
                LabeledContent { Button(app.rush == .round ? say("Time is running…", "正在快进…") : say("Start", "开始")) { app.lapse() }.disabled(app.rush != .none) } label: { Text(say("Fast-forward the weather", "快进天气")); Text(say("Shows snow, thaw, ice and frost in about one minute.", "在约 1 分钟内演示下雪、融雪、结冰和结霜的完整过程。")) }
            }
            Section(say("Snow and wind", "雪质与风力")) {
                Picker(selection: $pref.feel) { ForEach(Feel.allCases) { Text($0.title).tag($0) } } label: { Text(say("Snow type", "雪质")); Text(pref.feel.note) }.pickerStyle(.segmented)
                Picker(selection: $pref.depth) { ForEach(Depth.allCases) { Text($0.title).tag($0) } } label: { Text(say("Depth", "积雪厚度")); Text(say("Snow above this depth slides off.", "超出此厚度的积雪会自动滑落。")) }.pickerStyle(.segmented)
                Picker(selection: $pref.breeze) { ForEach(Breeze.allCases) { Text($0.title).tag($0) } } label: { Text(say("Wind", "风力")); Text(pref.breeze.note) }.pickerStyle(.segmented)
            }
        }.formStyle(.grouped).underTitle().navigationTitle(Page.weather.title).toolbar { TryIt(app: app, pref: pref) }
    }
}
private struct PlacePage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings; @ObservedObject private var access = DockAccess.shared
    var body: some View {
        Form {
            Section(say("Snow settles on", "积雪位置")) {
                Toggle(isOn: $pref.onWindows) { Text(say("Windows", "窗口")); Text(say("No permission needed.", "无需权限。")) }
                Toggle(isOn: Binding { pref.onDock } set: { on in pref.onDock = on; if on, !access.allowed { app.guide = true } }) {
                    Text(say("Dock", "程序坞"))
                    Text(access.allowed ? say("Controls snow and the town on the Dock. Turn on Winter village in Look to see the town.", "控制程序坞上的积雪和小镇。要显示小镇，请同时开启“外观”里的“雪里人家”。") : say("Snow and the town on the Dock require Accessibility access.", "显示程序坞积雪和小镇需要辅助功能权限。"))
                }
                if access.missing { HStack(spacing: 10) { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange); Text(say("Not allowed yet. There will be no snow on the Dock until it is.", "尚未授权，程序坞暂时不会积雪。")); Spacer(); Button(say("Allow…", "授权…")) { app.guide = true } } }
            }
            Section(say("Snow falls", "飘雪层级")) {
                Picker(selection: $pref.inFront) {
                    VStack(alignment: .leading, spacing: 2) { Text(say("Behind windows", "窗口后方")); Text(say("Snowflakes never cover window content.", "雪花不会遮挡窗口内容。")).font(.subheadline).foregroundStyle(.secondary) }.padding(.vertical, 2).tag(false)
                    VStack(alignment: .leading, spacing: 2) { Text(say("In front of all windows", "所有窗口前方")); Text(say("A denser look. Snowflakes pass over window content.", "画面更有氛围，但雪花会经过窗口内容。")).font(.subheadline).foregroundStyle(.secondary) }.padding(.vertical, 2).tag(true)
                } label: { EmptyView() }.pickerStyle(.radioGroup).labelsHidden()
            }
            Section(say("Pointer", "指针")) { Toggle(isOn: $pref.pointer) { Text(say("Push snow with the pointer", "推开积雪")); Text(say("Snow is pushed aside as the pointer passes. Clicks are not affected.", "指针经过时会推开积雪，不影响点按操作。")) } }
        }.formStyle(.grouped).underTitle().navigationTitle(Page.place.title).toolbar { TryIt(app: app, pref: pref) }
    }
}
private struct SoundPage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings
    var body: some View {
        Form {
            Section {
                Toggle(isOn: $pref.sound) { Text(say("Enable sound", "启用声音")); Text(say("Off by default.", "默认关闭。")) }.toggleStyle(.switch)
                LabeledContent(say("Volume", "音量")) { Slider(value: $pref.volume, in: 0.1...1) { EmptyView() } minimumValueLabel: { Image(systemName: "speaker") } maximumValueLabel: { Image(systemName: "speaker.wave.3") }.frame(maxWidth: 320) }.disabled(!pref.sound)
            }
            Group {
                Section(say("Ambience", "环境音")) { HStack(spacing: 12) { ForEach(Place.allCases) { p in tile(p) } }.padding(.vertical, 4) }
                Section(say("Music", "音乐")) { Picker(selection: $pref.tune) { ForEach(Tune.allCases) { Text($0.title).tag($0) } } label: { Text(say("Background music", "背景音乐")) }.pickerStyle(.segmented) }
                Section(say("Options", "选项")) {
                    Toggle(isOn: $pref.noises) { Text(say("Snow sounds", "互动音效")); Text(say("Plays when snow slides, is pushed, drips or when icicles break, from the matching side of the screen. With Winter village on, a church bell strikes the hour.", "积雪滑落、被推开、滴水或冰凌断裂时播放，声音方位与屏幕位置一致。启用“雪里人家”后，整点会响起教堂钟声。")) }
                    Toggle(isOn: $pref.giveWay) { Text(say("Fade for other apps", "自动避让")); Text(say("Fades out while another app plays audio. Always silent during calls.", "其他应用播放音频时自动淡出，通话时始终静音。")) }
                }
            }.disabled(!pref.sound)
        }.formStyle(.grouped).underTitle().navigationTitle(Page.sound.title).toolbar { TryIt(app: app, pref: pref) }
    }
    private func tile(_ p: Place) -> some View {
        let on = pref.place == p
        return Button { pref.place = p } label: {
            VStack(alignment: .leading, spacing: 6) { Image(systemName: p.symbol).font(.title2).foregroundStyle(on ? Color.accentColor : .secondary).frame(height: 26); Text(p.title).fontWeight(on ? .semibold : .regular); Text(p.note).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0) }
                .padding(12).frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading).background(on ? Color.accentColor.opacity(0.10) : Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(on ? Color.accentColor : .primary.opacity(0.1), lineWidth: on ? 2 : 1)).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
}
private struct LookCard: View {
    let look: Look, on: Bool, pick: () -> Void
    var body: some View {
        Button(action: pick) {
            VStack(alignment: .leading, spacing: 7) {
                Picture(url: resource("look-\(look.rawValue).jpg"), width: 560).aspectRatio(1.9, contentMode: .fill).frame(minWidth: 0, maxWidth: .infinity).clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(on ? Color.accentColor : .primary.opacity(0.1), lineWidth: on ? 3 : 1))
                VStack(alignment: .leading, spacing: 1) { Text(look.title).fontWeight(on ? .semibold : .regular); Text(look.note).font(.subheadline).foregroundStyle(.secondary).lineLimit(2) }
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
}


// MARK: wallpapers
private struct WallpaperPage: View {
    private let lib = Library.shared; @EnvironmentObject var app: App
    @State private var chosen: Library.Wallpaper?; @State private var used = Walls.ours(.main); @State private var canRestore = Walls.canRestore(NSScreen.screens); @State private var everywhere = true; @State private var ask = false; @State private var trouble: String?; @State private var kind = ""
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 26) {
                ForEach(lib.kinds.filter { kind.isEmpty || kind == $0.id }) { k in
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) { Text(k.title).font(.headline); Text(k.note).font(.subheadline).foregroundStyle(.secondary) }
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 190, maximum: 300), spacing: 14)], spacing: 16) { ForEach(lib.wallpapers.filter { $0.kind == k.id }) { cell($0) } }
                    }
                }
            }.padding(20)
        }
        .safeAreaInset(edge: .top, spacing: 0) { VStack(spacing: 0) { ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 4) { only("", say("All", "全部")); ForEach(lib.kinds) { only($0.id, $0.title) } }.padding(.horizontal, 14).padding(.vertical, 9) }; Divider() }.background(.bar) }
        .safeAreaInset(edge: .bottom, spacing: 0) { bar }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.activeSpaceDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didChangeScreenNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in refresh() }
        .navigationTitle(Page.wallpapers.title).toolbar { Origin(app: app) }
        .confirmationDialog(say("The current wallpaper can’t be restored automatically", "更换后无法自动恢复当前壁纸"), isPresented: $ask) { Button(say("Change Anyway", "仍要更换")) { apply() } } message: { Text(say("It may be a dynamic wallpaper from macOS, which other apps can’t set. To go back, choose it again in System Settings › Wallpaper.", "当前壁纸可能是系统自带的动态墙纸，其他应用无法设置。如需换回，请前往“系统设置 › 墙纸”重新选择。")) }
        .alert(trouble ?? "", isPresented: Binding { trouble != nil } set: { if !$0 { trouble = nil } }) { Button(say("OK", "好")) {} }
        .onAppear { if let w = Suggested.take() { chosen = w; kind = w.kind } else if chosen == nil { chosen = lib.wallpapers.first { $0.id == used } ?? lib.wallpapers.first } }
    }
    private func only(_ id: String, _ title: String) -> some View {
        let on = kind == id
        return Button { kind = id } label: { Text(title).fontWeight(on ? .semibold : .regular).foregroundStyle(on ? .primary : .secondary).padding(.horizontal, 10).padding(.vertical, 5).background(on ? Color.primary.opacity(0.1) : .clear, in: Capsule()).contentShape(Capsule()) }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
    private func cell(_ w: Library.Wallpaper) -> some View {
        let on = chosen == w
        return Button { chosen = w } label: {
            VStack(alignment: .leading, spacing: 6) {
                Picture(url: w.small, width: 648).aspectRatio(648 / 420, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(on ? Color.accentColor : .primary.opacity(0.1), lineWidth: on ? 3 : 1))
                HStack(spacing: 4) { Text(w.title).lineLimit(1); if used == w.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(.secondary).help(say("Current wallpaper", "当前壁纸")) } }.font(.callout)
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
            .simultaneousGesture(TapGesture(count: 2).onEnded { chosen = w; use() })
    }
    private var bar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) { Text(chosen?.title ?? "").fontWeight(.medium); if let c = chosen?.credit { HStack(spacing: 6) { Text(c).lineLimit(1).textSelection(.enabled); if let l = chosen?.link, let u = URL(string: l) { Link(say("Source", "来源"), destination: u) } }.font(.caption).foregroundStyle(.secondary) } }
            Spacer()
            if NSScreen.screens.count > 1 { Toggle(say("All displays", "所有显示器"), isOn: $everywhere).toggleStyle(.checkbox).onChange(of: everywhere) { refresh() } }
            Button(say("Restore previous", "恢复原壁纸")) { do { try Walls.restore(targets) } catch { trouble = error.localizedDescription }; refresh() }.disabled(!canRestore)
            Button(say("Set as wallpaper", "设为壁纸")) { use() }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction).disabled(chosen == nil)
        }.padding(.horizontal, 20).padding(.vertical, 12).background(.bar).overlay(alignment: .top) { Divider() }
    }
    private var targets: [NSScreen] { everywhere ? NSScreen.screens : [NSApp.keyWindow?.screen ?? NSScreen.main].compactMap { $0 } }
    private func use() { guard chosen != nil else { return }; if Walls.risky(on: targets) { ask = true } else { apply() } }
    private func apply() {
        guard let w = chosen else { return }
        do { try Walls.use(w, on: targets) } catch { trouble = error.localizedDescription }
        refresh()
    }
    private func refresh() { used = Walls.ours(NSApp.keyWindow?.screen ?? .main); canRestore = Walls.canRestore(targets) }
}

// MARK: icons
private struct IconPage: View {
    private let lib = Library.shared
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings
    @State private var aim: String?; @State private var dressed = Folders.dressed; @State private var ask = false; @State private var note: String?; @State private var trouble: String?; @State private var picking: String?
    private var set: Library.IconSet? { lib.icons.first { $0.id == pref.folderSet } ?? lib.icons.first }
    var body: some View {
        VStack(spacing: 0) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 4)], spacing: 4) { ForEach(lib.icons) { chip($0) } }.padding(.horizontal, 16).padding(.vertical, 10)          // all sets at a glance, nothing to scroll for
            Divider()
            ScrollView { if let s = set { LazyVGrid(columns: [GridItem(.adaptive(minimum: 118, maximum: 170), spacing: 10)], spacing: 14) { ForEach(roles(s), id: \.self) { icon(s, $0) } }.padding(20) } }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bar }
        .navigationTitle(Page.icons.title).toolbar { Origin(app: app) }
        .confirmationDialog(say("Change the icons of these folders?", "更换以下文件夹的图标？"), isPresented: $ask) { Button(say("Change", "更换")) { dressStandard() } } message: { Text(say("Desktop, Documents, Downloads, Pictures, Music and Movies. Folders with a custom icon are skipped. macOS may ask for access to each folder. The contents are not changed.", "桌面、文稿、下载、图片、音乐和影片。已有自定图标的文件夹会跳过，系统可能会逐一请求访问权限。文件夹中的内容不会改动。")) }
        .fileImporter(isPresented: Binding { picking != nil } set: { _ in }, allowedContentTypes: [.folder], allowsMultipleSelection: true) { r in let role = picking; picking = nil; if case .success(let u) = r, let role { dress(u, role) } } onCancellation: { picking = nil }
        .alert(trouble ?? "", isPresented: Binding { trouble != nil } set: { if !$0 { trouble = nil } }) { Button(say("OK", "好")) {} }
    }
    private func roles(_ s: Library.IconSet) -> [String] { s.id == "advent" ? s.roles : Library.order.filter(s.roles.contains) }
    private func chip(_ s: Library.IconSet) -> some View {
        let on = set == s
        return Button { pref.folderSet = s.id; note = nil } label: {
            VStack(spacing: 4) { Picture(url: s.file(roles(s).first ?? "desktop"), width: 128).frame(width: 52, height: 52); Text(s.title).font(.caption).fontWeight(on ? .semibold : .regular).lineLimit(1) }
                .frame(maxWidth: .infinity).padding(.vertical, 5).background(on ? Color.accentColor.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 10)).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
    private func icon(_ s: Library.IconSet, _ r: String) -> some View {
        Button { picking = r } label: {
            VStack(spacing: 2) { Picture(url: s.file(r), width: 256).frame(width: 104, height: 104); Text(Library.title(r)).font(.callout) }.padding(6).frame(maxWidth: .infinity)
                .background(aim == r ? Color.accentColor.opacity(0.16) : .clear, in: RoundedRectangle(cornerRadius: 12)).contentShape(Rectangle())
        }.buttonStyle(.plain).help(say("Drop a folder here, or click to choose one", "将文件夹拖到此处，或点按以选取文件夹"))
            .dropDestination(for: URL.self) { u, _ in dress(u, r); return true } isTargeted: { on in aim = on ? r : aim == r ? nil : aim }
    }
    private var bar: some View {
        HStack(spacing: 12) {
            Text(note ?? say("Drop a folder onto an icon to change it.", "将文件夹拖到图标上即可更换")).foregroundStyle(.secondary).lineLimit(2)
            Spacer()
            Button(say("Restore all", "全部恢复") + (dressed > 0 ? " (\(dressed))" : "")) { let stuck = Folders.undress(); dressed = Folders.dressed; note = stuck.isEmpty ? say("All folder icons have been restored.", "已恢复所有文件夹的图标") : nil; if !stuck.isEmpty { trouble = stuck.joined(separator: "\n") } }.disabled(dressed == 0)
            Button(say("Change standard folders…", "更换常用文件夹…")) { ask = true }.buttonStyle(.borderedProminent).disabled(set?.id == "advent")
        }.padding(.horizontal, 20).padding(.vertical, 12).background(.bar).overlay(alignment: .top) { Divider() }
    }
    private func dress(_ u: [URL], _ role: String) { put(u.map { ($0, role) }) }
    private func dressStandard() { put(Library.standard.map { ($0.url, $0.role) }) }
    private func put(_ jobs: [(URL, String)]) {
        guard let s = set else { return }; var done = 0, stuck: [String] = []
        for (u, r) in jobs { do { try Folders.dress(u, Library.picture(s, r)); done += 1 } catch { stuck.append(error.localizedDescription) } }
        dressed = Folders.dressed; note = done > 0 ? say("\(done) folders changed", "已更换 \(done) 个文件夹") : nil; if !stuck.isEmpty { trouble = stuck.joined(separator: "\n") }
    }
}

// MARK: general
private struct GeneralPage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings; @ObservedObject private var access = DockAccess.shared
    @State private var login = SMAppService.mainApp.status; @State private var trouble: String?; @State private var ask = false
    var body: some View {
        Form {
            Section(say("Startup and battery", "启动与电池")) {
                Toggle(isOn: Binding { login == .enabled || login == .requiresApproval } set: { on in do { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch { trouble = error.localizedDescription }; login = SMAppService.mainApp.status }) { Text(say("Open at login", "登录时打开")); if login == .requiresApproval { Text(say("Allow it in System Settings › General › Login Items.", "请前往“系统设置 › 通用 › 登录项”允许此应用。")) } }
                    .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in login = SMAppService.mainApp.status }
                Toggle(isOn: $pref.restOnBattery) { Text(say("Pause snow on battery power", "使用电池时暂停下雪")); Text(say("Always pauses behind full-screen apps. The frame rate is halved in Low Power Mode.", "全屏应用遮挡桌面时会自动暂停，低电量模式下帧率减半。")) }
            }
            Section(say("Permissions", "权限")) {
                LabeledContent { if access.allowed { Label(say("Allowed", "已授权"), systemImage: "checkmark.circle.fill").foregroundStyle(.green) } else { Button(say("Allow…", "授权…")) { app.guide = true } } } label: { Text(say("Accessibility", "辅助功能")); Text(say("Only used for snow and hats on the Dock, and for clicking and dragging decorations.", "用于显示程序坞上的积雪和帽子，以及点按和拖动装饰。其他功能无需此权限。")) }
            }
            Section(say("Restore", "恢复")) {
                LabeledContent { Button(say("Restore…", "恢复…")) { ask = true }.disabled(!Walls.canRestore(NSScreen.screens) && Folders.dressed == 0) } label: { Text(say("Wallpaper and folder icons", "壁纸和文件夹图标")); Text(say("Goes back to what you had before using this app. Recommended before you delete it.", "恢复到使用本应用之前的状态。建议在删除本应用前执行。")) }
            }
            Section(say("About", "关于")) {
                HStack(spacing: 14) { Image(nsImage: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)).resizable().frame(width: 52, height: 52); VStack(alignment: .leading, spacing: 2) { Text(appName).font(.headline); Text(say("Version ", "版本 ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")).foregroundStyle(.secondary) }; Spacer(); Button(say("Sources and licences…", "素材来源与许可…")) { app.sources = true } }
            }
        }.formStyle(.grouped).underTitle().navigationTitle(Page.general.title).toolbar { Origin(app: app) }
            .confirmationDialog(say("Restore the previous wallpaper and folder icons?", "恢复原来的壁纸和文件夹图标？"), isPresented: $ask) { Button(say("Restore", "恢复")) { restore() } }
            .alert(trouble ?? "", isPresented: Binding { trouble != nil } set: { if !$0 { trouble = nil } }) { Button(say("OK", "好")) {} }
    }
    private func restore() { var bad = Folders.undress(); do { try Walls.restore(NSScreen.screens) } catch { bad.append(error.localizedDescription) }; if !bad.isEmpty { trouble = bad.joined(separator: "\n") } }
}
/// Where everything comes from and what one may do with it, picture by picture.
struct Sources: View {
    @Environment(\.dismiss) private var dismiss; private let lib = Library.shared
    var body: some View {
        VStack(spacing: 0) {
            List { ForEach(lib.kinds) { k in Section(k.title) { Text(k.note).foregroundStyle(.secondary)
                ForEach(lib.wallpapers.filter { $0.kind == k.id && $0.credit != nil }) { w in VStack(alignment: .leading, spacing: 2) { Text(w.title); HStack(spacing: 6) { Text(w.credit ?? "").foregroundStyle(.secondary); if let l = w.link, let u = URL(string: l) { Link(say("Source", "来源"), destination: u) } }.font(.subheadline) }.padding(.vertical, 2) } } }
                Section(say("Everything else", "其他")) { ForEach(lib.others, id: \.self) { o in VStack(alignment: .leading, spacing: 2) { Text(say(o.en, o.zh)); Text(say(o.noteEn, o.noteZh)).font(.subheadline).foregroundStyle(.secondary) }.padding(.vertical, 2) } } }
            Divider(); HStack { Spacer(); Button(say("Done", "好")) { dismiss() }.keyboardShortcut(.defaultAction) }.padding(14)
        }.frame(width: 620, height: 520)
    }
}

/// A picture from a file, made small on another thread and kept.
struct Picture: View {
    let url: URL, width: Int; var clear = false                                          // clear: the whole picture, on whatever lies behind it
    @State private var image: CGImage?
    private static let kept: NSCache<NSString, CGImage> = { let c = NSCache<NSString, CGImage>(); c.countLimit = 160; return c }()
    var body: some View {
        ZStack { if let image { Image(decorative: image, scale: 1).resizable().interpolation(.high).aspectRatio(contentMode: clear ? .fit : .fill) } else { Color.primary.opacity(clear ? 0 : 0.05) } }
            .task(id: url) {
                let k = "\(url.path)#\(width)" as NSString; if let i = Picture.kept.object(forKey: k) { image = i; return }
                let u = url, w = width
                let i = await Task.detached(priority: .userInitiated) { () -> CGImage? in
                    guard let s = CGImageSourceCreateWithURL(u as CFURL, nil) else { return nil }
                    return CGImageSourceCreateThumbnailAtIndex(s, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: w, kCGImageSourceShouldCacheImmediately: true] as CFDictionary) }.value
                if let i { Picture.kept.setObject(i, forKey: k) }; if !Task.isCancelled { image = i }
            }
    }
}
