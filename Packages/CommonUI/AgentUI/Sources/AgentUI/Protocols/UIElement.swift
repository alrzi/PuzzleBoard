// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol UIElement: UIConfigurable {
    /// Intrinsic controls. The catalog tracks named action properties separately.
    var isInteractive: Bool { get }
}

public extension UIElement {
    var isInteractive: Bool {
        false
    }
}
