// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "cornerRadius", description: "Clip the current result to a rounded rectangle.")
public nonisolated struct CornerRadius: UIModifier {
    @Guide(.minimum(0), .maximum(80))
    public let value: Double

    public init(value: Double) {
        self.value = value
    }

    @MainActor
    public func body(content: Content) -> some View {
        content.clipShape(RoundedRectangle(cornerRadius: value))
    }
}
