// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension String: Generable {
    public init(_ content: GeneratedContent) throws(UIIssue) {
        guard case let .string(value) = content else {
            throw UIIssue(path: .document, reason: .expectedString)
        }
        self = value
    }

    public static var valueSchema: GenerationSchema.Value {
        .string
    }
}
