// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(
    name: "progress",
    description: "A bar or ring from zero to total. Place a text or symbol over it with layers.",
)
public struct GaugeComponent<Token: ColorToken>: NativeUIComponent {
    public enum Style: String, CaseIterable, Generable {
        case bar
        case ring
    }

    public let value: Double
    @Guide(.minimum(0.000001))
    public let total: Double
    public let style: Style?
    public let color: Token?
    @Guide(.minimum(1), .maximum(20))
    public let thickness: Double?
    @Guide(.minimum(20), .maximum(124))
    public let diameter: Double?
    public let label: String?

    public var body: some View {
        let fraction = min(1, max(0, value / total))
        let tint = color?.color ?? Color.accentColor
        let width = thickness ?? 6
        Group {
            if style == .ring {
                ZStack {
                    Circle().strokeBorder(tint.opacity(0.16), lineWidth: width)
                    Circle()
                        .inset(by: width / 2)
                        .trim(from: 0, to: fraction)
                        .stroke(tint, style: StrokeStyle(lineWidth: width, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: diameter ?? 72, height: diameter ?? 72)
            }
            else {
                Capsule()
                    .fill(tint.opacity(0.16))
                    .overlay(alignment: .leading) {
                        Capsule().fill(tint).scaleEffect(x: fraction, y: 1, anchor: .leading)
                    }
                    .frame(height: width)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: label ?? ""))
        .accessibilityValue(Text(fraction, format: .percent))
    }
}
