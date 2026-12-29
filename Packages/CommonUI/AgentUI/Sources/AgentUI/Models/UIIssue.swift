// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct UIIssue: Error, Equatable, Sendable {
    public let path: UIPath
    public let reason: String
    public let underlyingError: (any Error)?

    /// Equality compares the diagnostic, independently of the original error instance.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.path == rhs.path && lhs.reason == rhs.reason
    }
}

extension UIIssue {
    public init(path: UIPath, reason: LocalizedStringResource) {
        self.init(path: path, reason: String(localized: reason), underlyingError: nil)
    }

    static func wrapping(_ error: any Error, under prefix: UIPath) -> Self {
        if let issue = error as? Self {
            return Self(path: issue.path.under(prefix), reason: issue.reason, underlyingError: issue.underlyingError)
        }
        return Self(path: prefix, reason: String(describing: error), underlyingError: error)
    }
}
