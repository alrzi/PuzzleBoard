// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "background", description: "Apply a subtle tinted background.")
public nonisolated struct Background<Token: ColorToken>: UIModifier {
    public let color: Token

    public init(color: Token) {
        self.color = color
    }

    @MainActor
    public func body(content: Content) -> some View {
        content.background(color.color.opacity(0.12))
    }
}
