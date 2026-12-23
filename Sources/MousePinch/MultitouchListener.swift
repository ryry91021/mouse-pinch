import Foundation
import Darwin
import CoreFoundation

typealias TouchCallback = @convention(c) (
    UnsafeRawPointer?,
    UnsafeRawPointer?,
    Int,
    Double,
    Int
) -> Void

final class MultitouchListener {

    // Native C function signatures
    private typealias CreateDeviceList = @convention(c) () -> UnsafeRawPointer?

    private typealias GetFamilyID = @convention(c) (
        UnsafeRawPointer,
        UnsafeMutablePointer<Int32>
    ) -> Int32

    private typealias RegisterCallback = @convention(c) (
        UnsafeRawPointer,
        TouchCallback
    ) -> Void

    private typealias StartDevice = @convention(c) (
        UnsafeRawPointer,
        Int32
    ) -> Int32

    private typealias StopDevice = @convention(c) (
        UnsafeRawPointer
    ) -> Int32

    // Framework and device lifecycle state
    private let frameworkHandle: UnsafeMutableRawPointer
    private var deviceList: CFArray?
    private var activeDevice: UnsafeRawPointer?
    private var activeCallback: TouchCallback?

    init() {
        let path = "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport"

        // Load the private framework dynamically
        guard let handle = dlopen(path, RTLD_NOW) else {
            fatalError("Framework could not be loaded")
        }

        frameworkHandle = handle

        print("Framework loaded")
    }

    // Resolve a native symbol and reinterpret it as a callable function
    private func resolve<T>(
        _ name: String,
        type: T.Type
    ) -> T {
        guard let symbol = dlsym(frameworkHandle, name) else {
            fatalError("Could not resolve \(name)")
        }

        return unsafeBitCast(symbol, to: type)
    }

    // Discover and start the Magic Mouse listener
    func start(callback: TouchCallback) -> Bool {

        // Prevent duplicate callback registration
        if activeDevice != nil {
            return true
        }

        let createDeviceList = resolve(
            "MTDeviceCreateList",
            type: CreateDeviceList.self
        )

        let getFamilyID = resolve(
            "MTDeviceGetFamilyID",
            type: GetFamilyID.self
        )

        let registerCallback = resolve(
            "MTRegisterContactFrameCallback",
            type: RegisterCallback.self
        )

        let unregisterCallback = resolve(
            "MTUnregisterContactFrameCallback",
            type: RegisterCallback.self
        )

        let startDevice = resolve(
            "MTDeviceStart",
            type: StartDevice.self
        )

        guard let rawList = createDeviceList() else {
            print("Could not enumerate devices")
            return false
        }

        // Transfer ownership of the retained Core Foundation array to ARC
        let devices = Unmanaged<CFArray>
            .fromOpaque(rawList)
            .takeRetainedValue()

        // Keep device references alive throughout the listener lifecycle
        deviceList = devices

        let count = CFArrayGetCount(devices)

        print("Multitouch devices found: \(count)")

        for index in 0..<count {
            guard let device = CFArrayGetValueAtIndex(
                devices, index
            ) else {
                continue
            }

            var familyID: Int32 = -1

            let status = getFamilyID(device, &familyID)

            print("Device \(index): family=\(familyID), status=\(status)")

            // Only register callbacks for the recognized Magic Mouse family
            if status == 0 && familyID == 112 {
                registerCallback(device, callback)

                let startStatus = startDevice(device, 0)

                print("Magic Mouse start status: \(startStatus)")

                if startStatus == 0 {

                    // Retain the active device and callback for shutdown
                    activeDevice = device
                    activeCallback = callback

                    return true
                }

                // Remove the callback if device startup failed
                unregisterCallback(device, callback)
            }
        }

        // No compatible device was successfully started
        deviceList = nil

        print("No compatible Magic Mouse found or started")

        return false
    }

    // Stop receiving touch frames and release device references
    func stop() -> Bool {
        guard let device = activeDevice,
              let callback = activeCallback else {
            return true
        }

        let stopDevice = resolve(
            "MTDeviceStop",
            type: StopDevice.self
        )

        let unregisterCallback = resolve(
            "MTUnregisterContactFrameCallback",
            type: RegisterCallback.self
        )

        let status = stopDevice(device)

        // Preserve device references if stopping failed
        guard status == 0 else {
            print("Device stop failed: \(status)")
            return false
        }

        // Unregister the previously registered callback
        unregisterCallback(device, callback)

        // Clear listener state and release the retained device list
        activeDevice = nil
        activeCallback = nil
        deviceList = nil

        print("Magic Mouse listener stopped")

        return true
    }
}