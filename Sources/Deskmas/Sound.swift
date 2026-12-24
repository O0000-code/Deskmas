// What the snow sounds like. Snow swallows sound, so there is little to hear: the wind is as strong as the wind on the screen, and what slides, drips or is pushed is heard where it happens.
// Off until the user wants it. Nothing runs while it is off, while the displays sleep, or while somebody is in a call.
import AVFAudio
import AppKit
import CoreAudio

/// Where one listens.
enum Place: String, CaseIterable, Identifiable { case outside, hearth, none
    var id: Self { self }
    var title: String { switch self { case .outside: say("Outdoors", "户外"); case .hearth: say("Fireplace", "壁炉边"); case .none: say("None", "无") } }
    var note: String { switch self { case .outside: say("Snowfall and wind that follow the screen", "落雪声与风声，随画面变化"); case .hearth: say("A crackling fire, with muffled wind outside", "柴火声，窗外隐约有风"); case .none: say("Snow sounds only", "仅播放互动音效") } }
    var symbol: String { switch self { case .outside: "cloud.snow"; case .hearth: "flame"; case .none: "speaker.slash" } }
}
enum Tune: String, CaseIterable, Identifiable { case none, musicbox, piano
    var id: Self { self }
    var title: String { switch self { case .none: say("None", "无"); case .musicbox: say("Music box", "八音盒"); case .piano: say("Piano", "钢琴") } }
}

final class Sound {
    static let shared = Sound()
    enum Noise: String, CaseIterable { case slide, thump, brush, crunch, drip, icicle, bell, sleigh }
    enum Bed: String, CaseIterable { case hush, wind, blow, thaw, hearth, musicbox, piano }

    /// What the desk is doing now; the app tells it several times a second.
    struct Desk { var snow: Float = 0, wind: Float = 0, thaw: Float = 0 }          // snow: 0…1 how much falls; wind: points per second, with its direction; thaw: 0…1
    var desk = Desk()

    private let pref = Settings.shared
    private var engine: AVAudioEngine?, outdoors = AVAudioMixerNode(), window = AVAudioUnitEQ(numberOfBands: 1), noises = AVAudioMixerNode()
    private var beds: [Bed: (node: AVAudioPlayerNode, takes: [AVAudioFile], level: Float, running: Bool)] = [:]
    private var voices: [AVAudioPlayerNode] = [], next = 0, takes: [String: [AVAudioPCMBuffer]] = [:], last: [Noise: Int] = [:], heard: [Noise: Double] = [:]
    private var quiet: Float = 1, away = false, asked = 0.0, clock = 0.0, rung = -1, idle = 0.0
    private let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
    private(set) var offline = false
    var running: Bool { engine != nil }

    /// Tests pull the sound out of the engine themselves instead of sending it to the loudspeakers.
    func pull(_ frames: AVAudioFrameCount, _ b: AVAudioPCMBuffer) { _ = try? engine?.renderOffline(frames, to: b) }
    func startOffline() { offline = true; start() }

