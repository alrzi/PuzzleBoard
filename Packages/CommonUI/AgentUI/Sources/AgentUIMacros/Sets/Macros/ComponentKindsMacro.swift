// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// Maps a JSON kind to a component when a set is embedded as a property.
struct ComponentKindsMacro: MemberMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        let group = try VariantGroup(declaration)
        let access = group.access
        let kinds = group.lines { "case \($0.name)" }
        let components = group.lines { "case .\($0.name): \($0.type).self" }
        let tags = group.lines { "case .\($0.name): .\($0.name)" }
        let decoding = group.lines { "case .\($0.name): self = .\($0.name)(try \($0.type).make(from: arguments))" }
        return [
            """
            \(raw: access)enum Kind: String, CaseIterable, Generable {
                \(raw: kinds)
                \(raw: access)var component: any NativeUIComponent.Type {
                    switch self {
                    \(raw: components)
                    }
                }
            }
            """,
            """
            \(raw: access)var kind: Kind {
                switch self {
                \(raw: tags)
                }
            }
            """,
            """
            \(raw: access)init(kind: Kind, arguments: GeneratedContent) throws {
                try arguments.validateProperties(kind.component.propertySchemas)
                switch kind {
                \(raw: decoding)
                }
            }
            """,
        ]
    }
}
