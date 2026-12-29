// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "tap",
    description: "Make this content a button. Apply once, last, with a localized label describing the effect. Never wrap other controls.",
)
public nonisolated struct TapModifier: UIModifier {
    @Guide(.action, .minCount(1), .maxCount(32))
    public let action: String
    @Guide(.minCount(1), .maxCount(96))
    public let label: String?

    public var activation: AgentActivation? {
        AgentActivation(action: action, label: label)
    }

    public init(action: String, label: String?) throws(UIIssue) {
        if let label, label.allSatisfy(\.isWhitespace) {
            throw UIIssue(path: UIPath(Field.label), reason: .accessibleAction)
        }
        self.action = action
        self.label = label
    }

    @MainActor
    public func body(content: Content) -> some View {
        content
    }
}
