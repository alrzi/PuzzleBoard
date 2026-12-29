// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "tabs",
    description: "Switch locally between related views of the same answer. Prefer two to four short titles.",
)
public struct Tabs: InteractiveElement {
    @Slot static let content: GenerationSchema.Slot = .init(
        minimum: 1,
        maximum: nil,
        allowsModifiers: false,
        children: [ReportTab.self],
    )

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        TabSelector(pages: node.content, actions: actions)
    }
}
