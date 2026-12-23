import Foundation
import CoreGraphics

final class DoubleTapRecognizer {
    private var currentTap: (
        start: Double,
        origin: TouchContact
    )?

    private var previousTap: (
        end: Double,
        origin: TouchContact
    )?

    private var ignoreUntilRelease = false

    private let maxDuration = 0.18
    private let maxInterval = 0.30
    private let maxMovement = 0.035
    private let maxSeparation = 0.12

    private let enableMiddleClick = true

    private func physicalClickDetected(duration: Double) -> Bool {
        let leftClick = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: .leftMouseDown
        )

        let rightClick = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: .rightMouseDown
        )

        let elapsed = min(leftClick, rightClick)

        return elapsed <= duration + 0.05
    }

    func update(_ contacts: [TouchContact], timestamp: Double) {

        // Ignore all multi-finger gestures.
        if contacts.count > 1 {
            cancel()
            return
        }

        if ignoreUntilRelease {
            if contacts.isEmpty {
                ignoreUntilRelease = false
            }
            return
        }

        // A finger is currently touching the mouse.
        if let contact = contacts.first {
            if let tap = currentTap {
                let movement = hypot(
                    contact.x - tap.origin.x,
                    contact.y - tap.origin.y
                )

                let duration = timestamp - tap.start

                if contact.id != tap.origin.id ||
                   movement > maxMovement ||
                   duration > maxDuration {
                    cancel()
                }
            } else {
                currentTap = (timestamp, contact)
            }

            return
        }

        // The finger has been lifted.
        guard let tap = currentTap else {
            return
        }

        currentTap = nil

        let duration = timestamp - tap.start

        guard duration >= 0, duration <= maxDuration else {
            previousTap = nil
            return
        }

        if physicalClickDetected(duration: duration) {
            previousTap = nil
            print("Physical click ignored")
            return
        }

        if let previous = previousTap {
            let interval = tap.start - previous.end

            let separation = hypot(
                tap.origin.x - previous.origin.x,
                tap.origin.y - previous.origin.y
            )

            if interval >= 0 &&
               interval <= maxInterval &&
               separation <= maxSeparation {

                print("DOUBLE TAP DETECTED")
                if enableMiddleClick {
                    postMiddleClick()
                }
                previousTap = nil
                return
            }
        }

        previousTap = (timestamp, tap.origin)

        print("Single tap detected")
    }

    private func postMiddleClick() {
        guard let location = CGEvent(source: nil)?.location else {
            return
        }

        guard let down = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseDown,
            mouseCursorPosition: location,
            mouseButton: .center
        ),
        let up = CGEvent(
            mouseEventSource: nil,
            mouseType: .otherMouseUp,
            mouseCursorPosition: location,
            mouseButton: .center
        ) else {
            return
        }

        down.post(tap: .cgSessionEventTap)
        up.post(tap: .cgSessionEventTap)
    }

    private func cancel() {
        currentTap = nil
        previousTap = nil
        ignoreUntilRelease = true
    }
}