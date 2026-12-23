import Foundation
import IOKit
import Combine

struct MouseStatus: Equatable {
    let isConnected: Bool
    let batteryPercentage: Int?
}

final class MouseMonitor: ObservableObject {

    @Published private(set) var status: MouseStatus?

    private var timer: Timer?
    var onRefresh: ((MouseStatus?) -> Void)?

    private let appleVendorID = 0x004C

    private let supportedProducts: Set<Int> = [
        0x030D, // Original Magic Mouse
        0x0269, // Magic Mouse 2 (Lightning)
        0x0323  // Magic Mouse 2 (USB-C)
    ]

    func start() {
        guard timer == nil else {
            return
        }

        refresh()

        let timer = Timer(
            timeInterval: 2.0,
            repeats: true
        ) { [weak self] _ in
            self?.refresh()
        }

        self.timer = timer

        RunLoop.main.add(timer, forMode: .common)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func refresh() {
        let newStatus = readStatus()

        if status != newStatus {
            status = newStatus
        }

        onRefresh?(newStatus)
    }

    private func readStatus() -> MouseStatus? {
        guard let matching = IOServiceMatching(
            "AppleDeviceManagementHIDEventService"
        ) else {
            return nil
        }

        var iterator: io_iterator_t = 0

        let result = IOServiceGetMatchingServices(
            kIOMainPortDefault,
            matching,
            &iterator
        )

        guard result == KERN_SUCCESS else {
            return nil
        }

        defer {
            IOObjectRelease(iterator)
        }

        while true {
            let device = IOIteratorNext(iterator)

            guard device != 0 else {
                break
            }

            defer {
                IOObjectRelease(device)
            }

            let vendorID = property(
                "VendorID", from: device
            ) as? NSNumber

            let productID = property(
                "ProductID", from: device
            ) as? NSNumber

            guard let vendorID = vendorID?.intValue,
                  let productID = productID?.intValue,
                  vendorID == appleVendorID,
                  supportedProducts.contains(productID) else {
                continue
            }

            let battery = property(
                "BatteryPercent", from: device
            ) as? NSNumber

            let percentage = battery?.intValue

            return MouseStatus(
                isConnected: true,
                batteryPercentage: percentage.flatMap {
                    (0...100).contains($0) ? $0 : nil
                }
            )
        }

        return MouseStatus(
            isConnected: false,
            batteryPercentage: nil
        )
    }

    private func property(
        _ key: String,
        from device: io_registry_entry_t
    ) -> Any? {
        IORegistryEntryCreateCFProperty(
            device,
            key as CFString,
            kCFAllocatorDefault,
            0
        )?.takeRetainedValue()
    }

    deinit {
        timer?.invalidate()
    }
}