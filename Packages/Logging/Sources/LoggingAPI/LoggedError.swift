// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// A lower layer has already recorded the cause of this failure.
public struct LoggedError: Error {
    public let cause: any Error

    public init(_ cause: any Error) {
        self.cause = cause
    }
}
