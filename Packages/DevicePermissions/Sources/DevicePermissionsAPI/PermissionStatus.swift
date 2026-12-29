// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public nonisolated enum PermissionStatus: Equatable, Sendable {
    case notDetermined
    case granted
    case denied
    case restricted
    case unavailable

    public var isBlocked: Bool {
        switch self {
        case .denied, .restricted, .unavailable: true
        case .granted, .notDetermined: false
        }
    }
}
