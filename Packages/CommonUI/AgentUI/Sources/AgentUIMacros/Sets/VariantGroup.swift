// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftSyntax
import SwiftSyntaxMacros

struct VariantGroup {
    struct Variant {
        let name: String
        let type: String
        let included: Bool

        /// Matches only the registered type, excluding subclasses.
        var pattern: String {
            "case let value as \(type) where Swift.type(of: value) == \(type).self"
        }
    }

    let variants: [Variant]
    let access: String

    var types: String {
        variants.map { "\($0.type).self" }.joined(separator: ", ")
    }

    init(_ declaration: some DeclGroupSyntax) throws {
        guard let group = declaration.as(EnumDeclSyntax.self) else {
            throw MacroExpansionErrorMessage("A component or modifier set must be an enum")
        }
        var typesSeen = Set<String>()
        var items: [Variant] = []
        for member in group.memberBlock.members {
            guard let cases = member.decl.as(EnumCaseDeclSyntax.self) else {
                continue
            }
            let included = cases.attributes.contains { attribute in
                attribute.as(AttributeSyntax.self)?.attributeName.lastToken(viewMode: .sourceAccurate)?.text == "IncludeLeaves"
            }
            for entry in cases.elements {
                guard let parameters = entry.parameterClause?.parameters, parameters.count == 1,
                      let parameter = parameters.first, parameter.firstName == nil
                else {
                    throw MacroExpansionErrorMessage("Each case must carry one unlabeled value")
                }
                let type = parameter.type.trimmedDescription
                guard typesSeen.insert(type).inserted else {
                    throw MacroExpansionErrorMessage("Provide at least one case and a distinct type per case")
                }
                items.append(Variant(
                    name: entry.name.text,
                    type: type,
                    included: included,
                ))
            }
        }
        guard !items.isEmpty else {
            throw MacroExpansionErrorMessage("Provide at least one case and a distinct type per case")
        }
        variants = items
        if group.modifiers.contains(where: { $0.name.text == "package" }) {
            access = "package "
        }
        else {
            access = group.modifiers.contains { $0.name.text == "public" } ? "public " : ""
        }
    }

    func lines(_ line: (Variant) -> String) -> String {
        variants.map(line).joined(separator: "\n")
    }
}
