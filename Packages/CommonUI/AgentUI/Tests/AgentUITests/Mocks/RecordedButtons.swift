// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@MainActor
final class RecordedButtons: AgentButtonProviding {
    private(set) var names: [String] = []

    func button<Label: View>(for action: String, @ViewBuilder label: () -> Label) -> Button<Label> {
        names.append(action)
        return Button {} label: { label() }
    }
}
