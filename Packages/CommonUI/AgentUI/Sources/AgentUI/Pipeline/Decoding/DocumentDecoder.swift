// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

private typealias Key = GeneratedContent.Key

struct DocumentDecoder<Components: NativeComponentSet> {
    private typealias DocumentNode = Node<Components>

    private let schema: GenerationSchema
    private var issues: [UIIssue] = []
    private var controlCount = 0
    private var remaining: Int

    init(schema: GenerationSchema) {
        self.schema = schema
        remaining = GenerationSchema.maximumNodes
    }

    mutating func decode(_ data: Data) throws -> Document<Components> {
        guard data.count <= 1_048_576 else {
            throw UIIssue(path: .document, reason: .documentSize)
        }
        let json = try GeneratedContent.decode(data)
        guard case let .object(document) = json,
              document[.version] == .integer(Document<Components>.version)
        else {
            throw UIIssue(path: UIPath.document[.version], reason: .documentVersion)
        }
        guard let root = document[.root], document.count == 2 else {
            throw UIIssue(path: .document, reason: .documentKeys)
        }
        let node = try component(root, at: .root, depth: 1, slotSchema: nil)
        return Document(root: node, issues: issues)
    }

    private mutating func component(
        _ json: GeneratedContent,
        at path: UIPath,
        depth: Int,
        slotSchema: GenerationSchema.Slot?,
    ) throws -> DocumentNode {
        guard depth <= GenerationSchema.maximumDepth, remaining > 0 else {
            throw UIIssue(path: path, reason: .componentLimit)
        }
        remaining -= 1
        let componentEntry = try JSONEntry(json, at: path, keys: JSONEntry.componentKeys)
        guard let registration = schema.elements[componentEntry.name] else {
            throw UIIssue(path: path[.type], reason: .unknownComponent(componentEntry.name))
        }
        guard slotSchema?.accepts(registration.type) != false else {
            throw UIIssue(path: path[.type], reason: .disallowedChild)
        }
        let element = try componentEntry.make(registration.type, fields: registration.definition.properties, path: path)
        let controlsBefore = controlCount
        let slots = try children(componentEntry.slots, for: registration.definition, at: path, depth: depth)
        if element.isInteractive || componentEntry.hasAction(in: registration.definition) {
            controlCount += 1
        }
        guard let resolved = Components(element) else {
            throw UIIssue(path: path[.type], reason: .unsupportedComponentName(type(of: element).name))
        }
        var node = DocumentNode(component: resolved, slots: slots, modifiers: [])
        guard case let .array(modifiers) = componentEntry.modifiers,
              modifiers.count <= GenerationSchema.maximumModifiers
        else {
            issues.append(UIIssue(
                path: path[.modifiers],
                reason: .modifierLimit(GenerationSchema.maximumModifiers),
            ))
            return node
        }
        if slotSchema?.allowsModifiers == false, !modifiers.isEmpty {
            issues.append(UIIssue(path: path[.modifiers], reason: .styleSlotContents))
            return node
        }
        for (index, value) in modifiers.enumerated() {
            let location = path[.modifiers][index]
            do {
                let modifierEntry = try JSONEntry(value, at: location, keys: JSONEntry.modifierKeys)
                guard let modifierRegistration = schema.modifiers[modifierEntry.name] else {
                    throw UIIssue(path: location[.type], reason: .unknownModifier(modifierEntry.name))
                }
                let modifier = try modifierEntry.make(
                    modifierRegistration.type,
                    fields: modifierRegistration.definition.properties,
                    path: location,
                )
                apply(modifier, to: &node, at: location, controlsBefore: controlsBefore)
            }
            catch let issue as UIIssue {
                issues.append(issue)
            }
        }
        return node
    }

    private mutating func apply(
        _ modifier: any UIModifier,
        to node: inout DocumentNode,
        at path: UIPath,
        controlsBefore: Int,
    ) {
        guard let style = Components.Style.resolve(modifier) else {
            issues.append(UIIssue(path: path[.type], reason: .unsupportedModifierName(type(of: modifier).name)))
            return
        }
        if modifier.activation != nil {
            guard controlCount == controlsBefore else {
                issues.append(UIIssue(path: path, reason: .nestedAction))
                return
            }
            controlCount += 1
        }
        node.modifiers.append(style)
    }

