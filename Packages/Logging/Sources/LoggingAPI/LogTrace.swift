// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

/// Captures the initiating operation for callbacks delivered by an independent task.
public struct LogTrace: Sendable {
    @TaskLocal static var traceID: UUID?
    public static var current: Self {
        Self(id: traceID)
    }

    private let id: UUID?

    public func resume(_ operation: () -> Void) {
        Self.$traceID.withValue(id, operation: operation)
    }
}
