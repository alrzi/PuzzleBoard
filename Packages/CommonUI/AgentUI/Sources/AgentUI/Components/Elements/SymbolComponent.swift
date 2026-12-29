// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "symbol", description: "SF Symbol by name. Supply a localized label if it conveys information.")
public struct SymbolComponent<Token: ColorToken>: NativeUIComponent {
    public let name: String
    @Guide(.minimum(10), .maximum(100))
    public let size: Double?
    public let color: Token?
    public let label: String?

    public var body: some View {
        Image(systemName: name)
            .font(.system(size: size ?? 20, weight: .semibold))
            .foregroundStyle(color?.color ?? .primary)
            .accessibilityLabel(Text(verbatim: label ?? ""), isEnabled: label != nil)
    }

    @MainActor
    public func render(actions: AgentActions?) -> some View {
        body.accessibilityHidden(label == nil && actions?.isButtonLabel != true)
    }
}
