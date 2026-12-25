// A real window uses a smaller radius than the Dock. Exercise both ends,
// including a dry strip, an obscured source and a moving window.
import Foundation
import simd

extension World {
    private static func windowBank() -> Bank {
        Bank(101, CGRect(x: 50, y: 60, width: 320, height: 190), radius: 18, limit: 32)
    }

    static func edgeSpills() {
        checkDepartures()
        checkWindowSurface()
        checkFirstFrame()
        checkHangingSnow()
        checkSleep()
    }

    private static func checkDepartures() {
        var count = 0, wrong = 0
        var error: Float = 0
        for side in [-1, 1] {
            let first = side < 0 ? 5 : 150
            for _ in 0 ..< 80 {
                let bank = windowBank()
                bank.h.replaceSubrange(first ..< first + 5, with: repeatElement(8, count: 5))
                let initial = bank.area
                bank.vel = [Float(-side * 240), 0]
                var moved: Float = 0
                for _ in 0 ..< 2 {
                    let events = bank.step(1 / 30, -5) { position in
                        position == Float(first * 2) ? 240 * Float(side) : 0
                    }
                    for event in events {
                        count += 1
                        moved += event.area
                        if !(first ..< first + 5).contains(bank.column(event.x)) { wrong += 1 }
                    }
                }
                error = max(error, abs(initial - bank.area - moved))
            }
        }
        check("wind over a bare window corner starts on the remaining snow", count > 20 && wrong == 0,
              "\(wrong) misplaced of \(count)")
        check("window edge transport conserves mass", error < 0.001)

        let bank = windowBank()
        bank.h[160] = 8
        bank.u[160] = 65
        _ = bank.step(1 / 60, -5) { _ in 0 }
        let held = bank.area - bank.h.reduce(0, +) * 2
        bank.awake = 0
        bank.h[40] = 5
        bank.crust[40] = 1
        let events = bank.step(1 / 60, -5) { $0 == 80 ? 200 : 0 }
        check("a frozen patch cannot release a window's pending side slide", held > 2.4 && events.isEmpty)
    }

    private static func checkWindowSurface() {
        let scene = Run().s
        let bank = windowBank()
        let ledge = scene.shelf(bank)
        let gust = Spill(x: 6, area: 4, vel: [-42, 10], blown: true)
        var attached = true
        for depth: Float in [2, 9, 25] {
            bank.h = Array(repeating: depth, count: bank.h.count)
            for column in [3, 157] {
                let position = ledge.x(column)
                // The 18 pt glass drops 4.584 pt at 6 pt in from its end.
                let surface = ledge.o.y + 4.58359 - depth * 0.74738
                var packet = gust
                packet.x = Float(column * 2)
                scene.dust.removeAll()
                scene.spill(packet, ledge)
                let near = scene.dust.allSatisfy { abs($0.p.x - position) < 0.6 && abs($0.p.y - surface) < 0.6 }
                attached = attached && !scene.dust.isEmpty && near
                    && abs((ledge.top(position)?.y ?? -999) - surface) < 0.5
            }
        }
        check("window powder and collisions use the rounded surface", attached)
        scene.dust.removeAll()
        bank.open[3] = false
        scene.spill(gust, ledge)
        check("an obscured window corner emits no visible grains", scene.dust.isEmpty)
        check("the flat part of the window keeps its original height", ledge.top(200)?.y == ledge.o.y - 25)
    }

    private static func checkFirstFrame() {
        let input = Pretend()
        input.windows = [Win(id: 101, rect: windowBank().rect, layer: 0)]
        input.sky = Climate(T: -5, R: 0, clear: 0)
        let scene = Scene(input, width: 500, height: 320, scale: 2)
        defer { scene.close() }
        scene.falling = false
        scene.flakes.removeAll()
        scene.step(1 / 60, 1000)
        guard let bank = scene.banks[101] else {
            check("window exists in the edge fixture", false)
            return
        }
        bank.h = Array(repeating: 8, count: bank.h.count)
        let shelf = scene.shelf(bank)
        var count = 0, misses = 0
        for frame in 1 ... 30 {
            scene.dust.removeAll()
            scene.air.push([354, 48], [180, 0], radius: 52, 1)
            scene.step(1 / 60, 1000 + Double(frame) / 60)
            for grain in scene.dust where grain.area > 0 {
                count += 1
                if abs(grain.p.y - (shelf.top(grain.p.x)?.y ?? -999)) > 0.5 { misses += 1 }
            }
        }
        check("new powder touches the window on its first frame", count > 0 && misses == 0)
    }

    private static func checkSleep() {
        let bank = windowBank()
        bank.h = Array(repeating: 18, count: bank.h.count)
        bank.u[160] = 370
        bank.jolt = 0.8
        let mass = bank.area
        bank.level()
        bank.sleep(fallen: 0, thaw: 0)
        let spills = bank.step(1 / 60, -5) { _ in 0 }
        check("an old slide cannot propel snow after sleep",
              spills.isEmpty && bank.jolt == 0 && abs(bank.area - mass) < 0.01)
    }

    private static func checkHangingSnow() {
        var pieces = 0, misplaced = 0
        for _ in 0 ..< 40 {
            let bank = windowBank()
            for index in 30 ... 50 {
                bank.h[index] = 9
                bank.sink[index] = 3
            }
            bank.slides = [Slide(at: 65, left: 47, right: 40, deep: 5, time: 1, age: 3)]
            var events: [Spill] = []
            bank.slide(1 / 30, &events)
            for event in events where event.lip {
                pieces += 1
                if !(28 ... 52).contains(bank.column(event.x)) { misplaced += 1 }
            }
        }
        check("the end of a front slide cannot shed from a dry gap", pieces > 0 && misplaced == 0,
              "\(misplaced) misplaced of \(pieces)")
    }
}
