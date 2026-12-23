import Foundation //Standard utils
import Darwin //macos system api low level C functions (dlopen and dlsym from dlfcn.h)
import CoreFoundation

import CoreGraphics

guard CGPreflightPostEventAccess() else {
    print("Event posting permission denied.")
    _ = CGRequestPostEventAccess()
    exit(1)
}

print("Event posting authorized")


let path = "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport"



// RTLD now tell dynamic linker ti resoikve symbols inside. fast fail if nothing loads

guard let handle = dlopen(path, RTLD_NOW) else {
    fatalError("Framework could not be loaded")
}

print("Framework loaded") //guard let unwraps so non-optional handle is passed (pretty much if handle !=nil)

// dynamic library symbol lookup

guard let symbol = dlsym(handle, "MTDeviceCreateList") else { 
    fatalError("Function not found")
} //symbol is a rawmemory address so this tells swift how to call it

typealias CreateDeviceList = @convention(c) () -> UnsafeRawPointer? //tells swift how to call a function defined originally in C

let createDeviceList = unsafeBitCast(symbol, to: CreateDeviceList.self)
// unsafebitcast changes the dlsym function pointer to createDeviceList() in swift

guard let rawList = createDeviceList() else{
    fatalError("Could not enumerate devices")
}

let devices = Unmanaged<CFArray>.fromOpaque(rawList).takeRetainedValue()

//CFArray is apple's core foundation array type
//converts raw pointer to swift object
// takeretainedvalue transfers retained object ownership to swift automatic reference counting system

let count = CFArrayGetCount(devices)
print("Multitouch devices found: \(count)")

guard let familySymbol = dlsym(handle, "MTDeviceGetFamilyID") else {
    fatalError("Family ID function not found")
}

typealias GetFamilyID = @convention(c) (
    UnsafeRawPointer,
    UnsafeMutablePointer<Int32>
) -> Int32


let getFamilyID = unsafeBitCast(
    familySymbol,
    to: GetFamilyID.self
) //cast function pointer

typealias TouchCallback = @convention(c) (
    UnsafeRawPointer?,
    UnsafeRawPointer?,
    Int,
    Double,
    Int
) -> Void


struct TouchContact {
    let id: Int32
    let x: Double
    let y: Double
}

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

final class PinchRecognizer {
    private var previousDistance: Double?
    private var initialDistance: Double?
    private var fingerIDs: Set<Int32> = []
    private var location: CGPoint?

    private let activationThreshold = 0.03
    private let sensitivity = 1.5

    func update(_ contacts: [TouchContact]) {
        guard contacts.count == 2 else {
            reset()
            return
        }

        let first = contacts[0]
        let second = contacts[1]

        let distance = hypot(
            second.x - first.x,
            second.y - first.y
        )

        guard distance.isFinite, distance > 0.001 else {
            reset()
            return
        }

        let ids: Set<Int32> = [first.id, second.id]

        if ids != fingerIDs {
            reset()

            fingerIDs = ids
            initialDistance = distance
            previousDistance = distance

            return
        }

        guard let initial = initialDistance,
              let previous = previousDistance else {
            return
        }

        if location == nil {
            let movement = abs(distance / initial - 1)

            guard movement >= activationThreshold else {
                return
            }

            guard let cursor = CGEvent(source: nil)?.location else {
                return
            }

            location = cursor

            postZoom(
                magnification: 0,
                phase: .began,
                location: cursor
            )

            previousDistance = distance

            return
        }

        if let location = location {
            let magnification =
                (distance / previous - 1) * sensitivity

            postZoom(
                magnification: magnification,
                phase: .changed,
                location: location
            )
        }

        previousDistance = distance
    }

    private func reset() {
        if let location = location {
            postZoom(
                magnification: 0,
                phase: .ended,
                location: location
            )
        }

        location = nil
        initialDistance = nil
        previousDistance = nil
        fingerIDs.removeAll()
    }

    
}


let pinchRecognizer = PinchRecognizer()
let doubleTapRecognizer = DoubleTapRecognizer()

let onTouch: TouchCallback = {
    device, touches, count, timestamp, frame in

    var contacts: [TouchContact] = []

    if let touches = touches, count > 0 {
        for index in 0..<count {
            let contact = touches.advanced(by: index * 96)

            let id = contact.load(fromByteOffset: 16, as: Int32.self)
            let state = contact.load(fromByteOffset: 20, as: Int32.self)
            let x = contact.load(fromByteOffset: 32, as: Float.self)
            let y = contact.load(fromByteOffset: 36, as: Float.self)

            if state == 3 || state == 4 {
                contacts.append(
                    TouchContact(id: id, x: Double(x), y: Double(y))
                )
            }
        }
    }

    pinchRecognizer.update(contacts)
    doubleTapRecognizer.update(
        contacts,
        timestamp: timestamp
    )
}

typealias RegisterCallback = @convention(c) (
    UnsafeRawPointer,
    TouchCallback
) -> Void

typealias StartDevice = @convention(c) (
    UnsafeRawPointer,
    Int32
) -> Int32

guard let registerSymbol = dlsym(
    handle, "MTRegisterContactFrameCallback"
) else {
    fatalError("Registration function not found")
}

guard let startSymbol = dlsym(
    handle, "MTDeviceStart"
) else {
    fatalError("Start function not found")
}

let registerCallback = unsafeBitCast(
    registerSymbol,
    to: RegisterCallback.self
)

let startDevice = unsafeBitCast(
    startSymbol,
    to: StartDevice.self
)

//iterate devices
for index in 0..<count {
    guard let device = CFArrayGetValueAtIndex(devices, index) else {
        continue
    }

    var familyID: Int32 = -1

    let status = getFamilyID(device, &familyID)

    print("Device \(index): family=\(familyID), status=\(status)")

    if status == 0 && familyID == 112 {
        registerCallback(device, onTouch)

        let startStatus = startDevice(device, 0)

        print("Magic Mouse start status: \(startStatus)")
    }
}

let keepAlive = Timer(
    timeInterval: 60,
    repeats: true
) { _ in }

RunLoop.current.add(keepAlive, forMode: .default)
RunLoop.current.run()