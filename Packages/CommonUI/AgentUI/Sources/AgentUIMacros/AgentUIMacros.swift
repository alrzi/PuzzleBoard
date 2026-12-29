// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct AgentUIMacros: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        ComponentMacro.self,
        ComponentSetMacro.self,
        ComponentKindsMacro.self,
        ModifierSetMacro.self,
        SchemaMacro.self,
        Annotation.self,
    ]
}
