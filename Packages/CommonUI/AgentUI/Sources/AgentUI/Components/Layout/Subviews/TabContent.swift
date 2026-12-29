// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct TabContent<Components: NativeComponentSet>: View {
    let page: Node<Components>
    let actions: AgentActions?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            UIContentView(nodes: page.content, actions: actions)
        }
    }
}
