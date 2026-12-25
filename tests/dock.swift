// Repeatable Dock geometry. No system Dock, app icons or display required.
import Foundation
import simd

private struct Trial {
    let name: String, depth: Float, material: Feel, scale: Double, action: String
    var gap = false
    init(
        _ name: String,
        _ depth: Float,
        _ material: Feel,
        _ scale: Double,
        _ action: String,
        gap: Bool = false
    ) {
        self.name = name; self.depth = depth; self.material = material
        self.scale = scale; self.action = action; self.gap = gap
    }

    static let samples = [
        Trial("rise", 15, .mixed, 1.55, "rise"),
        Trial("thin", 5, .mixed, 1.55, "rise"),
        Trial("deep", 30, .mixed, 1.55, "rise"),
        Trial("slow", 15, .mixed, 1.65, "slow"),
        Trial("fast", 15, .mixed, 1.65, "fast"),
        Trial("powder", 15, .powder, 1.65, "fast"),
        Trial("clumps", 15, .clumps, 1.65, "fast"),
        Trial("low", 15, .mixed, 1.20, "fast"),
        Trial("high", 15, .mixed, 2.1, "fast"),
        Trial("gap", 15, .mixed, 1.55, "rise", gap: true),
        Trial("return", 21, .clumps, 1.85, "return"),
        Trial("village", 15, .mixed, 1.65, "slow")
    ]
}

private struct Path {
    static let width = 840, height = 214, glass = 132.0, middle = 420.0
    static let slots = (0 ..< 9).map { CGRect(x: 150 + 60 * $0, y: 132, width: 60, height: 76) }
    static let rest = CGRect(x: 140, y: 132, width: 560, height: 71)
    var sizes = [Double](repeating: 60, count: 9)
    mutating func pose(_ trial: Trial, _ time: Double, _ step: Double) -> DockShape {
        func progress(_ start: Double, _ end: Double) -> Double {
            let unit = min(1, max(0, (time - start) / (end - start))); return unit * unit * (3 - 2 * unit)
        }
        var offset = 0.0, amount = 0.0
        switch trial.action {
        case "rise":
            amount = progress(0.42, 0.83) - progress(2.03, 2.19)
        case "return":
            amount = progress(0.34, 0.54) - progress(2.46, 2.61)
            offset = -117 + 232 * progress(0.63, 1.05) - 236 * progress(1.12, 1.53) + 137 * progress(1.63, 2.34)
        default:
            let duration = trial.action == "slow" ? 1.0 : 0.21
            offset = -130 + 260 * progress(1.5 - duration, 1.5 + duration)
            amount = progress(0.20, 0.50) - progress(2.54, 2.72)
        }
        let ease = 1 - exp(-step / 0.031)
        for index in sizes.indices {
            let distance = abs(Self.slots[index].midX - Self.middle - offset) / 190
            let target = 60 *
                (1 + (trial.scale - 1) * amount * (distance < 1 ? (1 + cos(.pi * distance)) * 0.5 : 0))
            sizes[index] += (target - sizes[index]) * ease
            if abs(sizes[index] - target) < 0.002 { sizes[index] = target }
        }
        let rect = Self.rest.insetBy(dx: (540 - sizes.reduce(0, +)) / 2, dy: 0)
        var left = rect.minX + 10
        let items = sizes.map { width -> CGRect in
            defer { left += width }
            return CGRect(x: left, y: Self.glass + 60 - width, width: width, height: width + 16)
        }
        return DockShape(rest: Self.rest, now: rect, slots: Self.slots, items: items)
    }
}

private struct DockFixture { let scene: Scene; let input: Pretend; let bank: Bank }

