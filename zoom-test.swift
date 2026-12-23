import Foundation
import CoreGraphics
import AppKit

guard CGPreflightPostEventAccess() else {
    print("Event posting permission denied.")
    _ = CGRequestPostEventAccess()
    exit(1)
}

print("Event posting authorized")

enum ZoomPhase: Int64 {
    case began = 1
    case changed = 2
    case ended = 4
}

func postZoom(
    magnification: Double,
    phase: ZoomPhase,
    location: CGPoint
) {
    guard let event = CGEvent(source: nil) else {
        return
    }

    event.type = CGEventType(rawValue: 29)!
    event.location = location

    event.setIntegerValueField(
        CGEventField(rawValue: 110)!,
        value: 8
    )

    event.setIntegerValueField(
        CGEventField(rawValue: 132)!,
        value: phase.rawValue
    )

    event.setDoubleValueField(
        CGEventField(rawValue: 113)!,
        value: magnification
    )

    if let nsEvent = NSEvent(cgEvent: event) {
        print("Event type: \(nsEvent.type.rawValue)")

        if nsEvent.type == .magnify {
            print("Phase: \(nsEvent.phase.rawValue)")
            print("Magnification: \(nsEvent.magnification)")
        }
    } else {
        print("Could not interpret gesture event")
    }

    event.post(tap: .cgSessionEventTap)
}

print("Switch to Safari or Preview within 4 seconds")

Thread.sleep(forTimeInterval: 8)

guard let location = CGEvent(source: nil)?.location else {
    fatalError("Could not retrieve cursor location")
}
let app

postZoom(magnification: 0, phase: .began, location: location)

for _ in 0..<40 {
    postZoom(
        magnification: 0.01,
        phase: .changed,
        location: location
    )

    Thread.sleep(forTimeInterval: 0.05)
}

postZoom(magnification: 0, phase: .ended, location: location)