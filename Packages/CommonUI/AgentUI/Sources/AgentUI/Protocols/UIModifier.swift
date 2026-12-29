// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public protocol UIModifier: UIConfigurable, ViewModifier {
    nonisolated var activation: AgentActivation? { get }

    @MainActor
    func isVisible(in actions: AgentActions?) -> Bool
}

public extension UIModifier {
    nonisolated var activation: AgentActivation? {
        nil
    }

    @MainActor
    func isVisible(in actions: AgentActions?) -> Bool {
        true
    }
}
