// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension Bool: Generable {
    public init(_ content: GeneratedContent) throws(UIIssue) {
        guard case let .boolean(value) = content else {
            throw UIIssue(path: .document, reason: .expectedBoolean)
        }
        self = value
    }

    public static var valueSchema: GenerationSchema.Value {
        .boolean
    }
}
