// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Charts
import SwiftUI

@Component(
    name: "sparkline",
    description: "Compact trend next to a metric. Supply 2 to 120 equally spaced observations in order.",
)
package struct Sparkline: NativeUIComponent {
    @Guide(.description("Describe the metric, units and time range for accessibility."))
    package let title: String
    @Guide(.minCount(2), .maxCount(120))
    package let values: [Double]

    package var body: some View {
        Chart(values.indices, id: \.self) { index in
            LineMark(
                x: .value("Index", index),
                y: .value("Value", values[index]),
            )
            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            if index == values.indices.last {
                PointMark(
                    x: .value("Index", index),
                    y: .value("Value", values[index]),
                )
                .symbolSize(32)
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXScale(range: .plotDimension(padding: 5))
        .chartYScale(range: .plotDimension(padding: 5))
        .frame(minWidth: 64, idealWidth: 108, maxWidth: .infinity, minHeight: 44, maxHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: title))
        .modifier(SeriesAccessibility(values: values))
    }

    package init(title: String, values: [Double]) {
        self.title = title
        self.values = values
    }
}
