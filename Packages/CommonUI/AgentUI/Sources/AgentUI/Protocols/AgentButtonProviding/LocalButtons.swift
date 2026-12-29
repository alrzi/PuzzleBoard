// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct LocalButtons: AgentButtonProviding {
    let perform: @MainActor @Sendable (String) -> Void

    @MainActor
    func button<Label: View>(for action: String, @ViewBuilder label: () -> Label) -> Button<Label> {
        Button { perform(action) } label: { label() }
    }
}
