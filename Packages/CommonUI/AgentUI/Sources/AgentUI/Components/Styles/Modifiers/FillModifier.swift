// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "fill", description: "Background color with optional opacity. Apply cornerRadius after fill.")
public nonisolated struct FillModifier<Token: ColorToken>: UIModifier {
    public let color: Token
    @Guide(.minimum(0), .maximum(1))
    public let opacity: Double?

    @MainActor
    public func body(content: Content) -> some View {
        content.background(color.color.opacity(opacity ?? 1))
    }
}