private func makeScene(_ trial: Trial, fps: Int = 60) -> DockFixture {
    let pref = Settings.shared
    pref.snowing = true; pref.onDock = true; pref.pointer = false; pref.sound = false
    pref.village = trial.name == "village"
    pref.breeze = .calm; pref.depth = .deep; pref.look = .fresh; pref.feel = trial.material
    var path = Path()
    let input = Pretend(); input.dock = path.pose(trial, 0, 1.0 / Double(fps))
    input.sky = Climate(T: -4, R: 0, clear: 0); input.hand = [-999, -999]
    Scene.piling = true
    let scene = Scene(input, width: Double(Path.width), height: Double(Path.height), scale: 2)
    scene.falling = false; scene.flakes.removeAll()
    scene.step(1 / Float(fps), 1000)
    let bank = scene.banks[Bank.dock]!
    // Same measured-in-points material coordinates, even where slots spread.
    for index in bank.h.indices {
        let position = Float(index * 2), sample = Double(position)
        let edge = smooth(1, 13, min(position, 560 - position)), gap = trial.gap ? smooth(
            28,
            49,
            abs(position - 280)
        ) : 1
        let top = Float(0.98 + 0.13 * noise(sample / 77, 38) + 0.077 * noise(sample / 17, 77) + 0.039 * noise(
            sample / 5,
            7
        ))
        let notch = Float(0.15 * exp(-pow((sample - 271) / 11, 2)) - 0.13 * exp(-pow((sample - 289) / 8, 2)))
        bank.h[index] = trial.depth * edge * gap * (top + notch)
        bank.den[index] = 135 + 75 * (1 - trial.material.fine) + Float(9 * noise(sample / 30, 88))
        bank.bond[index] = max(
            0,
            min(1, (1 - trial.material.fine) * 0.91 + Float(0.13 * noise(sample / 19, 4)))
        )
        bank.lip[index] = smooth(5, 20, bank.h[index]) * Float(0.9 + 0.8 * noise(sample / 21, 17))
    }
    bank.lines = [bank.h.map { $0 * 0.36 }, bank.h.map { $0 * 0.73 }]
    return DockFixture(scene: scene, input: input, bank: bank)
}

private func carried(_ scene: Scene) -> Float {
    scene.lumps.reduce(Float(0)) { $0 + $1.load * $1.grains.reduce(Float(0)) { $0 + $1.r * $1.r * 2.4 }} + scene
        .dust.reduce(Float(0)) { $0 + $1.area }
}

extension World {
    private static func expect(_ condition: Bool, _ label: String) {
        check(label, condition)
    }

    /// Measured independently of the simulated support on a 2x bottom Dock.
    /// The visible edge comes from the settled icon silhouette, not its AX box.
    private static func checkIconEdges() {
        let glass = CGRect(x: 1, y: 1034, width: 1726, height: 78)
        let slot = CGRect(x: 849.81725, y: 1033.6345, width: 62.3655, height: 78.3655)
        func geometry(_ width: CGFloat) -> DockShape {
            let frame = CGRect(x: 881 - width / 2, y: 1096 - width, width: width, height: width + 16)
            return DockShape(rest: glass, now: glass, slots: [slot], items: [frame])
        }
        func rendered(_ shape: DockShape) -> Shelf {
            let bank = Bank(Bank.dock, glass, radius: 24, limit: 32)
            bank.h = Array(repeating: 1.1, count: bank.h.count)
            let mapped = bank.h.indices.map { Float(shape.place(glass.minX + Double(2 * $0))) }
            let shelf = Shelf(d: bank, o: [1, 1034], w: 1726, at: mapped, caps: shape.caps)
            var contact = DockContact()
            contact.align(shelf, 0)
            return shelf
        }
        let peak = rendered(geometry(87))
        let side = rendered(geometry(83.7))
        /// Check both the support and the final columns against independent
        /// measured edges. A self-consistent but floating support must fail.
        func seated(_ shelf: Shelf, edge: Float) -> Bool {
            var picture = Drawing()
            shelf.draw(into: &picture, strata: true)
            let centre = shelf.d.column(880)
            guard picture.columns.indices.contains(centre) else { return false }
            let snow = picture.columns[centre].a
            return abs(shelf.d.base[centre] - edge) <= 0.5 && snow.w <= edge && snow.w + snow.x > edge
        }
        expect(seated(peak, edge: 7) && seated(side, edge: 4.5),
               "thin snow meets the visible 87 and 83.7 pt icon tops")
        let offsets: [Float] = [0, 8, 16, 20, 24, 28]
        let measured: [Float] = [4.5, 4.5, 4, 3.5, 2, 0]
        let matches = zip(offsets, measured).allSatisfy { delta, height in
            [881 - delta, 881 + delta].allSatisfy { abs(side.contactAt($0).height - height) <= 0.5 }
        }
        expect(matches, "both shoulders meet the independently measured contour within one Retina pixel")
        expect(geometry(77).caps.isEmpty, "no contact while the visible icon is below the glass")
    }

