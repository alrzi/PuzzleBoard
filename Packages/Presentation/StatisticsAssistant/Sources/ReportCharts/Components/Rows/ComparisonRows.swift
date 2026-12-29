// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct ComparisonRows: View {
    @Environment(\.locale)
    private var locale

    let chart: ComparisonChart

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            AnalyticsHeading(title: chart.title)
            Text(verbatim: "○ \(chart.beforeLabel)   →   ● \(chart.afterLabel)")
                .font(.caption)
                .foregroundStyle(.secondary)
            SelectableRateRows(
                values: chart.values,
                detailTitle: \.label,
                valueDescription: { "\($0.before.ratio(in: locale)) → \($0.after.ratio(in: locale))" },
            ) { row in
                let delta = percentagePointChange(
                    row.after.fraction - row.before.fraction,
                    unit: chart.unit,
                    locale: locale,
                )
                VStack(spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(verbatim: row.label).bold()
                        Spacer(minLength: 4)
                        Text(verbatim: delta).fontWeight(.semibold)
                    }
                    RateTrack(
                        reference: row.before.fraction,
                        value: row.after.fraction,
                        favorable: chart.favorable,
                        centered: false,
                    )
                    Text(verbatim: "\(row.before.percent(in: locale)) → \(row.after.percent(in: locale))")
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(8)
            }
        }
    }
}