    private mutating func children(
        _ raw: GeneratedContent,
        for type: GenerationSchema.Definition,
        at parent: UIPath,
        depth: Int,
    ) throws -> [String: [DocumentNode]] {
        guard case let .object(groups) = raw else {
            throw UIIssue(path: parent[.slots], reason: .expectedSlots)
        }
        if groups.isEmpty, type.slots.isEmpty {
            return [:]
        }
        let path = parent[.slots]
        var slots: [String: [DocumentNode]] = [:]
        for name in groups.keys.sorted() where type.slots[name] == nil {
            issues.append(UIIssue(path: path.appending(name: name), reason: .unknownSlot))
        }
        for (name, slotSchema) in type.slots.sorted(by: { $0.key < $1.key }) {
            let location = path.appending(name: name)
            let nodes = try decodeSlot(groups[name] ?? .array([]), schema: slotSchema, at: location, depth: depth)
            if !nodes.isEmpty {
                slots[name] = nodes
            }
        }
        return slots
    }

    private mutating func decodeSlot(
        _ raw: GeneratedContent,
        schema slotSchema: GenerationSchema.Slot,
        at path: UIPath,
        depth: Int,
    ) throws -> [DocumentNode] {
        guard case let .array(items) = raw else {
            throw UIIssue(path: path, reason: .expectedComponents)
        }
        guard items.count <= GenerationSchema.maximumNodes else {
            throw UIIssue(path: path, reason: .tooManyChildren)
        }
        var nodes: [DocumentNode] = []
        var firstRejected: UIIssue?
        for (index, item) in items.enumerated() {
            let before = controlCount
            let firstIssue = issues.count
            let childPath = path[index]
            do {
                try nodes.append(component(item, at: childPath, depth: depth + 1, slotSchema: slotSchema))
            }
            catch let issue as UIIssue {
                controlCount = before
                firstRejected = firstRejected ?? issue
                // A required slot can rethrow an earlier rejection after reporting its siblings.
                if !issues[firstIssue...].contains(issue) {
                    issues.append(issue)
                }
            }
        }
        if nodes.count < slotSchema.minimum, let firstRejected {
            throw firstRejected
        }
        guard nodes.count >= slotSchema.minimum, nodes.count <= (slotSchema.maximum ?? .max) else {
            throw UIIssue(path: path, reason: .invalidChildCount)
        }
        return nodes
    }
}

private struct JSONEntry {
    static let componentKeys: Set<Key> = [.type, .props, .slots, .modifiers]
    static let modifierKeys: Set<Key> = [.type, .props]

    let name: String
    let properties: GeneratedContent
    let slots: GeneratedContent
    let modifiers: GeneratedContent

    init(_ value: GeneratedContent, at path: UIPath, keys: Set<Key>) throws(UIIssue) {
        guard case let .object(object) = value, case let .string(type) = object[.type] else {
            throw UIIssue(path: path[.type], reason: .expectedName)
        }
        guard object.keys.allSatisfy({ Key(rawValue: $0).map(keys.contains) == true }) else {
            throw UIIssue(path: path, reason: .unexpectedKeys)
        }
        name = type
        properties = object[.props] ?? .object([:])
        slots = object[.slots] ?? .object([:])
        modifiers = object[.modifiers] ?? .array([])
    }

    func hasAction(in definition: GenerationSchema.Definition) -> Bool {
        guard !definition.actionFields.isEmpty, case let .object(values) = properties else {
            return false
        }
        return definition.actionFields.contains { values[$0] != nil }
    }

    func make<T: UIConfigurable>(
        _ type: T.Type,
        fields: [String: GenerationSchema.Property],
        path: UIPath,
    ) throws(UIIssue) -> T {
        do {
            try properties.validateProperties(fields)
            return try type.make(from: properties)
        }
        catch {
            throw UIIssue.wrapping(error, under: path[.props])
        }
    }
}
