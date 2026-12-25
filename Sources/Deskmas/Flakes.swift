// Falling snow.
import QuartzCore
import simd

struct Flake {
    var p = V2(), v = V2(), near: Float = 1, size: Float = 1, blur: Float = 0, fall: Float = 40, tau: Float = 0.2
    var phase: Float = 0, beat: Float = 1, amp: Float = 8, turn: Float = 0, spin: Float = 0, tilt: Float = 0, alpha: Float = 1, tile = -1, flip: Float = 1, lands = false, ice = false
}
struct Rest { var bank: Int, x: Float, spot: Spot, age: Float = 0 }

extension Scene {
    /// A flake at a real distance: many far ones, few near ones, all of the same few millimetres; near means big, fast and out of focus.
    func spawn(_ anywhere: Bool) -> Flake {
        var g = Flake(); g.p = [rnd(-60, W + 60), anywhere ? rnd(-20, H) : rnd(-60, -12)]; g.phase = rnd(0, 6.28); g.turn = rnd(0, 6.28); g.tilt = rnd(0, 6.28)
        let least: Float = 0.5, far: Float = 3.3, z = (least * least + rnd(0, 1) * (far * far - least * least)).squareRoot(); g.near = 1 / z
        if sky.R < 0.03 || sky.clear > 0.3 && rnd(0, 1) < 0.5 {                              // diamond dust: tiny plates of ice that flash when they turn
            g.size = rnd(0.4, 0.95); g.fall = rnd(9, 26); g.tau = 0.05; g.amp = rnd(2, 7); g.beat = rnd(0.5, 1.2); g.spin = rnd(1.2, 5); g.ice = true; return g }
        let powder = rnd(0, 1) < 0.6 * Bank.fine                                                    // single crystals between the clumps: small, slow, carried by every breath of air
        let mm = powder ? rnd(0.5, 1.25) : sizes.draw(), D = pow(mm / 2, 0.16)                                                   // Locatelli & Hobbs 1974: clumps fall faster with size to the power 0.16
        g.size = max(0.6, mm * 1.2 * g.near); g.fall = 108 * D * g.near * rnd(0.82, 1.18) * (powder ? 0.8 : 1); g.tau = 0.10 + 0.07 * mm; g.amp = rnd(5, powder ? 30 : 22) * g.near; g.beat = rnd(1.0, 2.1); g.spin = rnd(-2.6, 2.6)
        // The eye is focused so that everything from the windows backwards is sharp; what is nearer turns into a soft disc, with its light spread over it.
        g.blur = max(0, g.near - 0.8) * 2.9; let spread = g.size / (g.size + g.blur)
        g.alpha = min(1, 1.12 * exp(-0.2 * z * (sky.R / 1.5).squareRoot())) * pow(spread, 1.15)          // falling snow is its own haze: far flakes fade
        // Clumps are the rule. Now and then a single star or plate, mostly in light snow, where few crystals meet.
        let clump = rnd(0, 1) > 0.10 * min(2, pow(1.5 / max(0.05, sky.R), 0.5)), layer = g.blur < 0.17 * g.size ? 0 : g.blur < 0.54 * g.size ? 1 : g.blur < 1.1 * g.size ? 2 : 3
        let kind = clump ? min(18, max(0, Int((mm - 1) * 3.4) + Int.random(in: -3...5))) : Int.random(in: 19...23)       // larger flakes are made of more crystals
        g.tile = g.size + g.blur > 1 ? kind % 12 + ((kind / 12) * 4 + layer) * 12 : -1; g.flip = rnd(0, 1) < 0.5 ? -1 : 1
        g.lands = g.near > 0.32 && g.near < 1.2; return g
    }

