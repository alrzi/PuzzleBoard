// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol DevicePermission {
    var status: PermissionStatus { get }

    func request() async
}

public extension DevicePermission {
    func authorize() async throws {
        try Task.checkCancellation()
        if status == .notDetermined {
            await request()
        }
        try Task.checkCancellation()
        switch status {
        case .granted: return
        case .denied, .restricted: throw PermissionError.denied
        case .unavailable, .notDetermined: throw PermissionError.unavailable
        }
    }
}
