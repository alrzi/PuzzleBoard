// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension Double: Generable {
    public init(_ content: GeneratedContent) throws(UIIssue) {
        if case let .integer(value) = content {
            self = Double(value)
            return
        }
        guard case let .number(value) = content else {
            throw UIIssue(path: .document, reason: .expectedNumber)
        }
        self = value
    }

    public static var valueSchema: GenerationSchema.Value {
        .number
    }
}
