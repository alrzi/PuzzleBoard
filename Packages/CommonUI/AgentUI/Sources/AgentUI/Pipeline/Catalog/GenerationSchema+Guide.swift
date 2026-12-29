// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension GenerationSchema {
    var guide: [String] {
        let syntax = [
            #"AgentUI document: {"version":\#(documentVersion),"root":node}. Each node has type and only listed fields."#,
            "Use props objects, slots of child arrays and modifiers arrays of {type,props}. Omit unused fields.",
            "? optional, | alternatives, count string/array length, ...name.props inline those fields next to kind.",
        ]
        let nodes = elements.values
            .map(\.definition)
            .sorted { $0.name < $1.name }
            .map { signature($0, prefix: "component") }
        let styles = modifiers.values
            .map(\.definition)
            .sorted { $0.name < $1.name }
            .map { signature($0, prefix: "modifier") }
        return syntax + nodes + styles
    }

    private func signature(_ type: GenerationSchema.Definition, prefix: String) -> String {
        var line = "\(prefix) \(type.name)"
        let fields = type.properties
        if !fields.isEmpty {
            line += " props" + describe(.object(fields))
        }
        if !type.slots.isEmpty {
            let slots = type.slots.sorted { $0.key < $1.key }.map { name, slot in
                let child = slot.names?.joined(separator: "|") ?? "node"
                let limit = slot.maximum.map(String.init) ?? ""
                let styles = slot.allowsModifiers ? "" : " unstyled"
                return "\(name):[\(child)] count=\(slot.minimum)..\(limit)\(styles)"
            }
            line += " slots{" + slots.joined(separator: ",") + "}"
        }
        return line + " " + type.usage
    }

    private func describe(_ schema: GenerationSchema.Value) -> String {
        switch schema {
        case .integer: "int"
        case .number: "number"
        case .boolean: "bool"
        case .string: "string"
        case let .nullable(item): describe(item) + "|null"
        case let .array(item): "[" + describe(item) + "]"
        case let .choices(values): values.map { String(reflecting: $0) }.joined(separator: "|")
        case let .object(fields): properties(fields)
        case let .variants(types): variants(types)
        }
    }

    private func properties(_ fields: [String: GenerationSchema.Property]) -> String {
        let entries = fields.sorted { $0.key < $1.key }.map { name, field in
            let key = name + (field.isRequired ? ":" : "?:")
            return key + describe(field.valueSchema) + field.rules.map(describe).joined()
        }
        return "{" + entries.joined(separator: ",") + "}"
    }

    private func variants(_ types: [String: any UIElement.Type]) -> String {
        let entries = types.sorted { $0.key < $1.key }.map { kind, type in
            let registered = self.elements[type.name]?.type == type
            let fields = registered ? type.name + ".props" : properties(type.propertySchemas)
            return "{kind:\(String(reflecting: kind)),...\(fields)}"
        }
        return entries.joined(separator: "|")
    }

    private func describe(_ rule: GenerationSchema.Property.Rule) -> String {
        switch rule {
        case let .minimum(value): " >=\(value)"
        case let .maximum(value): " <=\(value)"
        case let .minCount(value): " count>=\(value)"
        case let .maxCount(value): " count<=\(value)"
        case let .description(text): " (\(text))"
        case .action: " @action"
        case .flag: " @flag"
        }
    }
}
