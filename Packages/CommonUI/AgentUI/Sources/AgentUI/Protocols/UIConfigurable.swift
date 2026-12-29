// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// The shared contract for components and modifiers in the catalog.
public protocol UIConfigurable: Sendable {
    static var name: String { get }
    static var usage: String { get }
    static var propertySchemas: [String: GenerationSchema.Property] { get }
    static var slotSchemas: [String: GenerationSchema.Slot] { get }

    static func make(from arguments: GeneratedContent) throws -> Self
}
