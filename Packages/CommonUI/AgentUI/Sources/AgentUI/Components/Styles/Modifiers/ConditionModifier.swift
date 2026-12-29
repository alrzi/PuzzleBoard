// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "when", description: "Show this component only while the named flag is active.")
public nonisolated struct ConditionModifier: UIModifier {
    @Guide(.flag)
    public let key: String

    @MainActor
    public func body(content: Content) -> some View {
        content
    }

    @MainActor
    public func isVisible(in actions: AgentActions?) -> Bool {
        actions?.isSelected(key) == true
    }
}
