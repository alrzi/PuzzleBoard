// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct ComponentMacro: MemberMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        guard case let .argumentList(arguments) = node.arguments, arguments.count == 2,
              let name = arguments.first?.expression, let usage = arguments.last?.expression
        else {
            throw MacroExpansionErrorMessage("Expected component name and description")
        }
        let fields = try Fields(declaration)
        var members: [DeclSyntax] = [
            "public static var name: String { \(name) }",
            "public static var usage: String { \(usage) }",
            DeclSyntax(stringLiteral: Fields.storage(
                declaration,
                context: context,
                name: "propertySchemas: [String: GenerationSchema.Property]",
                value: fields.propertySchemas,
            )),
            DeclSyntax(stringLiteral: Fields.storage(
                declaration,
                context: context,
                name: "slotSchemas: [String: GenerationSchema.Slot]",
                value: fields.slotSchemas,
            )),
            """
            public static func make(from arguments: GeneratedContent) throws -> Self {
                \(raw: fields.initializerArguments.isEmpty ? "" : "try ")Self(\(raw: fields.initializerArguments))
            }
            """,
        ]
        if !fields.fieldDeclaration.isEmpty {
            members.append(DeclSyntax(stringLiteral: fields.fieldDeclaration))
        }
        return members
    }
}
