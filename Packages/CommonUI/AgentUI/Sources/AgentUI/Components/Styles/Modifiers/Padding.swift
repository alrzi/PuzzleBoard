// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "padding", description: "Add equal space on all sides, in points.")
public nonisolated struct Padding: UIModifier {
    @Guide(.minimum(0), .maximum(80))
    public let value: Double

    public init(value: Double) {
        self.value = value
    }

    @MainActor
    public func body(content: Content) -> some View {
        content.padding(value)
    }
}
