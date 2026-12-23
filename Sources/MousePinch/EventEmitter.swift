import CoreGraphics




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

    event.post(tap: .cgSessionEventTap)
}

func postMiddleClick() {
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