    static func dockContact() {
        checkIconEdges()
        precondition(opt("store") != nil)
        for frequency in [30, 60, 120] {
            for trial in Trial.samples + [
                Trial("empty", 0, .powder, 2.1, "fast"),
                Trial("calm", 15, .mixed, 2, "fast")
            ] {
                checkTrial(trial, hz: frequency)
            }
        }
        let trial = Trial("hold", 15, .mixed, 1.6, "rise")
        let desk = makeScene(trial)
        let scene = desk.scene, input = desk.input, bank = desk.bank
        var path = Path()
        for index in 1 ... 80 {
            input.dock = path.pose(trial, Double(index) / 60, 1 / 60); scene.step(
                1 / 60,
                1000 + Double(index) / 60
            )
        }
        let original = bank.h, held = scene.shelf(bank)
        for look in Look.allCases {
            scene.pref.look = look
            let pic = scene.pictures([held]).under
            expect(
                pic.banks
                    .count == 1 &&
                    (look.layered ? pic.lines.count == pic.columns.count * 2 : pic.lines.isEmpty),
                "\(look) uses one continuous surface"
            )
        }
        for index in 81 ... 260 {
            scene.step(1 / 60, 1000 + Double(index) / 60)
        }
        expect(zip(bank.h, original).map { abs($0 - $1) }.max()! < 1.6, "stays at rest")
        input.dock = path.pose(trial, 3.6, 2); scene.step(1 / 60, 1200)
        expect(scene.lumps.isEmpty && bank.base.allSatisfy { $0 == 0 }, "no impulse on stale measurements")
    }

    private struct SurfaceCheck {
        var heightError: Float = 0, emptyPeak: Float = 0
        var covered = 0, samples = 0, drawn = 0
        mutating func inspect(_ desk: DockFixture, gap: Bool) {
            let scene = desk.scene, bank = desk.bank, initial = bank.area
            let shelf = scene.shelf(bank)
            let pic = scene.pictures([shelf])
            if initial == 0 { precondition(pic.under.banks.isEmpty && pic.front.flakes.isEmpty) }
            if initial > 0 {
                precondition(pic.under.banks.count == 1)
                for (column, value) in pic.under.columns.enumerated() {
                    let position = shelf.o.x + Float(column) * 2
                    guard let top = shelf.top(position) else { continue }
                    heightError = max(heightError, abs(shelf.o.y - top.y - value.a.x - value.a.w))
                    if shelf.contactAt(position).height > 2, value.a.x > 1 {
                        samples += 1
                        if value.a.w <= shelf.contactAt(position).height + 0.4 { covered += 1 }
                    }
                    if gap, abs(position - Float(Path.middle)) < 6 { emptyPeak = max(
                        emptyPeak,
                        value.a.x
                    ) }
                }
            }
            drawn += 1
        }
    }

    private static func checkTrial(_ trial: Trial, hz frequency: Int) {
        let desk = makeScene(trial, fps: frequency)
        let scene = desk.scene, input = desk.input, bank = desk.bank
        input.calm = trial.name == "calm"
        let initial = bank.area, interval = 1 / Float(frequency)
        var path = Path(), error: Float = 0, peak: Float = 0, uplift: Float = 0
        var maxLumps = 0, totalDust = 0
        var surface = SurfaceCheck()
        for frame in 0 ..< (frequency * 5) {
            let time = Double(frame) / Double(frequency)
            let shape = path.pose(trial, time, Double(interval))
            input.dock = shape
            scene.step(interval, 1000 + (Double(frame) + 1) / Double(frequency))
            let air = carried(scene)
            peak = max(peak, air); maxLumps = max(maxLumps, scene.lumps.count)
            totalDust = max(totalDust, scene.dust.count)
            let budget = bank.area + air + scene.faded + scene.below
            error = max(error, abs(budget - initial) / max(1, initial))
            if !shape.calm { surface.inspect(desk, gap: trial.gap) }
            uplift = max(uplift, bank.base.max() ?? 0)
            if frame % frequency == 0 { precondition(bank.h.allSatisfy { $0.isFinite && $0 >= 0 }) }
        }
        let note = "\(frequency) Hz \(trial.name), up=\(uplift), peak=\(peak), lumps=\(maxLumps), " +
            "dust=\(totalDust), contact=\(surface.covered)/\(surface.samples) " +
            "delta=\(surface.heightError), massErr=\(error)"
        expect(
            error < 0.002 && surface.heightError < 0.002 && surface.drawn > 0 && bank.base
                .allSatisfy { $0 == 0 } && surface.covered == surface.samples,
            note
        )
        if trial.gap { expect(surface.emptyPeak < 0.05, "an existing gap stays open") }
        if trial.name == "low" || input.calm || initial == 0 { expect(
            peak == 0,
            "no impact on an empty, low or reduced-motion sample"
        ) }
        if trial.name == "fast" { expect(peak > 0, "fast motion throws some of the existing snow") }
        if trial.name == "rise" || trial.name == "thin" || trial.name == "deep" { expect(
            peak < initial * 0.035,
            "no large spurious shower during a gentle lift"
        ) }
    }
}
