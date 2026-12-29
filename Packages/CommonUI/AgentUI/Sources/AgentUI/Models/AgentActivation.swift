// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// One host action for the entire label subtree.
public struct AgentActivation: Sendable {
    public let action: String
    public let label: String?

    public init(action: String, label: String?) {
        self.action = action
        self.label = label
    }
}
