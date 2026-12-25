// Films and stills of the snow on a desk that is not there: no screen, no real windows. Run through tests/film.sh.
//   film SCENE --out FILE.mp4 | DIR  [--look fresh] [--seconds 12] [--fps 30] [--at 1,2.5] [--crop x,y,w,h] [--wall PICTURE] [--dark] [--scale 2] [--clean]
//   Decorations: film mittens|candles|skaters|himmeli|robin --out FILE.mp4 --wall PICTURE, or any other scene with --school wool [--pieces mitts,scarf] [--lamps always]
import AVFAudio
import AppKit
import Metal
import simd

struct Box { var x, y, w, h: Double, dark = false, kind = 0, alpha = 1.0; var rect: CGRect { CGRect(x: x, y: y, width: w, height: h) } }

@main enum Film {
    static let W = 1280.0, H = 800.0, scale = opt("scale").flatMap(Double.init) ?? 2, fps = opt("fps").flatMap(Double.init) ?? 30, dark = argv.contains("--dark"), space = CGColorSpace(name: CGColorSpace.sRGB)!
    static let list = CGRect(x: 238, y: 727, width: 804, height: 61), tiles = 14                          // the Dock at rest

    // Icons grow around the pointer the way the real Dock does it (measured): widest under the pointer, over about 250 points, feet on the ground.
    static func dock(_ m: V2, _ k: Double) -> DockShape {
        let w = (list.width - 16) / Double(tiles), slots = (0..<tiles).map { CGRect(x: list.minX + 8 + Double($0) * w, y: list.minY - 1, width: w, height: 57) }; if k < 0.004 { return DockShape(rest: list, now: list, slots: slots, items: slots) }
        let grown = slots.map { s -> Double in let d = abs(Double(m.x) - s.midX) / 190; return d < 1 ? 26 * k * (0.5 + 0.5 * cos(d * .pi)) : 0 }, all = grown.reduce(0, +); var x = list.minX + 8 - all / 2, items: [CGRect] = []
        for (s, g) in zip(slots, grown) { items.append(CGRect(x: x, y: s.minY - g, width: w + g, height: s.height + g)); x += w + g }
        return DockShape(rest: list, now: list.insetBy(dx: -all / 2, dy: 0), slots: slots, items: items)
    }

    struct Act { var boxes: [Box], hand = V2(-99, -99), sky: Climate? = Climate(T: -4, R: 1.5, clear: 0), hurry: Float = 1, squall: Float = 0, near = false, typing = false }
    static let desk = [Box(x: 118, y: 168, w: 560, h: 270), Box(x: 560, y: 372, w: 560, h: 268, dark: true, kind: 1), Box(x: 196, y: 548, w: 430, h: 130, kind: 2)]
    /// The scenes with decorations: whose they are, which of them, and two windows with room above them.
    static let shows: [String: (school: School, pieces: String, lamps: Lamps)] = ["mittens": (.wool, "mitts,scarf,hat", .never), "candles": (.wood, "pyramid,smoker,shako", .never), "skaters": (.ice, "skaters,skates,a_hat", .never), "himmeli": (.straw, "himmeli,goat,star", .never), "robin": (.plates, "viscum,robin,holly", .never)]
    static let porch = [Box(x: 96, y: 330, w: 600, h: 310), Box(x: 560, y: 268, w: 470, h: 330, dark: true, kind: 1)]
    /// The hand on a decoration at time t: where it takes hold, where it pulls to and lets go, and when it only touches.
    static var held: Piece?
    static func play(_ scene: String, _ t: Double, _ a: inout Act) { func thing(_ id: String) -> Piece? { Trim.shared.pieces.first { $0.id == id } }; func now(_ at: Double) -> Bool { t >= at && t - 1 / 60.0 < at }
        func pull(_ id: String, _ from: V2, _ to: V2, _ b: Double, _ e: Double) { let k = go(t, b, e), p = from + (to - from) * Float(k); if t > b - 1.2, t < e + 0.9 { a.hand = p + V2(0, 220) * Float((1 - go(t, b - 1.2, b - 0.2)) + go(t, e + 0.1, e + 0.9)) }; if now(b) { held = thing(id); held?.grab(from) }; if let h = held, t >= b { h.drag(p) }; if now(e) { held?.drop(); held = nil } }
        func touch(_ id: String, _ p: V2, _ at: Double) { if t > at - 1.1, t < at + 1.1 { a.hand = p + V2(-60, 190) * Float((1 - go(t, at - 1.1, at - 0.15)) + go(t, at + 0.35, at + 1.1)) }; if now(at) { thing(id)?.tap() } }
        switch scene {
        case "mittens": pull("mitts", [1020, 150], [890, 225], 1.6, 3.0); a.boxes[0].x += 40 * wave(t, 7.2, 8.4, 3)
        case "candles": touch("pyramid", [583, 262], 1.6)
        case "himmeli": pull("himmeli", [1108, 190], [1010, 240], 2.2, 3.4); a.squall = t > 7 && t < 9.5 ? 120 : 0
        case "robin": touch("viscum", [1108, 150], 2.2); if now(4.6) || now(5.4) || now(7.6) { thing("robin")?.tap() }
        default: break } }
    static func wave(_ t: Double, _ a: Double, _ b: Double, _ n: Double) -> Double { t < a || t > b ? 0 : sin((t - a) / (b - a) * n * 2 * .pi) }
    static func go(_ t: Double, _ a: Double, _ b: Double) -> Double { Double(smooth(Float(a), Float(b), Float(t))) }

