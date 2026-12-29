// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct UIContentView<Components: NativeComponentSet>: View {
    let nodes: [Node<Components>]
    let actions: AgentActions?

    var body: some View {
        ForEach(nodes.indices, id: \.self) { index in
            NodeView(node: nodes[index], actions: actions)
        }
    }
}
