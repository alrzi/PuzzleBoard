// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct SchemaMacro: ExtensionMacro {
    static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [ExtensionDeclSyntax] {
        let fields = try Fields(declaration)
        let schema = Fields.storage(
            declaration,
            context: context,
            name: "valueSchema: GenerationSchema.Value",
            value: ".object(\(fields.propertySchemas))",
        )
        let generated = try ExtensionDeclSyntax("""
        extension \(type) {
            \(raw: fields.fieldDeclaration)
            \(raw: schema)

            public init(_ arguments: GeneratedContent) throws {
                if case let .object(fields) = Self.valueSchema {
                    try arguments.validateProperties(fields)
                }
                try self.init(\(raw: fields.initializerArguments))
            }
        }
        """)
        return [generated]
    }
}
