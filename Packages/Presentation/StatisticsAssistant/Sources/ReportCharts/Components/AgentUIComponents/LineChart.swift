// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Charts
import SwiftUI

@Component(
    name: "lineChart",
    description: "Show a trend. Supply equally spaced observations in chronological order with short labels.",
)
package struct LineChart: NativeUIComponent {
    private var ticks: [Int] {
        let step = max(1, (values.count + 2) / 4)
        return Array(stride(from: 0, to: values.count, by: step))
    }

    package let title: String
    @Guide(.minCount(2), .maxCount(120))
    package let values: [ChartPoint]

    package var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AnalyticsHeading(title: title)
            LineChartPlot(values: values, ticks: ticks)
        }
    }

    package init(title: String, values: [ChartPoint]) {
        self.title = title
        self.values = values
    }
}

private struct LineChartPlot: View {
    @ScaledMetric(relativeTo: .caption)
    private var labelWidth: CGFloat = 52
    @ScaledMetric(relativeTo: .caption)
    private var plotHeight: CGFloat = 170
    let values: [ChartPoint]
    let ticks: [Int]

    var body: some View {
        ScrollView(.horizontal) {
            Chart(values.indices, id: \.self) { index in
                LineMark(
                    x: .value("Index", index),
                    y: .value("Value", values[index].value),
                )
                .symbol(.circle)
                .accessibilityLabel(Text(verbatim: values[index].label))
                .accessibilityValue(Text(values[index].value, format: .number))
            }
            .chartXAxis {
                AxisMarks(values: ticks) { axis in
                    if let index = axis.as(Int.self), values.indices.contains(index) {
                        AxisValueLabel {
                            Text(verbatim: values[index].label)
                        }
                    }
                }
            }
            .chartXScale(range: .plotDimension(padding: 12))
            .containerRelativeFrame(.horizontal) { width, _ in
                max(width, labelWidth * CGFloat(ticks.count))
            }
            .frame(height: plotHeight)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
