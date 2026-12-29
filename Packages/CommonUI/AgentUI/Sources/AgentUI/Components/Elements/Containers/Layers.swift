// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "layers", description: "Overlay children from back to front. Centered unless alignment is set.")
public struct Layers: UIElement {
    @Slot static let content: GenerationSchema.Slot = .required

    public let alignment: LayerAlignment?

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        ZStack(alignment: alignment?.alignment ?? .center) {
            UIContentView(nodes: node.content, actions: actions)
        }
    }
}
