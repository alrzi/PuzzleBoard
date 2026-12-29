// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

/// The host decides how to dispatch a permitted action. The component supplies the label.
public protocol AgentButtonProviding: Sendable {
    @MainActor
    func button<Label: View>(for action: String, @ViewBuilder label: () -> Label) -> Button<Label>
}
