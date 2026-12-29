// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

/// Action names are supplied by the document host and scoped to one rendered document.
public struct AgentActions: Sendable {
    private let selected: Set<String>
    private let allowed: Set<String>
    private let buttons: any AgentButtonProviding

    package private(set) var isButtonLabel = false

    package var forButtonLabel: Self {
        var copy = self
        copy.isButtonLabel = true
        return copy
    }

    public init(selected: Set<String>, allowed: Set<String>, buttons: some AgentButtonProviding) {
        self.selected = selected
        self.allowed = allowed
        self.buttons = buttons
    }

    public func isSelected(_ flag: String) -> Bool {
        selected.contains(flag)
    }

    @MainActor
    public func button<Label: View>(for action: String, @ViewBuilder label: () -> Label) -> Button<Label>? {
        guard !isButtonLabel, allowed.contains(action) else {
            return nil
        }
        return buttons.button(for: action, label: label)
    }

    public static func local(
        selected: Set<String>,
        allowed: Set<String>,
        perform: @escaping @MainActor @Sendable (String) -> Void,
    ) -> Self {
        Self(selected: selected, allowed: allowed, buttons: LocalButtons(perform: perform))
    }
}
