// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Charts
import SwiftUI

@Component(
    name: "donutChart",
    description: "Parts of one total. Use 2 to 6 distinct categories in one unit, nonnegative amounts and a positive total.",
)
package struct DonutChart: NativeUIComponent {
    private static let palette: [Color] = [.teal, .indigo, .orange, .pink, .blue, .purple]

    package let title: String
    @Guide(.minCount(2), .maxCount(6))
    package let values: [ChartPoint]

    package var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            AnalyticsHeading(title: title)
            let colors = Self.palette
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) {
                    DonutRing(values: values, palette: colors)
                    DonutLegend(values: values, palette: colors)
                }
                VStack(spacing: 16) {
                    DonutRing(values: values, palette: colors)
                    DonutLegend(values: values, palette: colors)
                }
            }
        }
    }

    package init(title: String, values: [ChartPoint]) throws {
        guard (2...Self.palette.count).contains(values.count) else {
            throw UIIssue(path: UIPath(Field.values), reason: .sliceCount)
        }
        try values.validateCategories(at: UIPath(Field.values))
        if let index = values.firstIndex(where: { $0.value < 0 || !$0.value.isFinite }) {
            throw UIIssue(
                path: UIPath(Field.values)[index].appending(ChartPoint.Field.value),
                reason: .nonnegativeAmount,
            )
        }
        let total = values.reduce(0) { $0 + $1.value }
        guard total.isFinite, total > 0 else {
            throw UIIssue(path: UIPath(Field.values), reason: .positiveTotal)
        }
        self.title = title
        self.values = values
    }
}
