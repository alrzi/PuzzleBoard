// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct NodeView<Components: NativeComponentSet>: View {
    let node: Node<Components>
    let actions: AgentActions?
    var endIndex: Int?

    var body: some View {
        let end = endIndex ?? node.modifiers.count
        if end == 0 {
            node.component.render(node: node, actions: actions)
        }
        else if endIndex != nil || node.isVisible(in: actions) {
            let style = node.modifiers[end - 1]
            if let binding = style.modifier?.activation, let actions {
                let button = actions.button(for: binding.action) {
                    Self(node: node, actions: actions.forButtonLabel, endIndex: end - 1)
                        .contentShape(.rect)
                }

                if let button {
                    button
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(verbatim: binding.label ?? ""), isEnabled: binding.label != nil)
                }
                else {
                    Self(node: node, actions: actions, endIndex: end - 1)
                }
            }
            else {
                Self(node: node, actions: actions, endIndex: end - 1).modifier(style)
            }
        }
    }
}
