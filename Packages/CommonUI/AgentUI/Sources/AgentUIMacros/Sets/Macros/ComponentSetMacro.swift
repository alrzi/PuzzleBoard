// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// Registers the associated types and renders each case with its native SwiftUI view.
struct ComponentSetMacro: MemberMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [DeclSyntax] {
        let group = try VariantGroup(declaration)
        let access = group.access
        let leaves = group.variants.filter { !$0.included }
        let groups = group.variants.filter(\.included)
        let direct = "[" + leaves.map { "\($0.type).self" }.joined(separator: ", ") + "]"
        let included = groups.map { "\($0.type).componentTypes" }.joined(separator: " + ")
        let views = group.lines { variant in
            let call = variant.included ? "renderLeaf(actions: actions)" : "render(node: node, actions: actions)"
            return "case let .\(variant.name)(value): value.\(call)"
        }
        let matches = leaves.map { "\($0.pattern): self = .\($0.name)(value)" }.joined(separator: "\n")
        let fallback = groups.map { variant in
            "if let value = \(variant.type)(element) { self = .\(variant.name)(value); return }"
        }
        .joined(separator: "\n")
        let elements = group.lines { "case let .\($0.name)(value): value" + ($0.included ? ".element" : "") }
        return [
            """
            \(raw: access)static var componentTypes: [any UIElement.Type] {
                \(raw: groups.isEmpty ? direct : direct + " + includedLeafTypes")
            }
            """,
            """
            \(raw: access)static var includedLeafTypes: [any UIElement.Type] {
                \(raw: groups.isEmpty ? "[]" : included)
            }
            """,
            """
            \(raw: access)init?(_ element: any UIElement) {
                switch element {
                \(raw: matches)
                default:
                    \(raw: fallback)
                    return nil
                }
            }
            """,
            """
            \(raw: access)var element: any UIElement {
                switch self {
                \(raw: elements)
                }
            }
            """,
            """
            @MainActor @ViewBuilder
            \(raw: access)func render(node: Node<Self>, actions: AgentActions?) -> some View {
                switch self {
                \(raw: views)
                }
            }
            """,
        ]
    }
}