    /// What happens on the desk at time t. Times below zero prepare it and are not filmed.
    static func act(_ scene: String, _ t: Double) -> Act {
        if scene == "close" {
            // Two overlapping windows. Keep each number in the on-screen list until its fade ends.
            func fade(_ start: Double) -> Double { t < start + 0.26 ? exp(-24 * max(0, t - start)) : 0 }
            let windows = [Box(x: 75, y: 110, w: 700, h: 320, alpha: fade(1)),
                           Box(x: 110, y: 245, w: 1090, h: 392, kind: 1, alpha: fade(2.8))]
            return Act(boxes: windows, sky: Climate(T: -4, R: t < -5 ? 2 : 0.1, clear: 0), hurry: t < -5 ? 200 : 1)
        }
        var a = Act(boxes: desk); if scene == "wide" || scene == "bare" { a.boxes = [Box(x: 40, y: 168, w: 1200, h: 420)] }; if shows[scene] != nil { a.boxes = scene == "skaters" ? [Box(x: 150, y: 300, w: 760, h: 330)] : porch; if t < 0 { a.hurry = t < -5 ? 60 : 8; a.sky = Climate(T: -4, R: 1.2, clear: 0); return a }; a.sky = Climate(T: -4, R: 0.8, clear: 0); play(scene, t, &a); return a }; if t < 0, scene != "bare" { a.hurry = t < -5 ? 220 : 20; a.sky = Climate(T: -4, R: t < -5 ? 2 : 0.3, clear: 0); return a }
        switch scene {
        case "push":                                                                   // along, stop, a second groove, a press from above, a quick swipe
            let y = desk[0].y
            if t < 5.2 { a.hand = V2(Float(170 + 190 * go(t, 0.6, 2.6) + 90 * go(t, 3.8, 4.8)), Float(y - 9)) } else if t < 9 { a.hand = V2(560, Float(y - 40 + 34 * go(t, 5.6, 6.4) - 34 * go(t, 6.9, 7.4) + 34 * go(t, 7.8, 8.4))) }
            else { a.hand = V2(Float(560 + 80 * go(t, 9, 9.35) - 460 * go(t, 9.6, 10.05)), Float(y - 40 + 32 * go(t, 9.3, 9.55))) }
        case "card": a.hand = V2(Float(352 + 40 * go(t, 0, 1)), Float(desk[0].y - 9 - 80 * go(t, 1.1, 1.3)))             // deep snow and one groove, for the pictures in the settings
        case "shake":                                                                  // the upper window, then the lower one: it all goes down to the Dock
            a.boxes[0].x += 46 * wave(t, 0.8, 2.2, 5); a.boxes[1].x += 46 * wave(t, 4.4, 5.8, 5); a.boxes[0].y += 10 * wave(t, 0.8, 2.2, 3)
        case "dock":
            a.near = t > 0.6 && t < 9; a.hand = V2(Float(250 + 560 * go(t, 0.6, 4.5) - 330 * go(t, 5.2, 8)), Float(H - 44)); if t < 0.6 { a.hand = V2(250, Float(H - 44 - (0.6 - t) * 300)) }; if t > 9 { a.hand.y -= Float((t - 9) * 300) }
        case "slab": a.hurry = 20; a.sky = Climate(T: -2, R: 3, clear: 0)
        case "melt":                                                                   // a mild spell, then the cold comes back
            a.sky = t < 9 ? Climate(T: 2.4, R: 0, clear: 0) : Climate(T: -6, R: 0, clear: 0.2); a.hurry = 24
        case "ice": a.sky = t < 12 ? Climate(T: 2, R: 0.4, clear: 0) : t < 22 ? Climate(T: -7, R: 0, clear: 0) : Climate(T: -9, R: 0, clear: 1); a.hurry = 40; if t > 34 { a.hurry = 1 }; a.boxes[0].x += t > 35 ? 16 * wave(t, 35, 35.6, 4) : 0
        case "frost": a.sky = Climate(T: -9, R: 0, clear: 1); a.hurry = 34
        case "round": a.sky = nil; a.hurry = 100
        case "wind": a.squall = t > 1 && t < 6 ? 150 : 0
        case "wide": a.boxes = [Box(x: 40, y: 168, w: 1200, h: 420)]; if t < 0 { a.hurry = t < -5 ? 220 : 20 }
        case "bare": a.boxes = [Box(x: 40, y: 168, w: 1200, h: 420)]; a.sky = Climate(T: -4, R: 0, clear: 0)
        case "sound":                                                                  // a gust, two strokes through the snow, a window shaken, then a thaw: everything there is to hear
            a.squall = t > 2 && t < 5.5 ? 150 : 0; a.hand = V2(Float(170 + 190 * go(t, 7, 8.6) + 150 * go(t, 9.2, 10.2)), Float(desk[0].y - 9 - 90 * (1 - go(t, 6.4, 6.9)) - 120 * go(t, 10.3, 11)))
            a.boxes[1].x += 46 * wave(t, 12, 13.4, 5); a.boxes[1].y += 10 * wave(t, 12, 13.4, 3); if t > 15 { a.sky = Climate(T: 2.4, R: 0, clear: 0); a.hurry = t < 20 ? 40 : 8 }
        case "still": a.sky = Climate(T: -4, R: 1.5, clear: 0)
        default: break }
        return a
    }

