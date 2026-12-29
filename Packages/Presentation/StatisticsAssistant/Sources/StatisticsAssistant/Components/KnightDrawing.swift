// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct KnightDrawing {
    let frame: KnightFrame
    let palette: BoardPalette

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let scale = min(size.width / 160, size.height / 192)
        context.translateBy(x: size.width / 2 - 80 * scale, y: size.height / 2 - 96 * scale)
        context.scaleBy(x: scale, y: scale)
        drawBoard(in: &context)
        switch frame.chart {
        case .columns: break
        case .line: drawLine(in: &context, points: frame.columns)
        case .donut: drawRing(in: &context, points: frame.columns)
        }
        drawSparks(in: &context)
        KnightGlyph.draw(in: &context, at: frame.knight, accent: palette.accent)
    }

    private func drawBoard(in context: inout GraphicsContext) {
        let trace = frame.trace
        for (step, square) in frame.path.enumerated() {
            let center = frame.center(square)
            let delay = square.x * 0.07
            let open = frame.progress(from: 1.96 + delay, duration: 0.51)
            let close = frame.progress(from: 4 + delay, duration: 0.54)
            let morph = open * (1 - close)
            let landed = frame.progress(from: frame.landing(step), duration: 0.15)
            let height = 30 + 34 * (3 - square.y)
            let width = 30 - 4 * morph
            let x = center.x - width / 2
            let top = 174 - height
            let shade = palette.accent.opacity(1 - square.y * 0.19)
            let alpha: Double = switch frame.chart {
            case .columns: 1
            case .line: 1 - trace * 0.82
            case .donut: 1 - morph
            }
            context.opacity = alpha
            if morph > 0.75 {
                let rect = CGRect(x: x, y: top, width: width, height: height)
                context.opacity = alpha * (morph - 0.75) * 4
                context.fill(Path(roundedRect: rect, cornerRadius: 6), with: .color(shade))
            }
            guard morph < 1 else {
                continue
            }
            let rowHeight = height / 4
            let tileHeight = 30 + (rowHeight - 30) * morph
            let tileOpacity = alpha * min(1, (1 - morph) * 4)
            for row in 0..<4 {
                let y = CGFloat(row)
                let origin = 30 + y * 34
                let destination = top + y * rowHeight
                let rect = CGRect(
                    x: x,
                    y: origin + (destination - origin) * morph,
                    width: width,
                    height: tileHeight,
                )
                let isDark = (row + Int(square.x)).isMultiple(of: 2)
                let base = isDark ? 0.16 : 0.46
                let light = square.y == y ? landed * (1 - close) * 0.34 : 0
                context.opacity = tileOpacity
                let tile = Path(roundedRect: rect, cornerRadius: 5 - 2 * morph)
                context.fill(tile, with: .color(palette.accent.opacity(base + light)))
                if morph > 0 {
                    context.opacity *= morph
                    context.fill(tile, with: .color(shade))
                }
            }
        }
        context.opacity = 1
    }

    private func drawLine(in context: inout GraphicsContext, points: [CGPoint]) {
        guard frame.trace > 0 else {
            return
        }
        let path = Path { line in
            for (index, square) in points.enumerated() {
                let point = CGPoint(x: frame.center(square).x, y: 42 + 34 * square.y)
                if index == 0 {
                    line.move(to: point)
                }
                else {
                    line.addLine(to: point)
                }
            }
        }
        let visible = path.trimmedPath(from: 0, to: frame.trace)
        context.opacity = min(1, frame.trace * 4)
        context.stroke(
            visible,
            with: .color(palette.accent),
            style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round),
        )
        if let tip = visible.currentPoint {
            let dot = Path(ellipseIn: CGRect(x: tip.x - 5, y: tip.y - 5, width: 10, height: 10))
            context.fill(dot, with: .color(.orange))
            context.stroke(dot, with: .color(BoardPalette.panel), lineWidth: 2)
        }
        context.opacity = 1
    }

    private func drawRing(in context: inout GraphicsContext, points: [CGPoint]) {
        guard frame.trace > 0 else {
            return
        }
        let total = points.reduce(0.0) { $0 + 4 - $1.y }
        var angle = -90.0
        for square in points {
            let next = angle + 360 * (4 - square.y) / total
            let end = min(next - 2, -90 + 360 * frame.trace)
            if end > angle + 2 {
                var arc = Path()
                arc.addArc(
                    center: CGPoint(x: 80, y: 96),
                    radius: 52,
                    startAngle: .degrees(angle + 2),
                    endAngle: .degrees(end),
                    clockwise: false,
                )
                context.stroke(arc, with: .color(palette.accent.opacity(1 - square.y * 0.21)), lineWidth: 24)
            }
            angle = next
        }
    }

    private func drawSparks(in context: inout GraphicsContext) {
        let offsets = [CGPoint(x: -22, y: -1), CGPoint(x: -10, y: -15), CGPoint(x: 21, y: 5)]
        for (index, offset) in offsets.enumerated() {
            let phase = frame.progress(from: 2.85 + Double(index) * 0.13, duration: 0.9)
            guard phase > 0, phase < 1 else {
                continue
            }
            var spark = context
            spark.translateBy(x: frame.knight.x + offset.x, y: frame.knight.y + offset.y)
            let radius = sin(.pi * phase) * (index == 0 ? 6 : 4)
            spark.scaleBy(x: radius, y: radius)
            spark.fill(KnightGlyph.spark, with: .color(.orange))
        }
    }
}
