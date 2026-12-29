// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

/// A closed set of native components known to the SwiftUI view tree.
public protocol NativeComponentSet: Sendable {
    associatedtype Body: View
    associatedtype Style: NativeModifierSet

    static var componentTypes: [any UIElement.Type] { get }
    static var includedLeafTypes: [any UIElement.Type] { get }

    var element: any UIElement { get }

    init?(_ element: any UIElement)

    @MainActor
    func render(node: Node<Self>, actions: AgentActions?) -> Body
}

public extension NativeComponentSet {
    static var includedLeafTypes: [any UIElement.Type] {
        []
    }

    @MainActor var body: Body {
        renderLeaf(actions: nil)
    }

    @MainActor
    func renderLeaf(actions: AgentActions?) -> Body {
        render(node: Node(component: self, slots: [:], modifiers: []), actions: actions)
    }
}
