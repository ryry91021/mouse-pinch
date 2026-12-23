import SwiftUI
import AppKit
import CoreGraphics

final class MousePinchDelegate: NSObject,
                                NSApplicationDelegate,
                                ObservableObject {

    private var listener: MultitouchListener?

    @Published private(set) var started = false


    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        NSApp.setActivationPolicy(.accessory)

        GestureSettings.registerDefaults()
        startGestures()
    }

    func startGestures() {
        guard !started else {
            return
        }

        guard CGPreflightPostEventAccess() else {
            _ = CGRequestPostEventAccess()
            return
        }

        let listener = self.listener ?? MultitouchListener()

        self.listener = listener

        started = listener.start(callback: onTouch)
    }
        func stopGestures() {
        guard let listener = listener else {
            return
        }

        if listener.stop() {
            started = false
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopGestures()
    }
}

@main
struct MousePinchApp: App {

    @NSApplicationDelegateAdaptor(MousePinchDelegate.self)
    private var appDelegate: MousePinchDelegate

    @AppStorage(GestureSettings.pinchEnabled)
    private var pinchEnabled = true

    @AppStorage(GestureSettings.doubleTapEnabled)
    private var doubleTapEnabled = true

    @AppStorage(GestureSettings.sensitivity)
    private var sensitivity = 1.5

    var body: some Scene {
        MenuBarExtra(
            "MousePinch",
            systemImage: "computermouse"
        ) {
            VStack(alignment: .leading, spacing: 12) {

                Text("MousePinch")
                    .font(.headline)

                Toggle(
                    "Pinch-to-zoom",
                    isOn: $pinchEnabled
                )

                HStack {
                    Text("Sensitivity")
                    Spacer()
                    Text("\(sensitivity, specifier: "%.1f")×")
                }

                Slider(
                    value: $sensitivity,
                    in: 0.5...3.0,
                    step: 0.1
                )
                .disabled(!pinchEnabled)

                Divider()

                Toggle(
                    "Double-tap middle-click",
                    isOn: $doubleTapEnabled
                )

                Divider()

                if appDelegate.started {
                    Button("Pause MousePinch") {
                        appDelegate.stopGestures()
                    }
                } else {
                    Button("Start MousePinch") {
                        appDelegate.startGestures()
                    }
                }

                Button("Quit MousePinch") {
                    NSApp.terminate(nil)
                }
            }
            .padding(16)
            .frame(width: 270)
        }
        .menuBarExtraStyle(.window)
    }
}