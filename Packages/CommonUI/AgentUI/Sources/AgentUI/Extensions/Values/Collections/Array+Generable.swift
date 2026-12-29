// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension Array: Generable where Element: Generable {
    public init(_ content: GeneratedContent) throws {
        guard case let .array(value) = content else {
            throw UIIssue(path: .document, reason: .expectedArray)
        }
        self = try value.enumerated().map { index, item in
            do {
                return try Element(item)
            }
            catch {
                throw UIIssue.wrapping(error, under: .index(index))
            }
        }
    }

    public static var valueSchema: GenerationSchema.Value {
        .array(Element.isOptional ? .nullable(Element.valueSchema) : Element.valueSchema)
    }
}
