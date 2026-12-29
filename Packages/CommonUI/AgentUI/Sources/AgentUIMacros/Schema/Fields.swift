// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxMacros

struct Fields {
    private struct Field {
        let name: String
        let type: String
        let slot: Bool
        let rules: [String]
    }

    private struct Metadata {
        var isSlot = false
        var rules: [String] = []
    }

    private var fields: [Field] = []

    var fieldDeclaration: String {
        guard !fields.isEmpty else {
            return ""
        }
        let cases = fields.map { "case \($0.name)" }.joined(separator: "\n")
        return "public enum Field: String, Sendable {\n\(cases)\n}"
    }

    var propertySchemas: String {
        dictionary(slots: false) { field in
            "GenerationSchema.Property(" + (["\(field.type).self"] + field.rules).joined(separator: ", ") + ")"
        }
    }

    var slotSchemas: String {
        dictionary(slots: true) { "Self.\($0.name)" }
    }

    var initializerArguments: String {
        fields
            .filter { !$0.slot }
            .map { "\($0.name): arguments.property(Field.\($0.name))" }
            .joined(separator: ", ")
    }

    init(_ declaration: some DeclGroupSyntax) throws {
        for member in declaration.memberBlock.members {
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  let binding = variable.bindings.first
            else {
                continue
            }
            let metadata = Self.metadata(for: variable)
            let slot = metadata.isSlot
            guard slot || Self.stored(binding) else {
                continue
            }
            if variable.modifiers.contains(where: { $0.name.text == "static" }) != slot {
                if slot {
                    throw MacroExpansionErrorMessage("Declare a slot as a static GenerationSchema.Slot")
                }
                continue
            }
            guard variable.bindings.count == 1, let type = binding.typeAnnotation?.type,
                  let identifier = binding.pattern.as(IdentifierPatternSyntax.self)
            else {
                throw MacroExpansionErrorMessage("Use one explicitly typed stored property per declaration")
            }
            fields.append(Field(
                name: identifier.identifier.text,
                type: type.trimmedDescription,
                slot: slot,
                rules: metadata.rules,
            ))
        }
    }

    private func dictionary(slots: Bool, value: (Field) -> String) -> String {
        let entries = fields.filter { $0.slot == slots }.map { "Field.\($0.name).rawValue: \(value($0))" }
        return entries.isEmpty ? "[:]" : "[\(entries.joined(separator: ", "))]"
    }

    static func storage(
        _ declaration: some DeclGroupSyntax,
        context: some MacroExpansionContext,
        name: String,
        value: String,
    ) -> String {
        guard let type = declaration.as(StructDeclSyntax.self),
              type.genericParameterClause == nil, context.lexicalContext.isEmpty
        else {
            return "public static var \(name) { \(value) }"
        }
        return "public static let \(name) = \(value)"
    }

    private static func metadata(for variable: VariableDeclSyntax) -> Metadata {
        var metadata = Metadata()
        for element in variable.attributes {
            guard let attribute = element.as(AttributeSyntax.self) else {
                continue
            }
            let name = attribute.attributeName.lastToken(viewMode: .sourceAccurate)?.text
            if name == "Slot" {
                metadata.isSlot = true
            }
            else if name == "Guide", case let .argumentList(list) = attribute.arguments {
                metadata.rules.append(contentsOf: list.lazy.map(\.expression.trimmedDescription))
            }
        }
        return metadata
    }

    private static func stored(_ binding: PatternBindingSyntax) -> Bool {
        guard let block = binding.accessorBlock else {
            return true
        }
        guard case let .accessors(list) = block.accessors else {
            return false
        }
        return list.allSatisfy { ["willSet", "didSet"].contains($0.accessorSpecifier.text) }
    }
}