    private init() {
        let n = NSWorkspace.shared.notificationCenter
        for (name, gone) in [(NSWorkspace.screensDidSleepNotification, true), (NSWorkspace.sessionDidResignActiveNotification, true), (NSWorkspace.screensDidWakeNotification, false), (NSWorkspace.sessionDidBecomeActiveNotification, false)] {
            n.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.away = gone; if gone { self?.stop() } } }                 // a Mac that plays something never goes to sleep by itself
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: nil, queue: .main) { [weak self] n in
            guard let self, let e = self.engine, n.object as? AVAudioEngine === e, !self.offline else { return }; self.stop() }                         // other headphones: begin anew
    }

    // MARK: on and off
    private func start() {
        guard engine == nil, let folder = Optional(resource("sound")), FileManager.default.fileExists(atPath: folder.path) else { return }
        let e = AVAudioEngine(); outdoors = AVAudioMixerNode(); noises = AVAudioMixerNode(); window = AVAudioUnitEQ(numberOfBands: 1); let stereo = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        if offline { try? e.enableManualRenderingMode(.offline, format: stereo, maximumFrameCount: 4096) }
        for n in [outdoors, noises, window] as [AVAudioNode] { e.attach(n) }
        // Behind a window pane little more than the low part of the wind gets through.
        let pane = window.bands[0]; pane.filterType = .lowPass; pane.frequency = 20000; pane.bypass = false
        e.connect(outdoors, to: window, format: stereo); e.connect(window, to: e.mainMixerNode, format: stereo); e.connect(noises, to: e.mainMixerNode, format: stereo)
        voices = (0..<10).map { _ in let v = AVAudioPlayerNode(); e.attach(v); e.connect(v, to: noises, format: format); return v }
        for b in Bed.allCases { let all = (b == .musicbox || b == .piano ? (1...9).map { "\(b.rawValue)-\($0).m4a" } : [b.rawValue + ".m4a"]).compactMap { try? AVAudioFile(forReading: folder.appending(path: $0)) }; guard let f = all.first else { continue }
            let p = AVAudioPlayerNode(); e.attach(p); e.connect(p, to: [.hush, .wind, .blow, .thaw].contains(b) ? outdoors : e.mainMixerNode, format: f.processingFormat); p.volume = 0; beds[b] = (p, all, 0, false) }
        e.mainMixerNode.outputVolume = 0; e.prepare(); guard (try? e.start()) != nil else { beds = [:]; voices = []; return }
        engine = e; quiet = 0; voices.forEach { $0.play() }
    }
    private func stop() { guard let e = engine else { return }; beds.values.forEach { $0.node.stop() }; e.stop(); engine = nil; beds = [:]; voices = []; takes = [:]; last = [:] }

    /// A long recording over and over. It is read from the disk piece by piece. Music is not a loop: its takes change places, and between two of them it is quiet for a while.
    private func roll(_ b: Bed) {
        guard var x = beds[b], !x.running else { return }; x.running = true; beds[b] = x; let node = x.node, takes = x.takes, music = b == .musicbox || b == .piano; var k = music ? Int.random(in: 0..<takes.count) : 0, on: (() -> Void)?
        let still = { [weak self, weak node] in guard let self, let node, self.beds[b]?.node === node else { return false }; return self.beds[b]?.running == true }
        on = { [weak node] in guard still(), let node else { on = nil; return }; let f = takes[k % takes.count]; k += 1
            node.scheduleFile(f, at: nil, completionCallbackType: music ? .dataPlayedBack : .dataConsumed) { _ in DispatchQueue.main.asyncAfter(deadline: .now() + (music ? Double.random(in: 8...20) : 0)) { on?() } } }
        on?(); if !music { on?() }; node.play()
    }
    private func rest(_ b: Bed) { guard var x = beds[b], x.running else { return }; x.running = false; beds[b] = x; x.node.stop() }

    /// Called with every picture. Everything swells and fades; nothing is switched.
    func tick(_ dt: Float, _ now: Double) {
        clock = now; let want = pref.sound && !away
        if !want, engine == nil { return }; if want, engine == nil { if now - idle > 2 { idle = now; start() } }; guard let e = engine else { return }
        if !offline, now - asked > 2 { asked = now; Others.ask() }
        let free: Float = !want ? 0 : offline ? 1 : Others.call ? 0 : pref.giveWay && Others.playing ? 0 : 1
        quiet += (free - quiet) * min(1, dt * (free < quiet ? 2.5 : 0.7)); if !want, quiet < 0.004 { stop(); return }
        let v = Float(pref.volume); e.mainMixerNode.outputVolume = quiet * v * v * 3.4

        let inside = pref.place == .hearth, out: Float = pref.place == .none ? 0 : inside ? 0.55 : 1, w = min(1.6, abs(desk.wind) / 90)
        window.bands[0].frequency += ((inside ? 420 : 20000) - window.bands[0].frequency) * min(1, dt * 1.5)
        let level: [Bed: Float] = [.hush: out * (inside ? 0 : 1) * desk.snow, .wind: out * (0.10 + 0.55 * pow(w, 1.3)) * (desk.snow > 0 || desk.thaw > 0 || w > 0.05 ? 1 : 0), .blow: out * (inside ? 0.4 : 1) * 0.6 * pow(max(0, w - 0.35), 1.5),
                                   .thaw: out * desk.thaw, .hearth: inside ? 1 : 0, .musicbox: pref.tune == .musicbox ? 1 : 0, .piano: pref.tune == .piano ? 1 : 0]
        for b in Bed.allCases { guard var x = beds[b] else { continue }; let to = level[b] ?? 0
            if to > 0.003 { roll(b); x = beds[b]! }; x.level += (to - x.level) * min(1, dt * (b == .wind || b == .blow ? 1.6 : 0.8)); beds[b] = x
            x.node.volume = x.level; if b == .wind || b == .blow { x.node.pan += (max(-0.35, min(0.35, -desk.wind / 260)) - x.node.pan) * min(1, dt) }                  // it comes from where it blows from
            if to <= 0.003, x.level < 0.002 { rest(b) } }
        chime()
    }

    /// With the village: its church strikes the real hour. On Christmas Eve and Christmas Day, when it is dark, a sleigh passes ten minutes later.
    private func chime() {
        guard pref.village, pref.noises, !offline else { return }; let c = Calendar.current.dateComponents([.month, .day, .hour, .minute], from: Date()); guard let h = c.hour, let m = c.minute else { return }
        let key = h * 60 + m; if key == rung { return }; let first = rung < 0; rung = key; if first { return }
        if m == 0 { for k in 0..<((h + 11) % 12 + 1) { DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 2.6) { [weak self] in self?.hit(.bell, 0.25, 1, forced: true) } } }
        if m == 10, c.month == 12, c.day == 24 || c.day == 25, h >= 17 { hit(.sleigh, 0, 1, forced: true) }
    }

    // MARK: things that happen
    /// How soon the same thing may be heard again, in seconds, and how loud its recordings are played.
    private static let gap: [Noise: Double] = [.slide: 0.22, .thump: 0.5, .brush: 0.13, .crunch: 0.16, .drip: 0.35, .icicle: 0.3, .bell: 0, .sleigh: 5]
    /// `x` runs from -1 at the left edge of the desk to 1 at the right one, `power` from 0 to 1.
    func hit(_ n: Noise, _ x: Float, _ power: Float, forced: Bool = false) {
        guard engine != nil, pref.noises, quiet > 0.05, power > 0.02, forced || clock - (heard[n] ?? -9) > (Sound.gap[n] ?? 0) else { return }; heard[n] = clock
        let all = recordings(n); guard !all.isEmpty else { return }
        var k = Int.random(in: 0..<all.count); if all.count > 1, k == last[n] { k = (k + 1) % all.count }; last[n] = k                         // never the same one twice in a row
        let v = voices[next]; next = (next + 1) % voices.count; v.stop(); v.volume = min(1, power) * rnd(0.8, 1); v.pan = max(-0.85, min(0.85, x * 0.85)); v.scheduleBuffer(all[k]); v.play()
    }
    /// Ice, paper and pixels have sounds of their own.
    private func recordings(_ n: Noise) -> [AVAudioPCMBuffer] {
        let base = n.rawValue, m = pref.look.matter, name = (n == .slide || n == .brush || n == .crunch || n == .thump) && m != "snow" ? "\(m)-\(n == .brush || n == .crunch ? "brush" : "slide")" : base
        if let a = takes[name] { return a }; var a: [AVAudioPCMBuffer] = []
        for i in 1...16 { let u = resource("sound/\(name)-\(i).m4a"); guard FileManager.default.fileExists(atPath: u.path) else { break }
            guard let f = try? AVAudioFile(forReading: u), let raw = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length)), (try? f.read(into: raw)) != nil, let one = mono(raw) else { continue }; a.append(one) }
        takes[name] = a; return a
    }
    private func mono(_ b: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard let s = b.floatChannelData, let o = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: b.frameLength), let d = o.floatChannelData?[0] else { return nil }; let c = Int(b.format.channelCount), n = Int(b.frameLength); o.frameLength = b.frameLength
        for i in 0..<n { var x: Float = 0; for k in 0..<c { x += s[k][i] }; d[i] = x / Float(c) }; return o }
}

