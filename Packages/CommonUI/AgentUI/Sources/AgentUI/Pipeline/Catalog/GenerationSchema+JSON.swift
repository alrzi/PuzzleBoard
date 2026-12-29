// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

extension GenerationSchema {
    private typealias Key = GeneratedContent.Key
    private typealias Object = [String: GeneratedContent]

    func jsonSchema() throws -> Data {
        var schema = record(
            [Key.version.rawValue: .object(["const": .integer(documentVersion)]), Key.root.rawValue: reference("node")],
            required: [Key.version.rawValue, Key.root.rawValue],
        )
        var definitions: Object = ["node": alternatives(self.elements.keys.sorted())]
        for (name, type) in self.elements {
            definitions["component-" + name] = specification(type.definition, isElement: true)
        }
        if !self.modifiers.isEmpty {
            let variants = self.modifiers.sorted { $0.key < $1.key }.map { _, modifier in
                specification(modifier.definition, isElement: false)
            }
            definitions["modifier"] = .object(["oneOf": .array(variants)])
        }
        schema["$schema"] = .string("https://json-schema.org/draft/2020-12/schema")
        schema["$defs"] = .object(definitions)
        return try GeneratedContent.object(schema).data()
    }

    private func specification(_ type: GenerationSchema.Definition, isElement: Bool) -> GeneratedContent {
        var fields: Object = [Key.type.rawValue: .object(["const": .string(type.name)])]
        var required = [Key.type.rawValue]
        let properties = type.properties
        fields[.props] = .object(schema(for: .object(properties)))
        if properties.values.contains(where: \.isRequired) {
            required.append(Key.props.rawValue)
        }
        if isElement {
            let mandatory = type.slots.filter { $0.value.minimum > 0 }.keys.sorted()
            fields[.slots] = .object(record(type.slots.mapValues(slotSchema), required: mandatory))
            if !mandatory.isEmpty {
                required.append(Key.slots.rawValue)
            }
            let item: GeneratedContent = self.modifiers.isEmpty ? .boolean(false) : reference("modifier")
            fields[.modifiers] = .object([
                "type": .string("array"),
                "items": item,
                "maxItems": .integer(Self.maximumModifiers),
            ])
        }
        var result = record(fields, required: required)
        result["description"] = .string(type.usage)
        return .object(result)
    }

    private func slotSchema(_ slot: GenerationSchema.Slot) -> GeneratedContent {
        let choices = slot.names.map(alternatives) ?? reference("node")
        let plain: GeneratedContent =
            .object(["properties": .object([Key.modifiers.rawValue: .object(["maxItems": .integer(0)])])])
        var result: Object = [
            "type": .string("array"),
            "items": slot.allowsModifiers ? choices : .object(["allOf": .array([choices, plain])]),
            "minItems": .integer(slot.minimum),
        ]
        if let maximum = slot.maximum {
            result["maxItems"] = .integer(maximum)
        }
        return .object(result)
    }

    private func alternatives(_ names: [String]) -> GeneratedContent {
        guard !names.isEmpty else {
            return .boolean(false)
        }
        return .object(["oneOf": .array(names.map { reference("component-" + $0) })])
    }

    private func record(_ fields: Object, required: [String]) -> Object {
        [
            "type": .string("object"),
            "properties": .object(fields),
            "required": .array(required.sorted().map(GeneratedContent.string)),
            "additionalProperties": .boolean(false),
        ]
    }

    private func reference(_ name: String) -> GeneratedContent {
        .object(["$ref": .string("#/$defs/" + name)])
    }

    private func schema(for value: GenerationSchema.Value) -> Object {
        switch value {
        case .integer:
            ["type": .string("integer")]

        case .number:
            ["type": .string("number")]

        case .boolean:
            ["type": .string("boolean")]

        case .string:
            ["type": .string("string")]

        case let .choices(values):
            ["type": .string("string"), "enum": .array(values.map(GeneratedContent.string))]

        case let .variants(types):
            [
                "oneOf": .array(types.sorted { $0.key < $1.key }.map { kind, type in
                    let fields = type.propertySchemas
                    var properties = fields.mapValues(schema(for:))
                    properties[.kind] = .object(["const": .string(kind)])
                    let keys = fields.filter(\.value.isRequired).keys
                    var variant = record(properties, required: [Key.kind.rawValue] + keys)
                    variant["description"] = .string(type.usage)
                    return .object(variant)
                }),
            ]

        case let .nullable(item):
            ["anyOf": .array([.object(schema(for: item)), .object(["type": .string("null")])])]

        case let .array(item):
            ["type": .string("array"), "items": .object(schema(for: item))]

        case let .object(fields):
            record(
                fields.mapValues(schema(for:)),
                required: Array(fields.filter(\.value.isRequired).keys),
            )
        }
    }

    private func schema(for property: GenerationSchema.Property) -> GeneratedContent {
        var result = schema(for: property.valueSchema)
        let string = result["type"] == .string("string")
        for rule in property.rules {
            switch rule {
            case let .minimum(value): result["minimum"] = .number(value)
            case let .maximum(value): result["maximum"] = .number(value)
            case let .minCount(size): result[string ? "minLength" : "minItems"] = .integer(size)
            case let .maxCount(size): result[string ? "maxLength" : "maxItems"] = .integer(size)
            case let .description(text): result["description"] = .string(text)
            case .action, .flag: continue
            }
        }
        return .object(result)
    }
}
