// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(name: "plot", description: "A tiny line or bar series. Add separate text for titles and units.")
package struct PlotComponent: NativeUIComponent {
    package enum Style: String, CaseIterable, Generable {
        case line
        case bars
    }

    @Guide(.minCount(2), .maxCount(48))
    package let values: [Double]
    package let style: Style?
    package let color: StatisticsColor?
    @Guide(.minimum(8), .maximum(124))
    package let height: Double?
    package let label: String

    package var body: some View {
        let plot = PlotShape(values: values, bars: style == .bars)
        Group {
            if values.allSatisfy({ $0 == 0 }) {
                Rectangle().frame(height: 2)
            }
            else if style == .bars {
                plot.fill()
            }
            else {
                plot.stroke(style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
        .foregroundStyle(color?.color ?? .accentColor)
        .frame(height: height ?? 32)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: label))
        .modifier(SeriesAccessibility(values: values))
    }
}

private struct PlotShape: Shape {
    let values: [Double]
    let bars: Bool

    func path(in rect: CGRect) -> Path {
        let lower = min(0, values.min() ?? 0)
        let upper = max(0, values.max() ?? 0)
        let range = upper - lower
        guard range.isFinite, range > 0, values.count > 1 else {
            return Path()
        }
        let step = rect.width / Double(bars ? values.count : values.count - 1)
        let baseline = rect.minY + upper / range * rect.height
        return Path { path in
            for (index, value) in values.enumerated() {
                let x = rect.minX + Double(index) * step
                let y = rect.minY + (upper - value) / range * rect.height
                if bars {
                    let bar = CGRect(
                        x: x + step * 0.12,
                        y: min(y, baseline),
                        width: step * 0.76,
                        height: abs(y - baseline),
                    )
                    path.addRoundedRect(in: bar, cornerSize: CGSize(width: 2, height: 2))
                }
                else if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                }
                else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
    }
}
