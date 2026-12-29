// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Charts
import SwiftUI

@Component(
    name: "columnChart",
    description: "Compare a few categories with vertical columns. Use short distinct labels and one unit.",
)
package struct ColumnChart: NativeUIComponent {
    package let title: String
    @Guide(.minCount(2), .maxCount(7))
    package let values: [ChartPoint]

    package var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            AnalyticsHeading(title: title)
            ColumnChartPlot(values: values)
        }
    }

    package init(title: String, values: [ChartPoint]) throws {
        try values.validateCategories(at: UIPath(Field.values))
        self.title = title
        self.values = values
    }
}

private struct ColumnChartPlot: View {
    @ScaledMetric(relativeTo: .caption)
    private var labelWidth: CGFloat = 52
    @ScaledMetric(relativeTo: .caption)
    private var plotHeight: CGFloat = 170
    @ScaledMetric(relativeTo: .subheadline)
    private var axisPadding: CGFloat = 20
    let values: [ChartPoint]

    var body: some View {
        ScrollView(.horizontal) {
            Chart(values.indices, id: \.self) { index in
                let point = values[index]
                BarMark(
                    x: .value("Category", String(index)),
                    y: .value("Value", point.value),
                    width: .ratio(0.56),
                )
                .cornerRadius(5)
                .annotation(position: point.value < 0 ? .bottom : .top, spacing: 4) {
                    Text(point.value, format: .number)
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(.primary)
                }
                .accessibilityLabel(Text(verbatim: point.label))
                .accessibilityValue(Text(point.value, format: .number))
            }
            .chartXAxis {
                AxisMarks { axis in
                    if let key = axis.as(String.self), let index = Int(key), values.indices.contains(index) {
                        AxisValueLabel(centered: true) {
                            Text(verbatim: values[index].label)
                                .font(.caption)
                        }
                    }
                }
            }
            .chartYAxis(.hidden)
            .chartYScale(range: .plotDimension(padding: axisPadding))
            .containerRelativeFrame(.horizontal) { width, _ in
                max(width, labelWidth * CGFloat(values.count))
            }
            .frame(height: plotHeight)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
