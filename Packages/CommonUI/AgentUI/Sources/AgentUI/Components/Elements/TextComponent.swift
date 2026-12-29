// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "text", description: "A label, title, emoji or number.")
public struct TextComponent<Token: ColorToken>: NativeUIComponent {
    public enum Weight: String, CaseIterable, Generable {
        case regular
        case medium
        case semibold
        case bold
        case heavy

        var fontWeight: Font.Weight {
            switch self {
            case .regular: .regular
            case .medium: .medium
            case .semibold: .semibold
            case .bold: .bold
            case .heavy: .heavy
            }
        }
    }

    public let value: String
    @Guide(.minimum(10), .maximum(72))
    public let size: Double?
    public let weight: Weight?
    public let color: Token?
    @Guide(.minimum(1), .maximum(8))
    public let lines: Int?

    public var body: some View {
        if size == nil, weight == nil, color == nil, lines == nil {
            Text(verbatim: value).fixedSize(horizontal: false, vertical: true)
        }
        else {
            Text(verbatim: value)
                .font(.system(size: size ?? 15, weight: weight?.fontWeight ?? .regular, design: .rounded))
                .foregroundStyle(color?.color ?? .primary)
                .monospacedDigit()
                .lineLimit(lines ?? 2)
                .minimumScaleFactor(0.75)
        }
    }

    public init(value: String, size: Double?, weight: Weight?, color: Token?, lines: Int?) {
        self.value = value
        self.size = size
        self.weight = weight
        self.color = color
        self.lines = lines
    }

    @MainActor
    public func render(node: Node<some NativeComponentSet>, actions: AgentActions?) -> some View {
        body.padding(node.labelInsets(actions: actions))
    }
}