    static func main() {
        if argv.count > 1, argv[1] == "bench" { bench(); return }
        if argv.count > 1, argv[1] == "weather" { Climate.begin(); for a in Amount.allCases { var snow = 0, thaw = 0, both = 0, line = ""; for m in 0..<600 { let c = Climate.at(Date(timeIntervalSinceNow: Double(m) * 60), a); if c.R > 0.1 { snow += 1 }; if c.T > 0.3 { thaw += 1 }; if c.R > 0.1, c.T > 0.3 { both += 1 }; if m < 220, m % 4 == 0 { line += c.T > 0.3 ? "~" : c.R > 2.4 ? "#" : c.R > 0.1 ? "*" : c.clear > 0.5 ? "+" : "." } }
                print(a.rawValue, "snow \(snow / 6)% thaw \(thaw / 6)% both \(both)", line) }
            var n = 0, was = false, long = 0; for i in 0..<36000 { let g = abs(Climate.gust(Double(i) / 10 + 500, .light)) > 70; if g { long += 1 }; if g, !was { n += 1 }; was = g }; print("gusts an hour:", n, "seconds of them:", long / 10); return }
        if argv.count > 1, argv[1] == "faces" { faces(); return }
        if argv.count > 1, argv[1] == "fuzz" { fuzz(); return }
        guard argv.count > 1, let g = GPU.kit else { print("no scene, or no Metal"); exit(1) }
        let name = argv[1], seconds = Double(opt("seconds") ?? "12")!, at = opt("at")?.split(separator: ",").compactMap { Double($0) }, out = opt("out") ?? "film.mp4", clean = argv.contains("--clean")
        Settings.shared.snowing = true; Settings.shared.onDock = true; Settings.shared.village = argv.contains("--village"); Settings.shared.feel = Feel(rawValue: opt("feel") ?? "mixed")!; let p = Pretend(), px = Int(W * scale), py = Int(H * scale); p.dock = dock(.zero, 0); var k = 0.0
        if name == "round" { var s = 0.0; while !(Climate.at(Date(timeIntervalSinceNow: s), .natural).R < 0.02 && Climate.at(Date(timeIntervalSinceNow: s + 60), .natural).R >= 0.02) { s += 60 }; Scene.shift = s - 120 }
        let scene = Scene(p, width: W, height: H, scale: Float(scale)); scene.wallpaper(opt("wall").map { URL(filePath: $0) })
        if let q = opt("school").flatMap(School.init) ?? shows[name]?.school { Settings.shared.lamps = opt("lamps").flatMap(Lamps.init) ?? shows[name]?.lamps ?? .always; Trim.shared.dress(q, Set((opt("pieces") ?? shows[name]?.pieces)?.split(separator: ",").map(String.init) ?? Array(q.usual))) }
        let brush = Brush(), textures = (0..<3).map { _ -> MTLTexture in let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: px, height: py, mipmapped: false); d.usage = [.renderTarget, .shaderRead]; d.storageMode = .shared; return g.device.makeTexture(descriptor: d)! }
        let paper = scene.blurred.flatMap(g.paper), bg = background(px, py); var made: [String: CGImage] = [:]
        let c = CGContext(data: nil, width: px, height: py, bitsPerComponent: 8, bytesPerRow: px * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
        let crop = opt("crop")?.split(separator: ",").compactMap { Double($0) }.map { $0 * scale }, cut = crop.map { CGRect(x: $0[0], y: $0[1], width: $0[2], height: $0[3]) } ?? CGRect(x: 0, y: 0, width: px, height: py)
        // --look all, or --look fresh,glass: the same snow in several looks at once, so that they can be compared. FILE.mp4 becomes FILE-fresh.mp4 and so on.
        let looks = opt("look") == "all" ? Look.allCases : opt("look")?.contains(",") == true ? opt("look")!.split(separator: ",").compactMap { Look(rawValue: String($0)) } : [scene.pref.look], films = looks.map { l -> (Process, Pipe) in let film = Process(), pipe = Pipe(), file = looks.count > 1 ? out.replacingOccurrences(of: ".mp4", with: "-\(l.rawValue).mp4") : out; film.executableURL = URL(filePath: "/bin/sh"); film.standardInput = pipe
            film.arguments = ["-c", "exec \(opt("ffmpeg") ?? "/opt/homebrew/bin/ffmpeg") -y -loglevel error -f rawvideo -pix_fmt bgra -s \(px)x\(py) -r \(fps) -i - -vf 'crop=\(Int(cut.width)):\(Int(cut.height)):\(Int(cut.minX)):\(Int(cut.minY))' -c:v libx264 -preset veryfast -g 20 -crf 18 -pix_fmt yuv420p '\(file)'"]
            if at == nil { try! film.run() }; return (film, pipe) }
        // --sound: what one hears, in the same moments as the picture, in a file of its own next to it.
        var tape: AVAudioFile?, reel: AVAudioPCMBuffer?; if argv.contains("--sound") { let q = Settings.shared; q.sound = true; q.noises = true; q.volume = Double(opt("volume") ?? "0.6")!; q.place = Place(rawValue: opt("place") ?? "outside")!; q.tune = Tune(rawValue: opt("tune") ?? "none")!; q.giveWay = false
            Sound.shared.startOffline(); let f = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!; reel = AVAudioPCMBuffer(pcmFormat: f, frameCapacity: 4096); tape = try! AVAudioFile(forWriting: URL(filePath: out).deletingPathExtension().appendingPathExtension("wav"), settings: f.settings) }
        let before = Double(opt("before") ?? (name == "round" ? "0" : "13"))!, dt = 1 / 60.0; var t = -before, n = 0, shot = 0; let every = max(1, Int(60 / fps))
        while t < (at?.last.map { $0 + 0.02 } ?? seconds) {
            var a = act(name, t); if let h = opt("still-hand")?.split(separator: ",").compactMap({ Float($0) }) { a.hand = V2(h[0], h[1]) }
            k += ((a.near ? 1 : 0) - k) * min(1, dt * 14); p.dock = dock(a.hand, k); p.hand = a.hand; p.sky = a.sky; p.typing = a.typing; if name != "round" { p.ahead += dt * Double(a.hurry - 1) }; scene.hurry = a.hurry; scene.squall = a.squall; if name == "round" { Scene.shift += dt * 100 }
            Scene.piling = t < 0 && name != "round"
            p.windows = a.boxes.enumerated().filter { $1.alpha > 0 }.map { Win(id: 100 + $0, rect: $1.rect, layer: 0, alpha: $1.alpha) }
            if t >= 1, t - dt < 1, let b = scene.banks[101] { if name == "over" { b.slides = [Slide(at: 175, left: 44, right: 36, deep: (b.h[175]) * 0.72, time: 2.4)] } else if name == "along" { b.slides = [Slide(at: 150, left: 0, right: 131, deep: 46, time: 4, side: 1)] } }
            scene.step(Float(dt), t + 1000); if let tape { Sound.shared.desk = scene.heard(t + 1000); Sound.shared.tick(Float(dt), t + 1000); Sound.shared.pull(800, reel!); if t >= 0 { try? tape.write(from: reel!) } }; t += dt; n += 1
            let due = at.map { shot < $0.count && t >= $0[shot] } ?? (t >= 0 && n % every == 0); guard due else { continue }
            for (look, film) in zip(looks, films) { scene.pref.look = look
            let ledges = scene.banks.values.sorted { $0.rect.minY < $1.rect.minY }.map(scene.shelf), d = scene.pictures(ledges), u = scene.uniforms
            // What hangs has windows of its own on a real desk; here it is painted with the back.
            let cb = g.queue.makeCommandBuffer()!; var back = d.back; if Trim.shared.isOut { let e = Easel(px: Float(scale)); for q in Trim.shared.pieces where q.place == .sky || q.place == .ground { e.hold { q.draw(e) } }; back.low = e }
            for (tex, q) in zip(textures, [back, d.under, d.front]) { let r = MTLRenderPassDescriptor(), x = r.colorAttachments[0]!; x.texture = tex; x.loadAction = .clear; x.clearColor = .init(red: 0, green: 0, blue: 0, alpha: 0); let e = cb.makeRenderCommandEncoder(descriptor: r)!; brush.paint(e, u, q, paper: paper); e.endEncoding() }
            cb.commit(); cb.waitUntilCompleted(); let L = textures.map(image)
            let full = CGRect(x: 0, y: 0, width: px, height: py)
            c.draw(bg, in: full); c.draw(L[0], in: full)
            for (i, b) in a.boxes.enumerated().reversed() where b.alpha > 0 { let key = "\(i) \(b.w) \(b.h)"; if made[key] == nil { made[key] = window(b, front: i == 0) }; let m = made[key]!, q = 40 * scale
                c.setAlpha(b.alpha)
                c.draw(m, in: CGRect(x: (b.x * scale).rounded() - q, y: Double(py) - ((b.y + b.h) * scale).rounded() - q, width: Double(m.width), height: Double(m.height))) }
            c.setAlpha(1)
            c.draw(L[1], in: full); drawDock(c, p.dock!, Double(py)); c.draw(L[2], in: full)
            if a.hand.x > 0, !clean { arrow(c, a.hand, Double(py)) }
            if at == nil { film.1.fileHandleForWriting.write(Data(bytesNoCopy: c.data!, count: px * py * 4, deallocator: .none)) } else { let i = c.makeImage()!.cropping(to: cut)!, f = URL(filePath: out).appending(path: "\(name)-\(scene.pref.look.rawValue)-\(String(format: "%04.1f", at![shot])).png"); try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
                let z = CGImageDestinationCreateWithURL(f as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(z, i, nil); CGImageDestinationFinalize(z) }
            }; shot += 1
        }
        if at == nil { for f in films { try? f.1.fileHandleForWriting.close(); f.0.waitUntilExit() } }
        print(name, scene.pref.look.rawValue, "banks", scene.banks.values.map { String(format: "%.1f", $0.h.max() ?? 0) }.joined(separator: " "), "ice", scene.eaves.values.flatMap { $0 }.map(\.ice).max() ?? 0)
    }

    /// Everything at random for some minutes: windows come, go, move and change size, the pointer runs about, settings and weather change. Nothing may crash, and every number must stay a number.
    static func fuzz() {
        var left = 0
        let set = Settings.shared; set.snowing = true; set.onDock = true; let g = GPU.kit!, p = Pretend(), s = Scene(p, width: W, height: H, scale: 2); p.dock = dock(.zero, 0); p.sky = Climate(T: -4, R: 3, clear: 0)
        func box() -> Win { Win(id: .random(in: 1...9), rect: CGRect(x: .random(in: -300...1100), y: .random(in: 20...700), width: .random(in: 30...1300), height: .random(in: 40...500)), layer: 0) }
        var wins = [box()], t = 1000.0, n = 0, hand = V2(400, 300), go = V2(), k = 0.0, bad = 0; let end = CFAbsoluteTimeGetCurrent() + Double(opt("seconds") ?? "40")!
        while CFAbsoluteTimeGetCurrent() < end { n += 1; left -= 1; if left == 0 { s.hurry = 1; Scene.piling = false }
            switch Int.random(in: 0..<400) {
            case 0...1: let w = box(); if !wins.contains(where: { $0.id == w.id }) { wins.insert(w, at: .random(in: 0...wins.count)) }
            case 2: if wins.count > 1 { wins.remove(at: .random(in: 0..<wins.count)) }
            case 3: wins.shuffle()
            case 4...5: set.look = Look.allCases.randomElement()!
            case 6: set.feel = Feel.allCases.randomElement()!
            case 7: set.village.toggle()
            case 8: set.depth = Depth.allCases.randomElement()!
            case 9: p.sky = [Climate(T: -4, R: 3, clear: 0), Climate(T: 3, R: 0, clear: 0), Climate(T: -9, R: 0, clear: 1), Climate(T: -1, R: 6, clear: 0)].randomElement()!
            case 10: if left <= 0 { let fill = Bool.random(); left = fill ? 480 : 3600; Scene.piling = fill; s.hurry = fill ? 220 : 100 }                      // the two paces the app has
            case 11: s.squall = [0, 150, -150].randomElement()!
            default: break }
            if n % 700 < 200, !wins.isEmpty { let i = n / 700 % wins.count; let r = wins[i].rect; wins[i] = Win(id: wins[i].id, rect: n / 700 % 2 == 0 ? r.offsetBy(dx: .random(in: -40...40), dy: .random(in: -20...20)) : CGRect(x: r.minX + .random(in: -9...9), y: r.minY, width: max(20, r.width + .random(in: -30...30)), height: r.height), layer: 0) }
            go += [rnd(-9, 9), rnd(-9, 9)]; go *= 0.96; hand += go; hand = simd_clamp(hand, [0, 0], [Float(W), Float(H)]); p.hand = hand; k += ((hand.y > 720 ? 1 : 0) - k) * 0.2; p.dock = dock(hand, k); p.windows = wins
            s.step(1 / 60, t); t += 1 / 60; p.ahead += Double(s.hurry - 1) / 60
            if n % 40 == 0 { let ledges = s.banks.values.map(s.shelf), d = s.pictures(ledges); if d.front.columns.isEmpty { bad += 0 }; for b in s.banks.values { for i in b.h.indices where !b.h[i].isFinite || b.h[i] < -0.01 || b.h[i] > 90 || !b.den[i].isFinite || b.den[i] < 20 || b.sink[i] > b.h[i] + 0.5 { bad += 1; if bad < 6 { print("odd", b.id, i, b.h[i], b.den[i], b.sink[i]) } } } }
        }
        _ = g; print(String(format: "fuzz: %.0f minutes of desk time, %d odd numbers, dust %d lumps %d", Double(n) / 3600, bad, s.dust.count, s.lumps.count))
    }

    /// Looks for upright faces in the snow, the thing that must not be seen: how many seconds per minute some bank has a drop of more than 7 points within 6, and what was going on when it began.
    static func faces() {
        Settings.shared.snowing = true; Settings.shared.onDock = true
        for (name, sky, minutes) in [("snow", Climate(T: -4, R: 1.5, clear: 0), 6.0), ("heavy", Climate(T: -2, R: 4, clear: 0), 6), ("thaw", Climate(T: 2, R: 0, clear: 0), 4), ("shake", Climate(T: -4, R: 1.5, clear: 0), 0.5), ("push", Climate(T: -4, R: 1.5, clear: 0), 0.5)] {
            var line = "", bad = 0, seconds = 0
            for run in 0..<6 {
                let p = Pretend(), s = Scene(p, width: W, height: H, scale: 2); p.dock = dock(.zero, 0); p.sky = sky; var t = -12.0, was = false; let hurry: Float = name == "shake" || name == "push" ? 1 : 12, end = minutes * 60 / Double(hurry)
                while t < end { let a = act(name, t); p.windows = a.boxes.enumerated().map { Win(id: 100 + $0, rect: $1.rect, layer: 0) }; p.hand = a.hand; Scene.piling = t < 0; s.hurry = t < -4 ? 220 : t < 0 ? 20 : hurry; p.sky = t < 0 ? Climate(T: -4, R: 1.5, clear: 0) : sky
                    s.step(1 / 60, t + 1000); t += 1 / 60; p.ahead += Double(s.hurry - 1) / 60
                    if t < 0 || Int(t * 60) % 15 != 0 { continue }; seconds += 1
                    var worst: Float = 0, at = 0, bank = 0; for b in s.banks.values { for i in 6..<(b.h.count - 9) where abs(b.base[i + 3] - b.base[i]) < 0.5 && b.open[i] && b.open[i + 3] { let d = abs(b.top(i + 3) - b.top(i)); if d > worst { worst = d; at = i; bank = b.id } } }
                    if worst > 7 { bad += 1; if !was, let b = s.banks[bank] { line += String(format: " [%d %.1fs id%d i%d/%d drop %.1f slides %@]", run, t, bank, at, b.h.count, worst, b.slides.map { "\($0.side):\(Int($0.at))" }.joined(separator: ",")) } }; was = worst > 7 }
            }
            print(name, String(format: "%.1f%% of the time", 100 * Float(bad) / Float(max(1, seconds))), line.prefix(900))
        }
    }

    /// What one frame costs the processor, on displays of real size.
    static func bench() {
        Settings.shared.snowing = true; Settings.shared.onDock = true; Settings.shared.look = Look(rawValue: opt("look") ?? "fresh")!
        for (w, h, n) in [(1280.0, 800.0, 3), (1728, 1117, 6), (2560, 1440, 10)] {
            let p = Pretend(); p.sky = Climate(T: -4, R: 1.5, clear: 0); let s = Scene(p, width: w, height: h, scale: 2)
            p.windows = (0..<n).map { i in Win(id: 200 + i, rect: CGRect(x: 40 + Double(i * 211 % Int(w - 700)), y: 80 + Double(i * 173 % Int(h - 500)), width: 640 + Double(i % 3) * 120, height: 380), layer: 0) }
            var t = 1000.0; s.hurry = 220; for _ in 0..<600 { s.step(1 / 60, t); t += 1 / 60 }; s.hurry = 1; for _ in 0..<200 { s.step(1 / 60, t); t += 1 / 60 }
            func run(_ f: () -> Void) -> Double { let a = CFAbsoluteTimeGetCurrent(); for _ in 0..<600 { f(); t += 1 / 60 }; return (CFAbsoluteTimeGetCurrent() - a) / 600 * 1000 }
            var sink = 0; let step = run { s.step(1 / 60, t) }, shelves = s.banks.values.map(s.shelf), draw = run { let d = s.pictures(shelves); sink += d.front.columns.count }, flat = run { let d = s.pictures(shelves, front: false); sink += d.back.flakes.count }
            print(String(format: "%4.0f x %4.0f, %2d windows, %4d flakes: step %.3f ms, all pictures %.3f ms, only flakes %.3f ms", w, h, n, s.flakes.count, step, draw, flat), sink > 0 ? "" : "?")
        }
    }

    /// The pointer, in its usual size.
    static func arrow(_ c: CGContext, _ p: V2, _ h: Double) {
        let P: [(Double, Double)] = [(0, 0), (0, 16.6), (3.9, 13), (6.5, 19.2), (9.3, 18), (6.7, 12), (12, 11.7)]; c.saveGState(); c.translateBy(x: 0, y: h); c.scaleBy(x: scale, y: -scale); c.translateBy(x: Double(p.x), y: Double(p.y))
        c.beginPath(); c.move(to: .zero); for q in P.dropFirst() { c.addLine(to: CGPoint(x: q.0, y: q.1)) }; c.closePath(); let path = c.path!
        c.setShadow(offset: CGSize(width: 0, height: -1.5 * scale), blur: 3 * scale, color: grey(0, 0.35)); c.setLineJoin(.round); c.setLineWidth(2.4); c.setStrokeColor(grey(1)); c.strokePath(); c.setShadow(offset: .zero, blur: 0); c.addPath(path); c.setFillColor(grey(0)); c.fillPath(); c.restoreGState()
    }

    static func image(_ t: MTLTexture) -> CGImage {
        let row = t.width * 4; var b = Data(count: row * t.height); b.withUnsafeMutableBytes { t.getBytes($0.baseAddress!, bytesPerRow: row, from: MTLRegionMake2D(0, 0, t.width, t.height), mipmapLevel: 0) }
        return CGImage(width: t.width, height: t.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: row, space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue), provider: CGDataProvider(data: b as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    static func context(_ w: Int, _ h: Int) -> CGContext { CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)! }
    static func grey(_ v: Double, _ a: Double = 1) -> CGColor { CGColor(srgbRed: v, green: v, blue: min(1, v * 1.01), alpha: a) }

    static func background(_ w: Int, _ h: Int) -> CGImage {
        let c = context(w, h); c.setFillColor(CGColor(srgbRed: 0.30, green: 0.39, blue: 0.45, alpha: 1)); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
        if let p = opt("wall"), let s = CGImageSourceCreateWithURL(URL(filePath: p) as CFURL, nil), let i = CGImageSourceCreateImageAtIndex(s, 0, nil) { let k = max(Double(w) / Double(i.width), Double(h) / Double(i.height)), a = Double(i.width) * k, b = Double(i.height) * k; c.interpolationQuality = .high; c.draw(i, in: CGRect(x: (Double(w) - a) / 2, y: (Double(h) - b) / 2, width: a, height: b)) }
        return c.makeImage()!
    }
    /// A window that belongs to no app: bars instead of words.
    static func window(_ b: Box, front: Bool) -> CGImage {
        let s = scale, q = 40.0, c = context(Int((b.w + 2 * q) * s), Int((b.h + 2 * q) * s)); c.scaleBy(x: s, y: s); c.translateBy(x: q, y: q); let night = b.dark || dark, r = CGRect(x: 0, y: 0, width: b.w, height: b.h), path = CGPath(roundedRect: r, cornerWidth: 18, cornerHeight: 18, transform: nil)
        c.setShadow(offset: CGSize(width: 0, height: -10 * s), blur: 26 * s, color: grey(0, front ? 0.38 : 0.26)); c.addPath(path); c.setFillColor(grey(night ? 0.13 : 1)); c.fillPath(); c.setShadow(offset: .zero, blur: 0); c.addPath(path); c.clip()
        let ink = night ? 1.0 : 0.0; func bar(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ a: Double) { c.addPath(CGPath(roundedRect: CGRect(x: x, y: b.h - y - h, width: w, height: h), cornerWidth: h / 2, cornerHeight: h / 2, transform: nil)); c.setFillColor(grey(ink, a)); c.fillPath() }
        for (i, k) in [(1.0, 0.37, 0.34), (1, 0.74, 0.18), (0.16, 0.79, 0.25)].enumerated() { c.setFillColor(front ? CGColor(srgbRed: k.0, green: k.1, blue: k.2, alpha: 1) : grey(ink, 0.16)); c.fillEllipse(in: CGRect(x: 18 + Double(i) * 21, y: b.h - 31, width: 13, height: 13)) }
        if b.kind == 0 { c.setFillColor(grey(ink, 0.035)); c.fill(CGRect(x: 0, y: 0, width: 150, height: b.h)); for i in 0..<6 { bar(20, 58 + Double(i) * 27, [70, 92, 60, 84, 74, 96][i], 7, i == 1 ? 0.35 : 0.14) }; bar(178, 21, 120, 9, 0.4)
            for i in 0..<Int((b.h - 90) / 22) { bar(178, 62 + Double(i) * 22, (b.w - 230) * [1, 0.93, 0.97, 0.52, 0, 1, 0.9, 0.95, 0.7, 0][i % 10], 7, 0.12) } }
        else if b.kind == 1 { bar(b.w / 2 - 50, 21, 100, 8, 0.3); for i in 0..<Int((b.h - 80) / 20) { let k = [34.0, 0, 18, 36, 36, 54, 36, 18, 0, 0, 18][i % 11]; bar(24 + k, 58 + Double(i) * 20, [130, 0, 210, 160, 240, 120, 70, 30, 0, 150, 190][i % 11], 7, 0.26); bar(170 + k + 90, 58 + Double(i) * 20, [60, 0, 0, 90, 0, 60, 110, 0, 0, 50, 0][i % 11], 7, 0.13) } }
        else { bar(96, 22, 90, 8, 0.35); for i in 0..<Int((b.h - 60) / 24) { bar(22, 62 + Double(i) * 24, b.w * 0.5, 7, 0.14); bar(b.w - 90, 62 + Double(i) * 24, 60, 7, 0.10) } }
        c.resetClip(); c.addPath(CGPath(roundedRect: r.insetBy(dx: 0.25, dy: 0.25), cornerWidth: 17.75, cornerHeight: 17.75, transform: nil)); c.setStrokeColor(grey(night ? 1 : 0, night ? 0.22 : 0.10)); c.setLineWidth(0.5); c.strokePath()
        return c.makeImage()!
    }
    static let hues: [(Double, Double, Double)] = [(0.36, 0.56, 0.80), (0.90, 0.90, 0.89), (0.42, 0.62, 0.52), (0.84, 0.66, 0.38), (0.25, 0.28, 0.33), (0.78, 0.45, 0.40), (0.55, 0.50, 0.72), (0.93, 0.93, 0.92), (0.38, 0.66, 0.70), (0.30, 0.45, 0.42), (0.88, 0.78, 0.60), (0.48, 0.55, 0.62), (0.70, 0.40, 0.52), (0.62, 0.66, 0.70)]
    static func drawDock(_ c: CGContext, _ d: DockShape, _ h: Double) {
        let s = scale, r = d.now; c.saveGState(); c.translateBy(x: 0, y: h); c.scaleBy(x: s, y: -s)
        let g = CGPath(roundedRect: r, cornerWidth: 24, cornerHeight: 24, transform: nil); c.addPath(g); c.setFillColor(dark ? grey(0.2, 0.55) : grey(1, 0.42)); c.fillPath(); c.addPath(g); c.setStrokeColor(grey(1, 0.5)); c.setLineWidth(0.7); c.strokePath()
        for (index, item) in d.items.enumerated() {
            let picture = DockShape.artwork(in: item)
            let radius = item.width * 0.19
            let hue = hues[index % hues.count]
            c.addPath(CGPath(roundedRect: picture, cornerWidth: radius, cornerHeight: radius, transform: nil))
            c.setFillColor(CGColor(srgbRed: hue.0, green: hue.1, blue: hue.2, alpha: 1))
            c.fillPath()
        }
        c.restoreGState()
    }
}
