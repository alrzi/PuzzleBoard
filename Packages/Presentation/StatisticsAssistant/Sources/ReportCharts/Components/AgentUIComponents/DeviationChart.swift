// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "deviationChart",
    description: "Compare disjoint groups against their weighted average, e.g. error rates by thinking time. Include every observed group once.",
)
package struct DeviationChart: NativeUIComponent, InteractiveElement {
    package let title: String
    package let averageLabel: String
    @Guide(.description("Localized abbreviation for percentage points."))
    package let unit: String
    package let favorable: Trend.Favorable?
    @Guide(.minCount(2), .maxCount(12))
    package let values: [RateGroup]

    package var average: Double {
        values.reduce(0.0) { $0 + Double($1.rate.count) } / values.reduce(0.0) { $0 + Double($1.rate.total) }
    }

    package var body: some View {
        DeviationRows(chart: self)
    }

    package init(
        title: String,
        averageLabel: String,
        unit: String,
        favorable: Trend.Favorable?,
        values: [RateGroup],
    ) throws {
        guard (2...12).contains(values.count), Set(values.map(\.label)).count == values.count else {
            throw UIIssue(path: UIPath(Field.values), reason: .distinctGroups)
        }
        for (index, row) in values.enumerated() {
            try row.rate.validate(at: UIPath(Field.values)[index].appending(RateGroup.Field.rate))
        }
        self.title = title
        self.averageLabel = averageLabel
        self.unit = unit
        self.favorable = favorable
        self.values = values
    }
}
