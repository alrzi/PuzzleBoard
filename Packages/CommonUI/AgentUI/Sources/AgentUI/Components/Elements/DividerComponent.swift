// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "divider", description: "Horizontal or vertical rule between groups of content.")
public struct DividerComponent<Token: ColorToken>: NativeUIComponent {
    public enum Axis: String, CaseIterable, Generable {
        case vertical
        case horizontal
    }

    public let axis: Axis?
    public let color: Token?
    @Guide(.minimum(0.5), .maximum(12))
    public let thickness: Double?

    public var body: some View {
        let width = CGFloat(thickness ?? 1)
        Rectangle()
            .fill(color?.color ?? Color.secondary.opacity(0.3))
            .frame(width: axis == .vertical ? width : nil, height: axis == .vertical ? nil : width)
            .accessibilityHidden(true)
    }
}
