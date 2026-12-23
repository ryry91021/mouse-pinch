import Foundation

// Initialize gesture recognition engines
let pinchRecognizer = PinchRecognizer()
let doubleTapRecognizer = DoubleTapRecognizer()

// Callback invoked by MultitouchSupport when a touch frame is received
let onTouch: TouchCallback = {
    device, touches, count, timestamp, frame in

    var contacts: [TouchContact] = []

    // Unwrap the raw pointer containing the touch records
    if let touches = touches, count > 0 {

        // Iterate through each contact in the frame
        for index in 0..<count {

            // Each contact occupies 96 bytes in the reverse-engineered structure
            let contact = touches.advanced(by: index * 96)

            // Read individual fields from their corresponding memory offsets
            let id = contact.load(fromByteOffset: 16, as: Int32.self)
            let state = contact.load(fromByteOffset: 20, as: Int32.self)
            let x = contact.load(fromByteOffset: 32, as: Float.self)
            let y = contact.load(fromByteOffset: 36, as: Float.self)

            // States 3 and 4 represent active touches
            if state == 3 || state == 4 {
                contacts.append(
                    TouchContact(
                        id: id,
                        x: Double(x),
                        y: Double(y)
                    )
                )
            }
        }
    }

    let defaults = UserDefaults.standard

    let sensitivity = defaults.double(
        forKey: GestureSettings.sensitivity
    )

    if defaults.bool(forKey: GestureSettings.pinchEnabled) {
        pinchRecognizer.update(
            contacts,
            sensitivity: sensitivity
        )
    } else {
        pinchRecognizer.update(
            [],
            sensitivity: sensitivity
        )
    }

    if defaults.bool(forKey: GestureSettings.doubleTapEnabled) {
        doubleTapRecognizer.update(
            contacts,
            timestamp: timestamp
        )
    } else {
        doubleTapRecognizer.reset()
    }
}