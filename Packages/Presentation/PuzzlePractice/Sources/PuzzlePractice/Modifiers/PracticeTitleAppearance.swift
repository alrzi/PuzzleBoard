// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeTitleAppearance: ViewModifier {
    static let glowOutset: CGFloat = 15

    @Environment(\.boardPalette)
    private var palette

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    let phase: PracticeControlsModel.TitlePhase

    func body(content: Content) -> some View {
        let hasStarted = phase != .waiting
        let cornerRadius: CGFloat = 16
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                if !reduceMotion {
                    PracticeTitleGlow(accent: palette.accent, cornerRadius: cornerRadius, progress: hasStarted ? 1 : 0)
                        .animation(.timingCurve(0.26, 0.35, 0.46, 1, duration: 0.86), value: hasStarted)
                        .opacity(phase == .appearing ? 1 : 0)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                shape.fill(BoardPalette.panel)
                shape.strokeBorder(.primary.opacity(0.10), lineWidth: 1)
            }
    }
}

private struct PracticeTitleGlow: View, Animatable {
    let accent: Color
    let cornerRadius: CGFloat
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let outset = PracticeTitleAppearance.glowOutset
        Canvas { context, size in
            guard progress > 0, progress < 1 else {
                return
            }
            let card = CGRect(origin: .zero, size: size).insetBy(dx: outset, dy: outset)
            let radius = min(cornerRadius, card.width / 2, card.height / 2)
            let origin = CGPoint(x: card.minX, y: card.maxY - radius)
            let track = Path { path in
                path.move(to: origin)
                path.addArc(
                    tangent1End: CGPoint(x: card.minX, y: card.minY),
                    tangent2End: CGPoint(x: card.midX, y: card.minY),
                    radius: radius,
                )
                path.addArc(
                    tangent1End: CGPoint(x: card.maxX, y: card.minY),
                    tangent2End: CGPoint(x: card.maxX, y: card.maxY),
                    radius: radius,
                )
                path.addLine(to: CGPoint(x: card.maxX, y: card.maxY - radius))
            }
            let trailLength: CGFloat = 0.42
            let head = progress * (1 + trailLength)
            let tail = max(0, head - trailLength)
            let trail = track.trimmedPath(from: tail, to: min(1, head))
            let start = tail == 0 ? origin : track.trimmedPath(from: 0, to: tail).currentPoint ?? origin
            guard let end = trail.currentPoint else {
                return
            }
            let light = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [.clear, accent.opacity(0.65), accent, accent.opacity(0.15)]),
                startPoint: start,
                endPoint: end,
            )
            context.opacity = min(1, progress * 10, (1 - progress) * 4)
            context.addFilter(.hueRotation(.degrees(Double(progress - 0.5) * 24)))
            context.drawLayer { halo in
                halo.addFilter(.blur(radius: 5))
                halo.stroke(trail, with: light, style: StrokeStyle(lineWidth: 13, lineCap: .round))
            }
            context.addFilter(.blur(radius: 1.8))
            context.stroke(trail, with: light, style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        .padding(-outset)
    }
}
