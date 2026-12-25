// The bank stays in its own material coordinates. The sampled Dock supplies
// only the support. Once snow is free, ordinary Lump / Dust takes over.
import Foundation
import simd

struct DockContact {
    struct Break {
        var depth: Float = 0
        var velocity = V2.zero
        var offset: Float = 0
    }

    private struct Point {
        var support: Float = 0, position: Float = 0, crest: Float = 0
        var rising: Float = 0, falling: Float = 0
        var yielded = false
    }

    private var points: [Point] = []
    private var sampled = 0.0
    private(set) var moving = false

    mutating func align(_ ledge: Shelf, _ now: Double) {
        sampled = now
        moving = false
        points = ledge.d.h.indices.map { column in
            let position = ledge.x(column), contact = ledge.contactAt(position)
            ledge.d.base[column] = contact.height
            return Point(support: contact.height, position: position, crest: contact.crest)
        }
    }

    mutating func update(_ ledge: Shelf, changed: Bool, now: Double, dt interval: Float) -> [Break]? {
        let bank = ledge.d, count = bank.h.count
        guard points.count == count else { align(ledge, now); return nil }
        // Accessibility may return the same answer twice. Do not turn a held
        // frame into a false stop, or a stale frame into a large acceleration.
        let elapsed = Float(now - sampled)
        let sample = changed || elapsed >= 0.038
        let step = max(1.0 / 120, max(interval, elapsed))
        var first = count, last = -1, change: Float = 0
        var detached: [Break]?
        moving = false
        for column in points.indices {
            let position = ledge.x(column)
            var point = points[column]
            let touch = ledge.contactAt(position)
            let ground = touch.height
            let was = bank.base[column]
            // The supported part follows the actual contour. Unattached snow
            // must become a lump or dust, never a second floating heightfield.
            bank.base[column] = ground
            let rise = bank.base[column] - was
            if abs(rise) > 0.001 { first = min(first, column); last = column }
            let bend = abs(rise - change)
            if column > 0, bend > 0.001 {
                // Differential movement weakens a seam, not an entire tile.
                let decay = exp(-0.42 * bend)
                bank.bond[column] *= decay; bank.bond[column - 1] *= decay
            }
            change = rise
            if sample {
                if let piece = Self.adjust(&point, shelf: ledge, index: column, touch: touch, step: step) {
                    if detached == nil { detached = Array(repeating: Break(), count: count) }
                    detached?[column] = piece
                }
            }
            if point.rising > 0 { moving = true }
            points[column] = point
        }
        if changed { sampled = now }
        if first <= last { bank.stir(first, last) }
        return detached
    }

    private static func adjust(
        _ point: inout Point, shelf ledge: Shelf, index column: Int,
        touch: Shelf.Contact, step: Float
    ) -> Break? {
        let bank = ledge.d, position = ledge.x(column), ground = touch.height
        var result: Break?
        // A column crossing a near-vertical side is not a piston:
        // only the crest's real translation can supply vertical energy.
        let lift = ground - point.support, crest = touch.crest - point.crest
        let normalTravel = lift > 0 ? min(lift, max(0, crest)) : max(lift, min(0, crest))
        let speed: Float = step < 0.09 && touch.crest > 0 ? normalTravel / step : 0
        let prior = point.rising
        if ground > 0, speed > 0, step < 0.09, bank.h[column] > 0.15, bank.open[column] {
            // Pass the lateral impulse to the existing bank flow. This
            // is motion relative to the spreading material grid.
            let side = -touch.slope / (1 + touch.slope * touch.slope)
            let grip = 1 + bank.bond[column] * bank.den[column] / Bank.fresh + bank.crust[column]
            let outward = side * speed * ledge.thicknessScale(column) / grip
            if abs(outward) > abs(bank.u[column]) { bank.u[column] = outward }
        }
        let slowing = prior - max(0, speed)
        if !point.yielded, bank.open[column], bank.h[column] > 0.15, point.support > 0, step < 0.09 {
            let slope = touch.slope
            let normal = V2(-slope, -1) / sqrt(1 + slope * slope)
            let lateral = (position - point.position) / step
            let strength = bank.bond[column] * pow(bank.den[column] / Bank.fresh, 1.73)
            let hold = 1.3 + 2.9 * strength + 4 * bank.crust[column] + 2 * bank.wet
            let patch = 1 + 0.38 * Float(noise(Double(column) / 3.5, 47)) + 0.13 * Float(noise(
                Double(column),
                99
            ))
            var energy: Float = 0, velocity = V2.zero
            if prior > 0, slowing > gravity * step {
                // Remaining normal kinetic head on deceleration.
                let speedN = max(0, dot(V2(lateral * 0.5, -prior), normal))
                let excess = speedN * speedN / (2 * gravity) - hold * patch
                if excess > 0 {
                    energy = excess * sqrt(1 - gravity * step / slowing)
                    velocity = normal * sqrt(2 * gravity * excess) + V2(lateral * 0.4, 0)
                }
            } else if speed < 0, ground < point.support {
                // On abrupt withdrawal only a freshly unsupported piece
                // free-falls. Its launch point stays at the old height.
                let loss = max(0, min(-speed, point.falling - speed - gravity * step))
                energy = max(0, loss * loss / (2 * gravity) - hold * patch)
                velocity = V2(lateral * 0.26, -point.falling)
            }
            let ratio = energy / (energy + bank.h[column] + hold)
            let depth = bank.h[column] * min(1, ratio / patch)
            if depth > 0.4 {
                let offset = max(0, point.support - ground)
                result = Break(depth: depth, velocity: velocity, offset: offset)
                point.yielded = true
            }
        }
        if ground <= 0 { point.yielded = false }
        point.falling = min(0, speed)
        point.rising = max(0, speed)
        point.support = ground; point.position = position; point.crest = touch.crest

        return result
    }
}

extension Shelf {
    struct Contact { let height, crest, slope: Float }

    /// Caps are in display coordinates, already translated by Scene.shelf.
    func contactAt(_ position: Float) -> Contact {
        for cap in caps where Double(position) > cap.from && Double(position) < cap.to {
            let edge = min(Double(position) - cap.from, cap.to - Double(position))
            let inset = max(0, cap.round - edge)
            let vertical = sqrt(max(0, cap.round * cap.round - inset * inset))
            let sign = Double(position) < (cap.from + cap.to) * 0.5 ? 1.0 : -1.0
            return Contact(height: max(0, Float(cap.up - cap.round + vertical)), crest: Float(cap.up),
                           slope: Float(sign * inset / max(1, vertical)))
        }
        return Contact(height: 0, crest: 0, slope: 0)
    }
}
