// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension Optional: Generable where Wrapped: Generable {
    public static var isOptional: Bool {
        true
    }

    public init(_ content: GeneratedContent) throws {
        if case .null = content {
            self = nil
        }
        else {
            self = try .some(Wrapped(content))
        }
    }

    public static var valueSchema: GenerationSchema.Value {
        Wrapped.valueSchema
    }
}
