// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct ColumnContent<Components: NativeComponentSet>: View {
    let spacing: Double
    let nodes: [Node<Components>]
    let actions: AgentActions?

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            UIContentView(nodes: nodes, actions: actions)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
