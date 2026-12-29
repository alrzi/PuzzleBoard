// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension Int: Generable {
    public init(_ content: GeneratedContent) throws(UIIssue) {
        guard case let .integer(value) = content else {
            throw UIIssue(path: .document, reason: .expectedInteger)
        }
        self = value
    }

    public static var valueSchema: GenerationSchema.Value {
        .integer
    }
}
