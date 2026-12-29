// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

/// Only the types registered here are visible to the agent.
public struct ComponentCatalog<Components: NativeComponentSet>: Sendable {
    public let schema: GenerationSchema

    public var guide: [String] {
        schema.guide
    }

    public init(
        elements: [any UIElement.Type],
        modifiers: [any UIModifier.Type],
        actions: Set<String>?,
        flags: Set<String>?,
    ) throws {
        var components: [String: any UIElement.Type] = [:]
        var styles: [String: any UIModifier.Type] = [:]
        let supportedElements = Set(Components.componentTypes.map { ObjectIdentifier($0) })
        let supportedModifiers = Set(Components.Style.modifierTypes.map { ObjectIdentifier($0) })
        let included = Set(Components.includedLeafTypes.map { ObjectIdentifier($0) })
        for type in elements {
            if included.contains(ObjectIdentifier(type)), !type.slotSchemas.isEmpty {
                throw UIIssue(path: .named(type.name), reason: .includedContainer)
            }
            guard supportedElements.contains(ObjectIdentifier(type)) else {
                throw UIIssue(path: .named(type.name), reason: .unsupportedComponent)
            }
            guard components.updateValue(type, forKey: type.name) == nil else {
                throw UIIssue(path: .named(type.name), reason: .duplicateComponent)
            }
        }
        for type in modifiers {
            guard supportedModifiers.contains(ObjectIdentifier(type)) else {
                throw UIIssue(path: .named(type.name), reason: .unsupportedModifier)
            }
            guard styles.updateValue(type, forKey: type.name) == nil else {
                throw UIIssue(path: .named(type.name), reason: .duplicateModifier)
            }
        }
        guard !components.isEmpty else {
            throw UIIssue(path: .componentCatalog, reason: .emptyCatalog)
        }
        for name in Set(components.keys).union(styles.keys) {
            guard !name.isEmpty,
                  name.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || "-_.".contains($0)) })
            else {
                throw UIIssue(path: .named(name), reason: .invalidIdentifier)
            }
        }
        schema = try GenerationSchema(elements: components, modifiers: styles, actions: actions, flags: flags)
    }

    public func jsonSchema() throws -> Data {
        try schema.jsonSchema()
    }

    public func decode(_ data: Data) throws -> Document<Components> {
        var decoder = DocumentDecoder<Components>(schema: schema)
        return try decoder.decode(data)
    }

    public static func readOnly() throws -> Self {
        try standard(actions: [], flags: [])
    }

    public static func standard(actions: Set<String>, flags: Set<String>) throws -> Self {
        try Self(
            elements: Components.componentTypes,
            modifiers: Components.Style.modifierTypes,
            actions: actions,
            flags: flags,
        )
    }
}
