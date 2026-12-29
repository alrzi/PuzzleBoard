// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

enum KnightGlyph {
    static let spark = Path { path in
        path.move(to: CGPoint(x: 0, y: -1))
        for point in [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: -1, y: 0), CGPoint(x: 0, y: -1)] {
            path.addQuadCurve(to: point, control: .zero)
        }
    }

    private static let head = Path { path in
        path.move(to: CGPoint(x: -10, y: 8))
        path.addCurve(
            to: CGPoint(x: -4, y: -12.5),
            control1: CGPoint(x: -13.5, y: 1),
            control2: CGPoint(x: -11, y: -9),
        )
        path.addLine(to: CGPoint(x: -4.5, y: -16))
        path.addLine(to: CGPoint(x: 0.5, y: -14.3))
        path.addLine(to: CGPoint(x: 4.2, y: -16))
        path.addLine(to: CGPoint(x: 5.2, y: -10.6))
        path.addLine(to: CGPoint(x: 12.4, y: -2.3))
        path.addQuadCurve(to: CGPoint(x: 9, y: 3), control: CGPoint(x: 13, y: 2.3))
        path.addLine(to: CGPoint(x: 3, y: -0.2))
        path.addCurve(
            to: CGPoint(x: 8.5, y: 8),
            control1: CGPoint(x: -1.5, y: 2),
            control2: CGPoint(x: 6.1, y: 3.4),
        )
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: -11.7, y: 10, width: 23, height: 4), cornerSize: CGSize(width: 2, height: 2))
    }

    static func draw(in context: inout GraphicsContext, at point: CGPoint, accent: Color) {
        context.translateBy(x: point.x, y: point.y)
        let outline = GraphicsContext.Shading.color(BoardPalette.panel)
        context.stroke(head, with: outline, style: StrokeStyle(lineWidth: 5, lineJoin: .round))
        context.fill(head, with: .color(accent))
        context.fill(Path(ellipseIn: CGRect(x: 2.6, y: -8.3, width: 2.5, height: 2.5)), with: outline)
    }
}
