// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public extension GenerationSchema {
    /// The JSON structure a value must have, including nested arrays and objects.
    enum Value: Sendable {
        case integer
        case number
        case boolean
        case string
        case choices([String])
        /// One leaf component, with its fields beside a "kind" discriminator.
        case variants([String: any UIElement.Type])
        indirect case array(Self)
        indirect case nullable(Self)
        case object([String: GenerationSchema.Property])
    }
}

extension GenerationSchema.Value {
    func checkNestedFields(at path: UIPath, parents: Set<ObjectIdentifier>) throws {
        switch self {
        case let .array(child), let .nullable(child):
            try child.checkNestedFields(at: path, parents: parents)

        case let .object(fields):
            for (key, field) in fields {
                let name = path.appending(name: key)
                if field.rules.contains(.action) || field.rules.contains(.flag) {
                    throw UIIssue(path: name, reason: .actionDeclaration)
                }
                try field.valueSchema.checkNestedFields(at: name, parents: parents)
            }

        case let .variants(types):
            for (name, type) in types {
                let id = ObjectIdentifier(type)
                let location = path.appending(name: name)
                guard !parents.contains(id) else {
                    throw UIIssue(path: location, reason: .recursiveVariant)
                }
                let fields = type.propertySchemas
                guard fields[GeneratedContent.Key.kind.rawValue] == nil else {
                    throw UIIssue(path: location, reason: .reservedKind)
                }
                try Self.object(fields).checkNestedFields(at: location, parents: parents.union([id]))
            }

        default:
            break
        }
    }
}
