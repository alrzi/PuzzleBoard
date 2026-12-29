// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "button",
    description: "A plain tappable label. Use a short title. Avoid extra backgrounds or enclosing cards.",
)
public struct ButtonComponent: NativeUIComponent {
    package static let labelInsets = EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14)

    @Guide(.minCount(1), .maxCount(48))
    public let title: String
    @Guide(.action, .minCount(1), .maxCount(32))
    public let action: String

    public var isInteractive: Bool {
        true
    }

    public var body: Text {
        Text(verbatim: title)
    }

    public init(title: String, action: String) throws(UIIssue) {
        guard !title.allSatisfy(\.isWhitespace) else {
            throw UIIssue(path: UIPath(Field.title), reason: .accessibleButton)
        }
        self.title = title
        self.action = action
    }

    @MainActor
    public func render(actions: AgentActions?) -> some View {
        render(actions: actions, insets: Self.labelInsets)
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        render(actions: actions, insets: node.buttonInsets)
    }

    @MainActor
    private func render(actions: AgentActions?, insets: EdgeInsets) -> some View {
        actions?.button(for: action) {
            body
                .font(.system(.body, design: .rounded, weight: .semibold))
                .foregroundStyle(.tint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(insets)
                .frame(minWidth: 36, minHeight: 36)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

@MainActor
extension Node {
    func labelInsets(actions: AgentActions?) -> EdgeInsets {
        guard actions?.isButtonLabel == true, modifiers.contains(where: { $0.modifier?.activation != nil }) else {
            return EdgeInsets()
        }
        return buttonInsets
    }

    var buttonInsets: EdgeInsets {
        modifiers.contains { $0.modifier is Padding } ? EdgeInsets() : ButtonComponent.labelInsets
    }
}
