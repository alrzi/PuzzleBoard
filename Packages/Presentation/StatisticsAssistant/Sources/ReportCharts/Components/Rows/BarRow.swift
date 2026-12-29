// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Charts
import SwiftUI

struct BarRow: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let point: ChartPoint
    let domain: ClosedRange<Double>

    var body: some View {
        VStack(spacing: 5) {
            let layout = typeSize >= .xxLarge
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 3))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                Text(verbatim: point.label)
                if typeSize < .xxLarge {
                    Spacer()
                }
                Text(point.value, format: .number)
                    .monospacedDigit()
                    .bold()
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            Chart {
                BarMark(
                    xStart: .value("Start", 0.0),
                    xEnd: .value("Value", point.value),
                    y: .value("Category", point.label),
                    height: .ratio(1),
                )
                .cornerRadius(4)
            }
            .chartXScale(domain: domain)
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: 10)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