    func fall(_ dt: Float, _ ledges: [Shelf]) {
        let n = count; if flakes.count > n { let extra = min(flakes.count - n, falling ? 2 : 100_000); if falling { flakes.removeLast(extra) } }                          // fewer in lighter snow, without a jump
        else { for _ in 0..<min(n - flakes.count, 12) { flakes.append(spawn(false)) } }
        let t = Float(now.truncatingRemainder(dividingBy: 4096)); var gone: [Int] = []
        let every = dt < 0.025 ? 2 : 1, e = dt * Float(every)                                           // forces on a flake every other frame, half of the flakes at a time; all of them move in every frame
        for i in flakes.indices {
            var g = flakes[i]; let y0 = g.p.y
            if (i + tick) % every == 0 {
                let w = air.wind(g.p) * (g.ice ? 0.5 : g.near)
                g.phase += e * 6.283 * g.beat * (0.75 + 0.5 * wave(t * 0.7 + g.turn)); let swing = g.amp * (0.6 + 0.4 * wave(g.phase * 0.31 + g.turn * 3))
                let want = w + V2(cowave(g.phase) * swing, g.fall + wave(g.phase * 2 + 0.6) * swing * 0.34), k = e / g.tau     // it slips sideways, then drops a little faster as it turns
                g.v += (want - g.v) * (k / (1 + k / 2 + k * k / 12)) }
            g.p += g.v * dt; g.tilt += dt * g.spin * (0.6 + 0.5 * cowave(g.phase)); g.turn += dt * g.spin * 0.12
            var done = g.p.y > H + 14 + g.size
            if g.lands, g.p.x >= 0, g.p.x <= W {
                for ledge in ledges where g.p.y > ledge.o.y - 60 {
                    // A flake can still be above the rounded glass below the flat ledge.
                    let bottom = ledge.o.y + max(2, ledge.d.radius)
                    guard y0 < bottom, let hit = ledge.top(g.p.x), y0 <= hit.y + 1,
                          g.p.y > hit.y, g.p.y < hit.y + 40 else { continue }
                    let position = Float(hit.column) * 2
                    ledge.d.land(position, 1.15 * g.size)
                    if rests.count < 900 { rests.append(Rest(bank: ledge.d.id, x: position, spot: spot(g))) }
                    // Snow behind windows can still land on the next ledge below.
                    done = ledge.d.id == Bank.dock || pref.inFront
                    break
                }
            }
            if done { if falling { g = spawn(false) } else { gone.append(i) } }
            if g.p.x < -80 { g.p.x += W + 150 } else if g.p.x > W + 80 { g.p.x -= W + 150 }
            flakes[i] = g
        }
        for i in gone.reversed() { flakes.swapAt(i, flakes.count - 1); flakes.removeLast() }
        // Time running faster: what cannot be shown flake by flake is spread evenly.
        // The same for people who asked for less motion: their snow comes without flakes. Snow that is piled up on demand stops where the bank can still carry it.
        // A slide takes as long as ever, however fast the weather runs: where a spot is already too heavy, no more comes until it has let go.
        if hurry > 1 || calmed, falling, sky.R > 0.03 { for l in ledges where mine(l.d) { if Scene.piling, l.d.load > 0.6 { continue }; let v = (hurry - (calmed ? 0 : 1)) * sky.R * 0.0083 * l.w * dt / 2; let hold = l.d.hold(sky.T), most: Float = Scene.piling ? 0.85 : 1.2; for _ in 0..<Int(v + rnd(0, 1)) { let x = rnd(0, Float(l.d.h.count) * 2), c = l.d.column(x); if [-4, 0, 4].contains(where: { l.d.strain(max(0, min(l.d.h.count - 1, c + $0)), hold) > most }) { continue }; l.d.land(x, 2) } } }
        for i in rests.indices { rests[i].age += dt }; rests.removeAll { $0.age > 1.6 || banks[$0.bank] == nil }
    }

    func spot(_ g: Flake) -> Spot {
        let c = abs(cowave(g.tilt)), c3 = c * c * c, R = g.size + g.blur; var s = Spot(p: g.p, e: g.v * 0.5 / 60 * 0.9, alpha: g.alpha)
        s.tone = 1 - 0.62 * max(0, min(1, (light(g.p) - 0.62) / 0.26))
        if g.ice { s.half = [g.size, g.size]; s.alpha = 0.16 + 0.84 * c3 * c3 * c3 * c3 * c * c; s.soft = 0.15; return s }
        if g.tile < 0 { s.half = [g.size, g.size * (0.5 + 0.5 * c)]; s.angle = g.turn; s.alpha *= 0.72 + 0.28 * c3; return s }
        let r = R / 0.72 * 1.18; s.tile = Float(g.tile)
        if g.tile % 12 + (g.tile / 48) * 12 >= 19 { s.half = [r, r * (0.25 + 0.75 * c)]; s.angle = g.turn; s.alpha *= 0.55 + 0.45 * c3 * c3 }        // a flat star flashes when it faces us
        else { s.half = [r * g.flip * (0.84 + 0.16 * wave(g.tilt)), r]; s.angle = 0.45 * wave(g.turn * 2) + 0.12 * cowave(g.phase) }                         // a clump keeps its broad side down and rocks
        return s
    }
    func drawFlakes() -> [Spot] { flakes.map(spot) }
}
