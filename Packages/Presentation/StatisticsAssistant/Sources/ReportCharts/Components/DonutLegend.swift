// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct DonutLegend: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let values: [ChartPoint]
    let palette: [Color]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(values.indices, id: \.self) { index in
                HStack(spacing: 8) {
                    Circle().fill(palette[index]).frame(width: 9, height: 9)
                    let stacked = typeSize >= .xxLarge
                    let layout = stacked
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                        : AnyLayout(HStackLayout(spacing: 8))
                    layout {
                        Text(verbatim: values[index].label)
                        if !stacked {
                            Spacer(minLength: 4)
                        }
                        Text(values[index].value, format: .number)
                            .monospacedDigit()
                            .bold()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
