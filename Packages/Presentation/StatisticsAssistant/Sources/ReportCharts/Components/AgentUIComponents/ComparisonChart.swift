// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "comparisonChart",
    description: "Compare the same rate for each category across two comparable periods. Supply exact counts and totals.",
)
package struct ComparisonChart: NativeUIComponent, InteractiveElement {
    package let title: String
    package let beforeLabel: String
    package let afterLabel: String
    @Guide(.description("Localized abbreviation for percentage points."))
    package let unit: String
    package let favorable: Trend.Favorable?
    @Guide(.minCount(1), .maxCount(8))
    package let values: [RateComparison]

    package var body: some View {
        ComparisonRows(chart: self)
    }

    package init(
        title: String,
        beforeLabel: String,
        afterLabel: String,
        unit: String,
        favorable: Trend.Favorable?,
        values: [RateComparison],
    ) throws {
        guard beforeLabel != afterLabel, (1...8).contains(values.count),
              Set(values.map(\.label)).count == values.count
        else {
            throw UIIssue(path: UIPath(Field.values), reason: .distinctPeriods)
        }
        for (index, row) in values.enumerated() {
            try row.before.validate(at: UIPath(Field.values)[index].appending(RateComparison.Field.before))
            try row.after.validate(at: UIPath(Field.values)[index].appending(RateComparison.Field.after))
        }
        self.title = title
        self.beforeLabel = beforeLabel
        self.afterLabel = afterLabel
        self.unit = unit
        self.favorable = favorable
        self.values = values
    }
}
