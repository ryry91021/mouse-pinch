import SwiftUI
import AppKit
import CoreGraphics

final class MousePinchDelegate: NSObject,
                                NSApplicationDelegate,
                                ObservableObject {

    private var listener: MultitouchListener?
    let mouseMonitor = MouseMonitor()

    @Published private(set) var started = false


    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        NSApp.setActivationPolicy(.accessory)

        GestureSettings.registerDefaults()

        if !CGPreflightPostEventAccess() {
            _ = CGRequestPostEventAccess()
        }

        mouseMonitor.onRefresh = { [weak self] status in
            guard let status = status else {
                return
            }

            if status.isConnected {
                self?.startGestures()
            } else {
                self?.stopGestures()
            }
        }

        mouseMonitor.start()
    }

    func startGestures() {
        guard CGPreflightPostEventAccess() else {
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
        mouseMonitor.stop()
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
                
                MouseStatusView(monitor: appDelegate.mouseMonitor)

                Divider()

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

struct MouseStatusView: View {

    @ObservedObject var monitor: MouseMonitor

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(
                    monitor.status?.isConnected == true
                        ? Color.green
                        : Color.gray
                )
                .frame(width: 8, height: 8)

            Text(
                monitor.status?.isConnected == true
                    ? "Magic Mouse connected"
                    : monitor.status == nil
                        ? "Checking connection"
                        : "Magic Mouse disconnected"
            )
            .font(.caption)

            Spacer()

            if let battery = monitor.status?.batteryPercentage {
                Image(systemName: batterySymbol(for: battery))
                    .foregroundStyle(battery <= 20 ? Color.red : Color.primary)

                Text("\(battery)%")
                    .monospacedDigit()
            }
        }
    }
    private func batterySymbol(for percentage: Int) -> String {
        switch percentage {
        case 0...12:
            return "battery.0percent"
        case 13...37:
            return "battery.25percent"
        case 38...62:
            return "battery.50percent"
        case 63...87:
            return "battery.75percent"
        default:
            return "battery.100percent"
        }
    }
}