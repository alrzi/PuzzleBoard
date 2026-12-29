// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// A component with its own controls, independent of named document actions.
public protocol InteractiveElement: UIElement {}

public extension InteractiveElement {
    var isInteractive: Bool {
        true
    }
}
