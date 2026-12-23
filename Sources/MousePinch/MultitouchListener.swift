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

    private let frameworkHandle: UnsafeMutableRawPointer
    private var deviceList: CFArray?

    init() {
        let path = "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport"

        guard let handle = dlopen(path, RTLD_NOW) else {
            fatalError("Framework could not be loaded")
        }

        frameworkHandle = handle

        print("Framework loaded")
    }

    private func resolve<T>(
        _ name: String,
        type: T.Type
    ) -> T {
        guard let symbol = dlsym(frameworkHandle, name) else {
            fatalError("Could not resolve \(name)")
        }

        return unsafeBitCast(symbol, to: type)
    }

    func start(callback: TouchCallback) {
        guard deviceList == nil else {
            return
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

        let startDevice = resolve(
            "MTDeviceStart",
            type: StartDevice.self
        )

        guard let rawList = createDeviceList() else {
            fatalError("Could not enumerate devices")
        }

        let devices = Unmanaged<CFArray>
            .fromOpaque(rawList)
            .takeRetainedValue()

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

            if status == 0 && familyID == 112 {
                registerCallback(device, callback)

                let startStatus = startDevice(device, 0)

                print("Magic Mouse start status: \(startStatus)")
            }
        }
    }
}