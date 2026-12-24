// The one permission the app can use: macOS tells only apps with "Accessibility" where the Dock is. It is asked for when somebody wants snow there, never before.
import AppKit
import SwiftUI

/// Whether the Dock can get snow, as the pages show it.
final class DockAccess: ObservableObject {
    static let shared = DockAccess()
    /// `--dock denied` shows the pages as they are before the permission is given.
    static var trusted: Bool { opt("dock") != "denied" && AXIsProcessTrusted() }
    @Published private(set) var allowed = DockAccess.trusted
    @Published private(set) var asking = false
    private var clock: Timer?
    /// Somebody wants snow on the Dock, and macOS has not agreed yet.
    var missing: Bool { Settings.shared.onDock && !allowed }

    private init() { clock = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in self?.look() }; clock?.tolerance = 0.5 }
    func look() { let a = DockAccess.trusted; if a != allowed { allowed = a }; if a, asking { asking = false } }

    /// macOS ties the permission to the very build that was allowed. After an update the switch in System Settings may still be on and yet mean the old build; then asking again changes nothing.
    /// So the old entry of this app, and only of this app, is removed first. That can only take a permission away that does not work any more.
    func ask() {
        guard !DockAccess.trusted else { look(); return }
        if !asking, let id = Bundle.main.bundleIdentifier { let p = Process(); p.executableURL = URL(filePath: "/usr/bin/tccutil"); p.arguments = ["reset", "Accessibility", id]; p.standardOutput = nil; p.standardError = nil; if (try? p.run()) != nil { p.waitUntilExit() } }
        asking = true; AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    }
    /// The page itself, for those who closed the question.
    func openSettings() { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!) }
}

/// Says why, shows what to look for, and notices by itself when it is done.
struct DockGuide: View {
    @ObservedObject private var access = DockAccess.shared; @EnvironmentObject var pref: Settings; @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(access.allowed ? say("Snow on the Dock is on", "程序坞积雪已启用") : say("Allow snow on the Dock", "允许程序坞积雪")).font(.title2).fontWeight(.semibold)
                Text(access.allowed ? say("Snow will start to settle shortly. No restart needed.", "积雪即将出现，无需重新打开应用。") : say("Finding the position of the Dock requires the Accessibility permission. \(appName) reads only where the Dock and the icons on the Dock and the desktop are.", "获取程序坞的位置需要“辅助功能”权限。\(appName)仅读取程序坞的位置，以及程序坞和桌面上图标的位置，不会读取其他内容。")).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            if access.allowed { HStack(spacing: 8) { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green); Text(say("Allowed", "已授权")) }.font(.headline) } else {
                VStack(alignment: .leading, spacing: 14) {
                    step(1, say("Click “Request Permission”, then “Open System Settings” in the dialog.", "点按“请求权限”，然后在弹出的对话框中点按“打开系统设置”。"))
                    step(2, say("Turn on this app in the list:", "在列表中打开此应用的开关："))
                    entry.padding(.leading, 34)
                    step(3, say("Return here. Snow starts automatically.", "返回后自动生效。"))
                }
            }
            HStack {
                if access.asking, !access.allowed { ProgressView().controlSize(.small); Text(say("Waiting for permission…", "正在等待授权…")).foregroundStyle(.secondary) }
                Spacer()
                if access.allowed { Button(say("Done", "好")) { dismiss() }.keyboardShortcut(.defaultAction) } else {
                    Button(say("Not now", "稍后")) { dismiss() }.keyboardShortcut(.cancelAction)
                    if access.asking { Button(say("Open System Settings", "打开系统设置")) { access.openSettings() }.keyboardShortcut(.defaultAction) } else { Button(say("Request Permission", "请求权限")) { access.ask() }.keyboardShortcut(.defaultAction) } }
            }
        }.padding(24).frame(width: 480).onAppear { access.look() }
    }
    private func step(_ n: Int, _ t: String) -> some View { HStack(alignment: .firstTextBaseline, spacing: 12) { Text("\(n)").font(.callout.monospacedDigit()).fontWeight(.semibold).foregroundStyle(.secondary).frame(width: 22, height: 22).background(.quaternary, in: Circle()); Text(t).fixedSize(horizontal: false, vertical: true) } }
    /// The line as it stands in System Settings. It can be dragged into the list if it is missing there.
    private var entry: some View {
        HStack(spacing: 10) { Image(nsImage: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)).resizable().frame(width: 32, height: 32); Text(appName).fontWeight(.medium); Spacer(); Toggle("", isOn: .constant(true)).toggleStyle(MenuSwitch()).labelsHidden().allowsHitTesting(false).accessibilityHidden(true) }
            .padding(.horizontal, 14).padding(.vertical, 10).background(.background.secondary, in: RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.separator))
            .onDrag { NSItemProvider(object: Bundle.main.bundleURL as NSURL) }.help(say("Not in the list? Drag this item into it.", "列表中没有此应用？请将此项拖入列表。"))
    }
}

/// An app that lives in a download folder is hard to find in System Settings, and macOS may run it from a hidden place. So it offers, once, to move.
enum Install {
    private static var wellPlaced: Bool { let p = Bundle.main.bundlePath; return p.hasPrefix("/Applications/") || p.hasPrefix(FileManager.default.homeDirectoryForCurrentUser.path + "/Applications/") }
    /// True: this copy has made way for the one in Applications, and must not start anything any more.
    static func offer() -> Bool {
        guard opt("store") == nil, opt("screen") == nil, opt("seconds") == nil, Bundle.main.bundleURL.pathExtension == "app", !wellPlaced, !UserDefaults.standard.bool(forKey: "stays") else { return false }
        let to = URL(filePath: "/Applications").appending(path: Bundle.main.bundleURL.lastPathComponent), there = FileManager.default.fileExists(atPath: to.path)
        let a = NSAlert(); a.messageText = say("Move \(appName) to the Applications folder?", "将\(appName)移到“应用程序”文件夹？")
        a.informativeText = say("This makes it easier to find, also in the permission lists of System Settings.", "移动后更便于查找，在系统设置的权限列表中也更容易识别。") + (there ? say(" The existing older version will be moved to the Trash.", "已有的旧版本将移到废纸篓。") : "")
        a.addButton(withTitle: say("Move", "移动")); a.addButton(withTitle: say("Don’t Move", "不移动")); NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn else { UserDefaults.standard.set(true, forKey: "stays"); return false }
        do {
            if there { try FileManager.default.trashItem(at: to, resultingItemURL: nil) }
            try FileManager.default.copyItem(at: Bundle.main.bundleURL, to: to)
            let c = NSWorkspace.OpenConfiguration(); c.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at: to, configuration: c) { _, e in DispatchQueue.main.async { if let e { NSAlert(error: e).runModal() }; exit(0) } }; return true
        } catch { NSAlert(error: error).runModal(); return false }
    }
}
