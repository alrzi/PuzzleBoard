// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public extension Generable where Self: RawRepresentable & CaseIterable, RawValue == String {
    init(_ content: GeneratedContent) throws(UIIssue) {
        guard case let .string(raw) = content, let value = Self(rawValue: raw) else {
            throw UIIssue(path: .document, reason: .unknownChoice)
        }
        self = value
    }

    static var valueSchema: GenerationSchema.Value {
        .choices(allCases.map(\.rawValue))
    }
}
