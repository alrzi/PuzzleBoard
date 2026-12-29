// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct ModifierSetMacro: MemberMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        let group = try VariantGroup(declaration)
        let matches = group.lines { "\($0.pattern): .\($0.name)(value)" }
        let values = group.lines { "case let .\($0.name)(value): value" }
        let cases = group.lines { "case let .\($0.name)(style): content.modifier(style)" }
        let access = group.access
        return [
            """
            \(raw: access)nonisolated var modifier: (any UIModifier)? {
                switch self {
                \(raw: values)
                }
            }
            """,
            """
            \(raw: access)nonisolated static var modifierTypes: [any UIModifier.Type] {
                [\(raw: group.types)]
            }
            """,
            """
            \(raw: access)nonisolated static func resolve(_ modifier: any UIModifier) -> Self? {
                switch modifier {
                \(raw: matches)
                default: nil
                }
            }
            """,
            """
            @MainActor @ViewBuilder
            \(raw: access)func body(content: Content) -> some View {
                switch self {
                \(raw: cases)
                }
            }
            """,
        ]
    }
}
