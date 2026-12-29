// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "grid",
    description: "Arrange equally sized cells in reading order. Use a small gap for compact controls.",
)
public struct Grid: UIElement {
    @Slot static let content: GenerationSchema.Slot = .required

    @Guide(.minimum(1), .maximum(6))
    public let columns: Int
    @Guide(.minimum(0), .maximum(80))
    public let spacing: Double?

    public init(columns: Int, spacing: Double?) {
        self.columns = columns
        self.spacing = spacing
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        ReportGrid(
            columns: min(max(1, columns), 6),
            spacing: spacing ?? 12,
            nodes: node.content,
            actions: actions,
        )
    }
}