/// Whether another app plays something, or somebody is in a call. The system tells which processes use sound; it needs no permission, and nothing is listened to.
private enum Others {
    private static let queue = DispatchQueue(label: "others", qos: .utility); private(set) static var playing = false, call = false; private static var busy = false
    static func ask() { if busy { return }; busy = true; queue.async { let (p, c) = look(); DispatchQueue.main.async { playing = p; call = c; busy = false } } }
    private static func look() -> (Bool, Bool) {
        func address(_ s: AudioObjectPropertySelector) -> AudioObjectPropertyAddress { AudioObjectPropertyAddress(mSelector: s, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain) }
        func number(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> Int32 { var a = address(s), v: Int32 = 0, n: UInt32 = 4; return AudioObjectGetPropertyData(o, &a, 0, nil, &n, &v) == noErr ? v : 0 }
        guard #available(macOS 14.2, *) else { return (false, false) }
        var a = address(kAudioHardwarePropertyProcessObjectList), n: UInt32 = 0; let sys = AudioObjectID(kAudioObjectSystemObject); guard AudioObjectGetPropertyDataSize(sys, &a, 0, nil, &n) == noErr, n > 0 else { return (false, false) }
        var ids = [AudioObjectID](repeating: 0, count: Int(n) / 4); guard AudioObjectGetPropertyData(sys, &a, 0, nil, &n, &ids) == noErr else { return (false, false) }
        let me = ProcessInfo.processInfo.processIdentifier; var play = false, call = false
        for o in ids where number(o, kAudioProcessPropertyPID) != me { if number(o, kAudioProcessPropertyIsRunningInput) != 0 { call = true }; if number(o, kAudioProcessPropertyIsRunningOutput) != 0 { play = true } }
        return (play, call)
    }
}
