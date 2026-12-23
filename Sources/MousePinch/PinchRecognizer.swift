import Foundation
import CoreGraphics

final class PinchRecognizer {
    private var previousDistance: Double?
    private var initialDistance: Double?
    private var fingerIDs: Set<Int32> = []
    private var location: CGPoint?

    private let activationThreshold = 0.03
    private let sensitivity = 1.5

    func update(_ contacts: [TouchContact]) {
        guard contacts.count == 2 else {
            reset()
            return
        }

        let first = contacts[0]
        let second = contacts[1]

        let distance = hypot(
            second.x - first.x,
            second.y - first.y
        )

        guard distance.isFinite, distance > 0.001 else {
            reset()
            return
        }

        let ids: Set<Int32> = [first.id, second.id]

        if ids != fingerIDs {
            reset()

            fingerIDs = ids
            initialDistance = distance
            previousDistance = distance

            return
        }

        guard let initial = initialDistance,
              let previous = previousDistance else {
            return
        }

        if location == nil {
            let movement = abs(distance / initial - 1)

            guard movement >= activationThreshold else {
                return
            }

            guard let cursor = CGEvent(source: nil)?.location else {
                return
            }

            location = cursor

            postZoom(
                magnification: 0,
                phase: .began,
                location: cursor
            )

            previousDistance = distance

            return
        }

        if let location = location {
            let magnification =
                (distance / previous - 1) * sensitivity

            postZoom(
                magnification: magnification,
                phase: .changed,
                location: location
            )
        }

        previousDistance = distance
    }

    private func reset() {
        if let location = location {
            postZoom(
                magnification: 0,
                phase: .ended,
                location: location
            )
        }

        location = nil
        initialDistance = nil
        previousDistance = nil
        fingerIDs.removeAll()
    }

    
}