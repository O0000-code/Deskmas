// The page for the decorations: which style, which of its things, when its lamps burn, and what goes with it.
import SwiftUI

extension School {
    var title: String { switch self {
        case .plates: say("Botanical plates", "标本图谱"); case .torn: say("Torn paper", "撕纸"); case .bit: say("One bit", "一比特"); case .straw: say("Straw", "麦秆"); case .wool: say("Wool", "毛线")
        case .cut: say("Papercut", "剪影"); case .print: say("Printed card", "印刷卡片"); case .wood: say("Woodwork", "木作"); case .home: say("Ink and wash", "墨线水彩"); case .ice: say("Old master", "古画小人") } }
    var note: String { switch self {
        case .plates: say("Cut from 19th-century plates", "剪自十九世纪的动植物图谱"); case .torn: say("Layers of torn coloured paper", "手撕色纸层层叠放"); case .bit: say("Black and white, like the 1984 Mac", "1984 年 Mac 的黑白点阵"); case .straw: say("Himmeli and goat from the North", "北欧的麦秆吊饰与山羊"); case .wool: say("Knitted stitch by stitch", "逐针织成的冬日衣物")
        case .cut: say("Lit from behind after dark", "镂空剪纸，入夜透出灯光"); case .print: say("Four inks, like a 1950s card", "五十年代贺卡的四色油墨"); case .wood: say("Turned wood from the Ore Mountains", "德国厄尔士山的木工摆件"); case .home: say("Pen lines under thin colour", "钢笔勾线，淡彩罩色"); case .ice: say("Skaters from a painting of about 1625", "约 1625 年荷兰画中的滑冰者") } }
    /// Where the things come from.
    var story: String { switch self {
        case .plates: say("The plants come from Thomé’s Flora von Deutschland (1885), the birds from hand-coloured lithographs after J. G. Keulemans. In England one picks a berry of the mistletoe for every kiss, until none are left: click it and a berry falls.", "植物取自 1885 年 Thomé 的《德国植物志》，鸟类取自十九世纪 Keulemans 的手工上色石版画。按英国习俗，在槲寄生下每亲吻一次便摘下一颗浆果，摘完为止。点按槲寄生，会落下一颗浆果。")
        case .torn: say("The paper crown comes from the crackers of the British Christmas table. The orange in the toe of the stocking recalls the gold that Saint Nicholas is said to have thrown to a poor family.", "纸冠来自英国圣诞餐桌上的拉炮，拉开后每人戴一顶。袜尖的橙子，源于圣尼古拉向贫穷人家投掷黄金的传说。")
        case .bit: say("Drawn on the grid of the first Macintosh: two colours, no greys, no shadows. Movement jumps from square to square.", "遵循第一代 Macintosh 的画法：只有黑白两色，没有灰阶和阴影，动作逐格跳动。")
        case .straw: say("Himmeli are made in Finland from rye straw and hung above the table for a good harvest. The straw goat, tied with red yarn, is the Swedish Christmas goat.", "芬兰人用黑麦秆编成 himmeli，挂在餐桌上方，祈求来年丰收。以红毛线捆扎的麦秆山羊，是瑞典的圣诞山羊。")
        case .wool: say("The eight-petalled rose is the pattern of Selbu in Norway, first knitted into mittens there by Marit Emstad in 1857. A cord keeps the pair together.", "手套上的八瓣花是挪威塞尔比的传统图案，1857 年由 Marit Emstad 首次织入手套。一根绳子连着两只手套，以免丢失。")
        case .cut: say("Candle arches stand in the windows of the Ore Mountains, where miners saw no daylight in winter. The turning lantern is a zoetrope, a toy of 1834.", "烛拱是德国厄尔士山区的窗台灯饰，当地矿工冬季终日不见阳光。转影灯源自 1834 年发明的活动影筒。")
        case .print: say("In the 1950s Christmas cards were often printed in three or four inks, and designers made a style of it. The mobile hangs in balance, after Alexander Calder.", "五十年代的圣诞卡常以三四种油墨印刷，设计师将这种限制发展为一种风格。平衡吊饰的结构源自 Alexander Calder。")
        case .wood: say("When the mines of the Ore Mountains gave out, the miners turned to wood: pyramids, smoking men and nutcrackers come from there. The heat of the candles drives the pyramid.", "厄尔士山的矿脉枯竭后，矿工转做木工，圣诞金字塔、吐烟人和胡桃夹子均出自当地。金字塔由烛火的热气推动旋转。")
        case .home: say("In the spirit of Carl Larsson, whose book Ett hem (1899) still shapes how Sweden pictures Christmas. The Lucia crown is worn on the morning of 13 December.", "风格取自 Carl Larsson。他在 1899 年出版的《Ett hem》至今影响着瑞典人心目中的圣诞。露西亚烛冠于 12 月 13 日清晨佩戴。")
        case .ice: say("People, dogs and sledge are taken from Hendrick Avercamp’s A Scene on the Ice (about 1625), National Gallery of Art, Washington. The top of your window is their ice.", "人物、狗和雪橇取自 Hendrick Avercamp 约 1625 年的《冰上风景》，原作藏于华盛顿国家美术馆。窗口顶部便是他们的冰面。") } }
    /// The wallpapers and the folder icons that belong to it.
    var walls: [String] { switch self {
        case .plates: ["lonetree", "winterroad", "magpie"]; case .torn: ["papercut", "cutouts", "cat"]; case .bit: ["onebit", "silk", "oled"]; case .straw: ["fogfirs", "blackforest", "table"]; case .wool: ["windowseat", "alps", "harbour"]
        case .cut: ["cablecar", "papercut", "city"]; case .print: ["poster", "midcentury", "skier"]; case .wood: ["frozenfirs", "toys", "lonetree"]; case .home: ["magpie", "larsson", "station"]; case .ice: ["avercamp", "lonetree", "alps"] } }
    var icons: String { switch self { case .plates: "water"; case .torn: "animals"; case .bit: "bit"; case .straw: "potato"; case .wool: "knit"; case .cut: "redcut"; case .print: "costume"; case .wood: "pendant"; case .home: "stitch"; case .ice: "delft" } }
    /// The colour behind the small pictures of its things.
    var paper: Color { let c = ink(tint); return Color(.sRGB, red: Double(c.x), green: Double(c.y), blue: Double(c.z)) }
    private var tint: UInt32 { switch self { case .plates: 0xeceff3; case .torn: 0x8aa2b0; case .bit: 0xdcdcd8; case .straw: 0x877e7e; case .wool: 0x9b8069; case .cut: 0xf0a486; case .print: 0xc9dacf; case .wood: 0x66698a; case .home: 0xe6d3b8; case .ice: 0xd6d0be } }
    /// What the settings remember when one thing is put out or away. There is one hat at a time.
    func toggled(_ i: Thing, in now: Set<String>) -> [String] { var n = now; if n.contains(i.id) { n.remove(i.id) } else { if i.hat { n.subtract(items.filter(\.hat).map(\.id)) }; n.insert(i.id) }; return items.map(\.id).filter(n.contains) }
}
extension Thing {
    var place: Piece.Place { hat ? .dock : ["viscum", "sock", "puck", "himmeli", "mitts", "zoe", "mobile", "fan", "garland", "apples", "skates"].contains(id) ? .sky : ["fox", "girl", "rosa"].contains(id) ? .ground : .ledge }
    var spot: String { switch place { case .sky: say("Below the menu bar", "菜单栏下方"); case .ledge: say("On a window", "窗口顶部"); case .ground: say("Bottom of the desktop", "桌面底部"); case .dock: say("On a Dock icon", "程序坞图标") } }
}
extension Lamps { var title: String { switch self { case .evening: say("In the evening", "傍晚自动"); case .always: say("Always on", "始终点亮"); case .never: say("Always off", "始终熄灭") } } }

