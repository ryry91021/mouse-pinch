import Foundation

enum GestureSettings {
    static let pinchEnabled = "pinchEnabled"
    static let doubleTapEnabled = "doubleTapEnabled"
    static let sensitivity = "zoomSensitivity"

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            pinchEnabled: true,
            doubleTapEnabled: true,
            sensitivity: 1.5
        ])
    }
}