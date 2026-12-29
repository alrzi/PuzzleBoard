// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Charts
import SwiftUI

@Component(
    name: "barChart",
    description: "Compare categories. Provide distinct labels and values in the same unit, in the desired order.",
)
package struct BarChart: NativeUIComponent {
    private var domain: ClosedRange<Double> {
        var lower = 0.0
        var upper = 0.0
        for point in values {
            lower = min(lower, point.value)
            upper = max(upper, point.value)
        }
        return lower...(lower == upper ? 1 : upper)
    }

    package let title: String
    @Guide(.minCount(1), .maxCount(24))
    package let values: [ChartPoint]

    package var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            AnalyticsHeading(title: title)
            let scale = domain
            ForEach(values.indices, id: \.self) { index in
                BarRow(point: values[index], domain: scale)
            }
        }
    }

    package init(title: String, values: [ChartPoint]) throws {
        try values.validateCategories(at: UIPath(Field.values))
        self.title = title
        self.values = values
    }
}
