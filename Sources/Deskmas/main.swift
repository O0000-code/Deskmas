import AppKit

// Folder icons from the command line:  --dress FOLDER … [--set pendant] [--role music]    --undress [FOLDER …]    A folder whose name begins with a dash goes after "--".
if let i = argv.firstIndex(where: { $0 == "--dress" || $0 == "--undress" }) {
    func stop(_ s: String) -> Never { FileHandle.standardError.write(Data((s + "\n").utf8)); exit(1) }
    var folders: [URL] = [], k = 1, plain = false
    while k < argv.count { let a = argv[k]; k += 1
        if !plain, a == "--" { plain = true } else if !plain, a == argv[i], k == i + 1 { continue }
        else if !plain, ["--set", "--role", "--store", "--lang"].contains(a) { if k >= argv.count || argv[k].hasPrefix("--") { stop(say("\(a) needs a value.", "\(a) 缺少参数值。")) }; k += 1 }
        else if !plain, a.hasPrefix("-") { stop(say("Unknown option \(a)", "未知选项：\(a)")) }
        else if a.isEmpty { stop(say("The name of the folder is empty.", "文件夹名称为空。")) } else { folders.append(URL(filePath: a)) } }
    if plain && folders.isEmpty { stop(say("Which folder?", "请指定文件夹。")) }
    var bad: [String] = []
    if argv[i] == "--undress" { bad = Folders.undress(folders.isEmpty ? nil : folders) } else {
        guard !folders.isEmpty else { stop(say("Which folder?", "请指定文件夹。")) }
        guard let set = Library.shared.icons.first(where: { $0.id == opt("set") ?? "pendant" }) else { stop(say("There is no such set.", "没有该图标套装。")) }
        for f in folders { do { try Folders.dress(f, Library.picture(set, opt("role") ?? "desktop")) } catch { bad.append(error.localizedDescription) } }
    }
    if !bad.isEmpty { stop(bad.joined(separator: "\n")) }
    exit(0)
}

Scene.start()
let app = NSApplication.shared, delegate = App()
if argv.contains("--dark") { app.appearance = NSAppearance(named: .darkAqua) }
app.setActivationPolicy(.accessory); app.delegate = delegate; app.run()
