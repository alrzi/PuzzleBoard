// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public struct DocumentView<Components: NativeComponentSet>: View {
    let document: Document<Components>
    let actions: AgentActions?

    public init(document: Document<Components>, actions: AgentActions?) {
        self.document = document
        self.actions = actions
    }

    public var body: some View {
        NodeView(node: document.root, actions: actions)
            .id(document.id)
    }
}
