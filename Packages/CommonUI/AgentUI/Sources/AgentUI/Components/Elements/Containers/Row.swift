// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "row",
    description: "Place a few related items side by side. Falls back to a column when they do not fit.",
)
public struct Row: UIElement {
    @Slot static let content: GenerationSchema.Slot = .required

    @Guide(.minimum(0), .maximum(80))
    public let spacing: Double?

    public init(spacing: Double?) {
        self.spacing = spacing
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        RowContent(spacing: spacing, nodes: node.content, actions: actions)
            .padding(node.labelInsets(actions: actions))
    }
}
