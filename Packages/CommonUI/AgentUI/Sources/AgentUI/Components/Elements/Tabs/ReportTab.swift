// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "tab", description: "A named page in tabs. Include all data needed to render this page.")
public struct ReportTab: InteractiveElement {
    @Slot static let content: GenerationSchema.Slot = .required

    public let title: String

    public init(title: String) {
        self.title = title
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        TabContent(page: node, actions: actions)
    }
}
