// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PuzzleCatalogDownloadIcon: View {
    @ScaledMetric(relativeTo: .body)
    private var diameter = 48.0

    let progress: CGFloat
    let accent: Color

    var body: some View {
        let size = min(diameter, 80)
        let line = size * 0.06
        ZStack {
            Circle().strokeBorder(accent.opacity(0.18), lineWidth: line)
            Circle()
                .inset(by: line / 2)
                .trim(from: 0, to: progress)
                .stroke(accent, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Circle().fill(accent).padding(size * 0.12)
            PuzzleCatalogCylinder(progress: progress, accent: accent)
                .frame(width: size * 0.36, height: size * 0.46)
        }
        .frame(width: size, height: size)
        .animation(.linear(duration: 0.2), value: progress)
        .accessibilityHidden(true)
    }
}

private struct PuzzleCatalogCylinder: View, Animatable {
    var progress: CGFloat
    let accent: Color

    nonisolated var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height
            let cap = height * 0.15
            let line = width * 0.095
            let ink = GraphicsContext.Shading.color(BoardPalette.panel)
            var outline = Path()
            outline.move(to: CGPoint(x: 0, y: cap))
            outline.addCurve(
                to: CGPoint(x: width, y: cap),
                control1: CGPoint(x: 0, y: -cap / 3),
                control2: CGPoint(x: width, y: -cap / 3),
            )
            outline.addLine(to: CGPoint(x: width, y: height - cap))
            outline.addCurve(
                to: CGPoint(x: 0, y: height - cap),
                control1: CGPoint(x: width, y: height + cap / 3),
                control2: CGPoint(x: 0, y: height + cap / 3),
            )
            outline.closeSubpath()
            var dividers = Path()
            for y in [cap, height / 2] {
                dividers.move(to: CGPoint(x: 0, y: y))
                dividers.addCurve(
                    to: CGPoint(x: width, y: y),
                    control1: CGPoint(x: 0, y: y + cap * 4 / 3),
                    control2: CGPoint(x: width, y: y + cap * 4 / 3),
                )
            }
            context.stroke(dividers, with: ink, lineWidth: line)
            context.drawLayer { layer in
                let fill = CGRect(x: 0, y: height * (1 - progress), width: width, height: height * progress)
                layer.clip(to: Path(fill))
                layer.fill(outline, with: ink)
                layer.stroke(dividers, with: .color(accent), lineWidth: line)
            }
            context.stroke(outline, with: ink, lineWidth: line)
        }
    }
}
