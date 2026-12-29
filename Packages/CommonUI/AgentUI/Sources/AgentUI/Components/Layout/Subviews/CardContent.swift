// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct CardContent<Components: NativeComponentSet>: View {
    let sections: Node<Components>
    let actions: AgentActions?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let header = sections.header {
                UIContentView(nodes: header, actions: actions)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
            }
            UIContentView(nodes: sections.content, actions: actions)
            if let footer = sections.footer, footer.contains(where: { $0.isVisible(in: actions) }) {
                Divider()
                UIContentView(nodes: footer, actions: actions)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.background, in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(.quaternary)
        }
    }
}
