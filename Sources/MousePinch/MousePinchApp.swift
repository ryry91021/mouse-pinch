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

        let listener = MultitouchListener()

        self.listener = listener

        listener.start(callback: onTouch)

        started = true
    }
}

@main
struct MousePinchApp: App {

    @NSApplicationDelegateAdaptor(MousePinchDelegate.self)
    private var appDelegate: MousePinchDelegate

    var body: some Scene {
        MenuBarExtra(
            "MousePinch",
            systemImage: "computermouse"
        ) {
            if appDelegate.started {
                Text("Gesture listener initialized")
            } else {
                Button("Authorize and Start") {
                    appDelegate.startGestures()
                }
            }

            Divider()

            Button("Quit MousePinch") {
                NSApp.terminate(nil)
            }
        }
    }
}