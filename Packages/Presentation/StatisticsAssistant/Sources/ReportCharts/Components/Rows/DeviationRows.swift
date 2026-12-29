// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct DeviationRows: View {
    @Environment(\.locale)
    private var locale

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let chart: DeviationChart

    var body: some View {
        let mean = chart.average
        let average = mean.formatted(.percent.locale(locale).precision(.fractionLength(0...1)))
        let span = max(0.01, chart.values.map { abs($0.rate.fraction - mean) }.max() ?? 0)
        VStack(alignment: .leading, spacing: 6) {
            AnalyticsHeading(title: chart.title)
            Text(verbatim: "\(chart.averageLabel) · \(average)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
            let stacked = typeSize.isAccessibilitySize
            let layout = stacked ? AnyLayout(VStackLayout(spacing: 2)) : AnyLayout(HStackLayout(spacing: 4))
            SelectableRateRows(
                values: chart.values,
                detailTitle: { $0.rate.ratio(in: locale) },
                valueDescription: { percentagePointChange($0.rate.fraction - mean, unit: chart.unit, locale: locale) },
            ) { row in
                let difference = row.rate.fraction - mean
                layout {
                    Text(verbatim: row.label).frame(maxWidth: .infinity, alignment: .leading)
                    RateTrack(
                        reference: 0.5,
                        value: 0.5 + 0.5 * difference / span,
                        favorable: chart.favorable,
                        centered: true,
                    )
                    .frame(maxWidth: .infinity)
                    Text(verbatim: row.rate.percent(in: locale))
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.horizontal, 8)
                .frame(minHeight: 44)
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity)
    }
}
