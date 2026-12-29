// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "shape", description: "A filled shape or an outline when stroke is set. Size it with frame.")
public struct ShapeComponent<Token: ColorToken>: NativeUIComponent {
    public enum Kind: String, CaseIterable, Generable {
        case circle
        case rectangle
        case capsule
    }

    public let kind: Kind
    public let color: Token?
    @Guide(.minimum(0), .maximum(80))
    public let radius: Double?
    @Guide(.minimum(0.5), .maximum(20))
    public let stroke: Double?

    public var body: some View {
        Group {
            switch kind {
            case .circle: PaintedShape(shape: Circle(), stroke: stroke)
            case .rectangle: PaintedShape(shape: RoundedRectangle(cornerRadius: radius ?? 0), stroke: stroke)
            case .capsule: PaintedShape(shape: Capsule(), stroke: stroke)
            }
        }
        .foregroundStyle(color?.color ?? .accentColor)
        .accessibilityHidden(true)
    }
}

private struct PaintedShape<Figure: InsettableShape>: View {
    let shape: Figure
    let stroke: Double?

    var body: some View {
        if let stroke {
            shape.strokeBorder(lineWidth: stroke)
        }
        else {
            shape.fill()
        }
    }
}
