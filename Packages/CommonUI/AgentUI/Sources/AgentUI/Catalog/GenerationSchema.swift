// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// The component and modifier contracts resolved for one rendering environment.
public struct GenerationSchema: Sendable {
    static let maximumModifiers = 32
    static let maximumNodes = 512
    static let maximumDepth = 32

    package struct Registration<Factory: Sendable> {
        package let type: Factory
        package let definition: Definition
    }

    package struct Definition {
        package let name: String
        package let usage: String
        package let actionFields: [String]
        package let properties: [String: GenerationSchema.Property]
        package let slots: [String: Slot]
    }

    package let elements: [String: Registration<any UIElement.Type>]
    package let modifiers: [String: Registration<any UIModifier.Type>]

    package init(
        elements: [String: any UIElement.Type],
        modifiers: [String: any UIModifier.Type],
        actions: Set<String>?,
        flags: Set<String>?,
    ) throws {
        func definition(for type: any UIConfigurable.Type) throws -> Definition {
            var slots: [String: Slot] = [:]
            for (name, slot) in type.slotSchemas {
                guard slot.minimum >= 0, slot.minimum < Self.maximumNodes,
                      slot.minimum <= (slot.maximum ?? .max)
                else {
                    throw UIIssue(
                        path: UIPath.named(type.name)[.slots].appending(name: name),
                        reason: .invalidSlotLimits,
                    )
                }
                slots[name] = try slot.resolved(
                    in: elements,
                    path: UIPath.named(type.name)[.slots].appending(name: name),
                )
            }
            let fields = type.propertySchemas
            for (key, field) in fields {
                try field.valueSchema.checkNestedFields(
                    at: UIPath.named(type.name).appending(name: key),
                    parents: [ObjectIdentifier(type)],
                )
            }
            return Definition(
                name: type.name,
                usage: type.usage,
                actionFields: fields.compactMap { $0.value.rules.contains(.action) ? $0.key : nil },
                properties: fields.mapValues { $0.restricted(actions: actions, flags: flags) },
                slots: slots,
            )
        }
        self.elements = try elements.mapValues { try Registration(type: $0, definition: definition(for: $0)) }
        self.modifiers = try modifiers.mapValues { try Registration(type: $0, definition: definition(for: $0)) }
        try validateRequiredSlots()
    }

    /// Each pass permits one more level. Optional slots can stay empty.
    private func validateRequiredSlots() throws(UIIssue) {
        let required = elements.mapValues { $0.definition.slots.values.filter { $0.minimum > 0 } }
        var costs: [String: Int] = [:]
        let branches = required.filter { !$0.value.isEmpty }
        for (name, slots) in required where slots.isEmpty {
            costs[name] = 1
        }
        for _ in 1..<Self.maximumDepth {
            guard !costs.isEmpty, costs.count < elements.count else {
                break
            }
            var next = costs
            for (name, slots) in branches {
                if let cost = minimumCost(of: slots, given: costs) {
                    next[name] = cost
                }
            }
            if next == costs {
                break
            }
            costs = next
        }
        if let invalid = elements.keys.filter({ costs[$0] == nil }).min() {
            throw UIIssue(path: .named(invalid), reason: .unfillableSlots)
        }
    }

    private func minimumCost(of slots: [Slot], given costs: [String: Int]) -> Int? {
        var count = 1
        for slot in slots {
            guard let cost = slot.minimumChildCost(in: costs), cost * slot.minimum <= Self.maximumNodes - count else {
                return nil
            }
            count += cost * slot.minimum
        }
        return count
    }
}

private extension GenerationSchema.Slot {
    func resolved(in elements: [String: any UIElement.Type], path: @autoclosure () -> UIPath) throws(UIIssue) -> Self {
        guard let children else {
            if minimum > 0, elements.isEmpty {
                throw UIIssue(path: path(), reason: .missingSlotType)
            }
            return self
        }
        let allowedTypes = Set(children.map(ObjectIdentifier.init))
        let allowed = elements.values.filter { allowedTypes.contains(ObjectIdentifier($0)) }
        guard minimum == 0 || !allowed.isEmpty else {
            throw UIIssue(path: path(), reason: .missingSlotType)
        }
        return Self(
            minimum: minimum,
            maximum: maximum,
            allowsModifiers: allowsModifiers,
            children: allowed.count == elements.count ? nil : allowed,
        )
    }

    func minimumChildCost(in costs: [String: Int]) -> Int? {
        guard let children else {
            // A nonempty cost table always contains a leaf with cost one.
            return 1
        }
        return children.lazy.compactMap { costs[$0.name] }.min()
    }
}
