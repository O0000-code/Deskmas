// The sky over the desk: how cold it is, how hard it snows, how clear it is, and how the wind blows.
// Scale of this small world: one point is two centimetres, one minute is one hour. The time of day is the real one.
import Foundation

struct Climate {
    var T: Float = -4                   // degrees Celsius
    var R: Float = 1.5                  // falling snow, millimetres of melted water per hour
    var clear: Float = 0                // 0 overcast ... 1 clear sky: frost needs it
    enum Spell { case snow, thaw, freeze, frost, still }
    var spell: Spell { T > 0.3 ? .thaw : R > 0.12 ? .snow : clear > 0.5 ? .frost : T < -1 ? .freeze : .still }

    /// When the snow was switched on. "Changing" begins there, so it always begins with snow.
    static var origin = 0.0 { didSet { start = origin / 3600 } }; private static var start = 0.0
    static func begin() { origin = Date().timeIntervalSince1970 + Scene.shift }

    /// "Changing" is one low passing over after another, about a hundred minutes each: an hour of snow in the cold, a pause, a mild spell in which part of it melts, the cold front, clear frost, cloud again.
    /// It never snows and thaws at once: there is time to see it pile up first.
    private static let front: [(Double, Double)] = [(0, -5), (0.30, -4), (0.58, -2.6), (0.64, -1), (0.69, 1.9), (0.77, 1.9), (0.82, -5.5), (0.89, -8), (0.96, -8), (1, -5)]
    static func at(_ date: Date, _ sky: Amount) -> Climate {
        let h = date.timeIntervalSince1970 / 3600, day = hour(date), warm = 1.2 * cos((day - 15) / 24 * 2 * .pi)              // coldest before dawn, warmest in the middle of the afternoon
        let g = noise(h / 0.71, 2) + 0.5 * noise(h / 0.19, 3); var c = Climate()
        if sky == .natural {
            let r = h - start, q = 0.02 + r / 1.67 + 0.10 * (noise(r / 2.3 + 0.5, 4) - noise(0.5, 4)), f = q - floor(q), x = Float(f)
            c.T = Float(bend(front, f) + warm); let cloud = smooth(-0.05, 0.01, x) * (1 - smooth(0.57, 0.62, x)) + smooth(0.95, 1.00, x)
            c.R = c.T > -0.2 ? 0 : min(5, 1.9 * cloud * Float(exp(0.55 * g))); c.clear = smooth(0.80, 0.86, x) * (1 - smooth(0.92, 0.97, x)); return c }
        // A fixed snowfall never ends and never melts. Only frost comes and goes, with a mild spell of some twelve minutes every hour and a quarter.
        let q = h / 1.27 + 0.1 * noise(h / 1.9, 5), f = Float(q - floor(q)), mild = sky == .frost ? smooth(0.74, 0.79, f) * (1 - smooth(0.90, 0.94, f)) : 0
        switch sky {
        case .light: c.R = 0.6 * Float(exp(0.35 * g)); case .medium: c.R = 1.7 * Float(exp(0.40 * g)); case .heavy: c.R = 4.0 * Float(exp(0.20 * g))
        default: c.R = 0; c.clear = 1 - mild }
        c.T = (sky == .frost ? -9 : -4) + Float(warm) + mild * 10.5; return c
    }
    private static func hour(_ d: Date) -> Double { let s = TimeZone.current.secondsFromGMT(for: d); return (d.timeIntervalSince1970 + Double(s)).truncatingRemainder(dividingBy: 86400) / 3600 }
    private static func bend(_ k: [(Double, Double)], _ x: Double) -> Double {
        let i = max(1, k.firstIndex { $0.0 > x } ?? k.count - 1), a = k[i - 1], b = k[i], t = min(1, max(0, (x - a.0) / (b.0 - a.0))); return a.1 + (b.1 - a.1) * t * t * (3 - 2 * t)
    }

    /// What it is like now, and what comes next. The weather is a function of the clock, so the forecast is always right.
    static func words(_ date: Date, _ sky: Amount) -> (now: String, next: String?) {
        let c = at(date, sky), now = name(c) + String(format: " · %.0f°C", c.T == 0 ? 0 : (c.T.rounded() == 0 ? 0 : c.T))
        for m in 1...110 { let d = at(date.addingTimeInterval(Double(m) * 60), sky); if d.spell != c.spell, d.spell != .still {
            let n = m < 3 ? 3 : m < 20 ? m : Int((Double(m) / 5).rounded()) * 5
            return (now, say("\(name(d)) in about \(n) minutes", "约 \(n) 分钟后\(name(d))")) } }
        return (now, nil)
    }
    private static func name(_ c: Climate) -> String {
        switch c.spell {
        case .snow: c.R < 0.8 ? say("Light snow", "小雪") : c.R < 2.6 ? say("Snow", "中雪") : say("Heavy snow", "大雪")
        case .thaw: c.R > 0.12 ? say("Wet snow", "湿雪") : say("Thaw", "回暖融雪"); case .freeze: say("Freezing", "降温结冰"); case .frost: say("Clear, frost", "晴朗有霜"); case .still: say("Overcast", "阴") }
    }

    /// Sizes of falling snow after Gunn & Marshall (1958): few small ones and more large ones when it snows harder.
    /// `slope` is per millimetre of melted diameter; flakes that would melt to less than `least` cannot be seen from here.
    struct Sizes {
        let slope: Float, count: Float
        static let least: Float = 0.6
        init(_ R: Float) {
            let r = max(R, 0.02); slope = 2.55 * pow(r, -0.48)
            count = 3800 * pow(r, -0.87) / slope * exp(-slope * Sizes.least) / 361        // 1 at 1.5 mm/h
        }
        /// Diameter of the flake itself, in millimetres: it is mostly air, so it is larger than its drop.
        func draw() -> Float { min(7, 1.67 * (Sizes.least - log(rnd(0.001, 1)) / slope)) }
    }

    /// Wind along the desk, points per second: gusts of some seconds on a slow swell.
    static func gust(_ t: Double, _ b: Breeze) -> Float {
        let g = Float(noise(t / 9, 1) + 0.6 * noise(t / 3.1, 2)) * 26 + Float(noise(t / 47, 3)) * 20
        // And now and then a real one, that lifts the powder off the ledges for some seconds.
        let k = noise(t / 13, 8), one = Float(max(0, abs(k) - 0.5) / 0.4) * (k > 0 ? 1 : -1) * smooth(0.25, 0.4, Float(noise(t / 83, 9)))
        return g * b.force + max(-1, min(1, one)) * (b == .calm ? 0 : b == .light ? 105 : 120) + (b == .strong ? 34 * Float(max(-1, min(1, noise(t / 210, 6) * 3))) : 0)
    }
}
