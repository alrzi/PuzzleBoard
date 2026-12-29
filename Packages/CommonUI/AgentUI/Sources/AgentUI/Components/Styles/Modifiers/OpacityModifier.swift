// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "opacity", description: "Adjust opacity of this layer.")
public nonisolated struct OpacityModifier: UIModifier {
    @Guide(.minimum(0), .maximum(1))
    public let value: Double

    @MainActor
    public func isVisible(in actions: AgentActions?) -> Bool {
        value > 0
    }

    @MainActor
    public func body(content: Content) -> some View {
        content.opacity(value)
    }
}