/// A wallpaper that another page wants to show.
enum Suggested { static var wallpaper: String?; static func take() -> Library.Wallpaper? { defer { wallpaper = nil }; return Library.shared.wallpapers.first { $0.id == wallpaper } } }

struct TrimPage: View {
    @EnvironmentObject var app: App; @EnvironmentObject var pref: Settings; @ObservedObject private var access = DockAccess.shared
    private var out: Set<String> { pref.chosen(pref.school) }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Toggle(isOn: $pref.decor) { line(say("Show decorations", "显示装饰"), say("Ten styles, each from a craft or a tradition. They work with snow and without it. Drag what hangs, click what stands.", "共十种风格，各取自一门手艺或一项传统，可与雪景同时使用，也可单独使用。悬挂的装饰可以拖动，摆放的装饰可以点按。")) }.toggleStyle(.switch).modifier(Card())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170, maximum: 260), spacing: 16, alignment: .top)], spacing: 18) { ForEach(School.allCases) { style($0) } }
                VStack(alignment: .leading, spacing: 12) {
                    head(pref.school.title, pref.school.story)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 124, maximum: 170), spacing: 12, alignment: .top)], spacing: 12) { ForEach(pref.school.items, id: \.id) { thing($0) } }
                    if pref.decor, !access.allowed { warning(say("Hats on the Dock, clicking and dragging need the Accessibility permission. Without it the decorations are only shown.", "显示程序坞图标上的帽子、点按和拖动装饰，需要“辅助功能”权限。授权前，其他装饰仅供观赏。"), say("Allow…", "授权…")) { app.guide = true } }
                    if pref.decor, !pref.onWindows, pref.school.items.contains(where: { $0.place == .ledge && out.contains($0.id) }) { warning(say("Windows are switched off under Placement, so nothing stands on them.", "“位置”中已关闭“窗口”，窗口顶部不会显示装饰。"), say("Turn on", "开启")) { pref.onWindows = true } }
                }.disabled(!pref.decor).opacity(pref.decor ? 1 : 0.5)
                Picker(selection: $pref.lamps) { ForEach(Lamps.allCases) { Text($0.title).tag($0) } } label: { line(say("Lamps and candles", "灯光"), say("In the evening they burn from 16:30 to 7:30. Click a lamp to light or put out all of them.", "“傍晚自动”在 16:30 至次日 7:30 点亮。点按任意一盏灯，可临时点亮或熄灭全部灯光。")) }.pickerStyle(.segmented).modifier(Card()).disabled(!pref.decor).opacity(pref.decor ? 1 : 0.5)
                VStack(alignment: .leading, spacing: 12) {
                    head(say("Goes well with", "搭配"), say("Wallpapers and folder icons in the same spirit. A click opens them in their page.", "与当前风格相衬的壁纸和文件夹图标，点按可前往对应页面查看。"))
                    HStack(alignment: .top, spacing: 14) { ForEach(pref.school.walls.compactMap { id in Library.shared.wallpapers.first { $0.id == id } }) { wall($0) }; if let s = Library.shared.icons.first(where: { $0.id == pref.school.icons }) { icons(s) } }
                }
            }.padding(20)
        }.underTitle().navigationTitle(Page.trim.title).navigationSubtitle(say("Things on windows appear where there is room above them.", "窗口上方留有空间时，窗口顶部的装饰才会出现")).toolbar { Origin(app: app) }
    }
    private func line(_ a: String, _ b: String) -> some View { HStack { VStack(alignment: .leading, spacing: 2) { Text(a); Text(b).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }; Spacer(minLength: 16) } }
    private func head(_ a: String, _ b: String) -> some View { VStack(alignment: .leading, spacing: 3) { Text(a).font(.headline); Text(b).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).textSelection(.enabled) } }
    private func warning(_ t: String, _ b: String, _ f: @escaping () -> Void) -> some View { HStack(spacing: 10) { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange); Text(t).fixedSize(horizontal: false, vertical: true); Spacer(); Button(b, action: f) }.modifier(Card()) }

    private func style(_ s: School) -> some View {
        let on = pref.decor && pref.school == s
        return Button { pref.school = s; pref.decor = true } label: {
            VStack(alignment: .leading, spacing: 7) {
                Color.clear.aspectRatio(810 / 425, contentMode: .fit).overlay { Picture(url: resource("trim/style-\(s.rawValue).jpg"), width: 560) }.clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(on ? Color.accentColor : .primary.opacity(0.1), lineWidth: on ? 3 : 1))
                VStack(alignment: .leading, spacing: 1) { Text(s.title).fontWeight(on ? .semibold : .regular); Text(s.note).font(.subheadline).foregroundStyle(.secondary).lineLimit(2) }
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
    private func thing(_ i: Thing) -> some View {
        let on = out.contains(i.id)
        return Button { pref.pieces[pref.school.rawValue] = pref.school.toggled(i, in: out) } label: {
            VStack(alignment: .leading, spacing: 7) {
                Picture(url: resource("trim/thing-\(i.id).heic"), width: 240, clear: true).padding(10).frame(maxWidth: .infinity).frame(height: 96).background(pref.school.paper, in: RoundedRectangle(cornerRadius: 8)).opacity(on ? 1 : 0.55)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(on ? Color.accentColor : .primary.opacity(0.1), lineWidth: on ? 2 : 1))
                    .overlay(alignment: .topTrailing) { if on { Image(systemName: "checkmark.circle.fill").symbolRenderingMode(.palette).foregroundStyle(.white, Color.accentColor).padding(6) } }
                VStack(alignment: .leading, spacing: 1) { Text(i.title).lineLimit(1); Text(i.spot).font(.subheadline).foregroundStyle(.secondary).lineLimit(1) }
            }.contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
    private func wall(_ w: Library.Wallpaper) -> some View {
        Button { Suggested.wallpaper = w.id; app.page = .wallpapers } label: { VStack(alignment: .leading, spacing: 6) { Picture(url: w.small, width: 648).aspectRatio(648 / 420, contentMode: .fit).clipShape(RoundedRectangle(cornerRadius: 8)).overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.primary.opacity(0.1))); Text(w.title).font(.callout).lineLimit(1) }.frame(maxWidth: 190).contentShape(Rectangle()) }.buttonStyle(.plain)
    }
    private func icons(_ s: Library.IconSet) -> some View {
        Button { pref.folderSet = s.id; app.page = .icons } label: { VStack(alignment: .leading, spacing: 6) { HStack(spacing: 0) { ForEach(["desktop", "documents"].filter(s.roles.contains), id: \.self) { Picture(url: s.file($0), width: 256, clear: true) } }.padding(8).frame(maxWidth: .infinity).aspectRatio(648 / 420, contentMode: .fit).background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8)); Text(say("Folder icons: ", "文件夹图标：") + s.title).font(.callout).lineLimit(1) }.frame(maxWidth: 190).contentShape(Rectangle()) }.buttonStyle(.plain)
    }
}
private struct Card: ViewModifier { func body(content: Content) -> some View { content.padding(14).background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 10)) } }
