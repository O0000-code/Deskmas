// Plays another program that puts an icon on a folder, or takes it off:  othericon set|remove FOLDER
import AppKit
let a = CommandLine.arguments, i = NSImage(systemSymbolName: "star.fill", accessibilityDescription: nil)
exit(NSWorkspace.shared.setIcon(a[1] == "set" ? i : nil, forFile: a[2]) ? 0 : 1)
