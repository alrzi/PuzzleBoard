// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "card", description: "One report with optional introduction and source or time period below.")
public struct Card: UIElement {
    @Slot static let content: GenerationSchema.Slot = .required
    @Slot static let header: GenerationSchema.Slot = .optional
    @Slot static let footer: GenerationSchema.Slot = .optional

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        CardContent(sections: node, actions: actions)
    }
}

public extension Node {
    var header: [Self]? {
        get { slots["header"] }
        set { slots["header"] = newValue }
    }

    var footer: [Self]? {
        get { slots["footer"] }
        set { slots["footer"] = newValue }
    }
}
