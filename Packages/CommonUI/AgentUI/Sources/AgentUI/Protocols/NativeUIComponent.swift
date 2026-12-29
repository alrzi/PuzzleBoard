// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

/// A component whose body is a SwiftUI view.
public protocol NativeUIComponent: UIElement {
    associatedtype Body: View
    associatedtype RenderedBody: View

    @MainActor @ViewBuilder var body: Body { get }

    @MainActor
    func render(actions: AgentActions?) -> RenderedBody
}

public extension NativeUIComponent {
    @MainActor
    func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> RenderedBody {
        render(actions: actions)
    }

    @MainActor
    func render(actions: AgentActions?) -> Body {
        body
    }
}
