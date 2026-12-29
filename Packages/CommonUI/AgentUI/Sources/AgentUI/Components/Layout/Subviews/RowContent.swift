// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct RowContent<Components: NativeComponentSet>: View {
    let spacing: Double?
    let nodes: [Node<Components>]
    let actions: AgentActions?

    var body: some View {
        let gap = spacing ?? 12
        ViewThatFits(in: .horizontal) {
            HStack(spacing: gap) {
                UIContentView(nodes: nodes, actions: actions)
            }
            VStack(alignment: .leading, spacing: gap) {
                UIContentView(nodes: nodes, actions: actions)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
