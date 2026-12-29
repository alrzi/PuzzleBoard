// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol Generable: Sendable {
    static var valueSchema: GenerationSchema.Value { get }
    static var isOptional: Bool { get }

    init(_ content: GeneratedContent) throws
}
