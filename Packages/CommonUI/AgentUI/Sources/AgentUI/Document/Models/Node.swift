// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct Node<Components: NativeComponentSet>: Sendable {
    public var component: Components
    public var slots: [String: [Self]]
    public var modifiers: [Components.Style]

    public var content: [Self] {
        get { slots["content"] ?? [] }
        set { slots["content"] = newValue }
    }

    public init(component: Components, slots: [String: [Self]], modifiers: [Components.Style]) {
        self.component = component
        self.slots = slots
        self.modifiers = modifiers
    }

    @MainActor
    public func isVisible(in actions: AgentActions?) -> Bool {
        modifiers.allSatisfy { $0.modifier?.isVisible(in: actions) != false }
    }
}
