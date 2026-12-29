// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct BoardHintOverlay: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @State private var animationStart = Date.now
    @State private var settled = true

    let hint: BoardHint
    let layout: BoardLayout

    var body: some View {
        if hint != .hidden {
            TimelineView(.animation(minimumInterval: 1 / 24, paused: reduceMotion || settled)) { timeline in
                Canvas { context, _ in
                    let elapsed = timeline.date.timeIntervalSince(animationStart)
                    let phase = settled || reduceMotion ? 1 : min(max(0, elapsed), 1)
                    switch hint {
                    case .hidden:
                        break

                    case let .origin(square), let .result(square):
                        let point = layout.center(of: square)
                        let pulse = sin(phase * .pi)
                        let size = layout.cell * (0.85 + 0.09 * pulse)
                        let rect = CGRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)
                        let ring = Path(roundedRect: rect, cornerRadius: layout.cell * 0.16)
                        context.stroke(ring, with: .color(BoardPalette.ink), lineWidth: 5)
                        context.stroke(ring, with: .color(palette.hint), lineWidth: 3)

                    case let .route(squares):
                        let points = squares.map(layout.center(of:))
                        drawRoute(points, context: context, phase: phase)
                    }
                }
            }
            .task(id: hint) {
                animationStart = .now
                if case .result = hint {
                    settled = true
                    return
                }
                settled = reduceMotion
                if !reduceMotion {
                    try? await Task.sleep(for: .seconds(1))
                    if !Task.isCancelled {
                        settled = true
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func drawRoute(_ points: [CGPoint], context: GraphicsContext, phase: Double) {
        guard let start = points.first, let end = points.last, points.count > 1 else {
            return
        }
        let width = max(2.5, layout.cell * 0.095)
        var line = Path()
        line.move(to: start)
        for point in points.dropFirst() {
            line.addLine(to: point)
        }
        let previous = points[points.count - 2]
        let angle = atan2(end.y - previous.y, end.x - previous.x)
        let wing = layout.cell * 0.30
        line.move(to: CGPoint(x: end.x - wing * cos(angle - 0.54), y: end.y - wing * sin(angle - 0.54)))
        line.addLine(to: end)
        line.addLine(to: CGPoint(x: end.x - wing * cos(angle + 0.54), y: end.y - wing * sin(angle + 0.54)))
        context.stroke(
            line,
            with: .color(BoardPalette.ink.opacity(0.88)),
            style: StrokeStyle(lineWidth: width + 2.5, lineCap: .round, lineJoin: .round),
        )
        context.stroke(
            line,
            with: .color(palette.hint),
            style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round),
        )

        let position = min(phase * 1.20, 1) * Double(points.count - 1)
        let index = min(Int(position), points.count - 2)
        let fraction = position - Double(index)
        let from = points[index]
        let to = points[index + 1]
        let cursor = reduceMotion ? start : CGPoint(
            x: from.x + (to.x - from.x) * fraction,
            y: from.y + (to.y - from.y) * fraction,
        )
        let radius = width * 1.1
        let disc = Path(ellipseIn: CGRect(
            x: cursor.x - radius,
            y: cursor.y - radius,
            width: radius * 2,
            height: radius * 2,
        ))
        context.fill(disc, with: .color(BoardPalette.ivory))
        context.stroke(disc, with: .color(BoardPalette.ink), lineWidth: 1.3)
    }
}
