// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "column", description: "Stack related items vertically, in reading order.")
public struct Column: UIElement {
    @Slot static let content: GenerationSchema.Slot = .required

    @Guide(.minimum(0), .maximum(80))
    public let spacing: Double?

    public init(spacing: Double?) {
        self.spacing = spacing
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        ColumnContent(spacing: spacing ?? 16, nodes: node.content, actions: actions)
    }
}
