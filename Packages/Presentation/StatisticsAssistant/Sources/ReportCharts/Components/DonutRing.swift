// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Charts
import SwiftUI

struct DonutRing: View {
    let values: [ChartPoint]
    let palette: [Color]

    var body: some View {
        Chart(values.indices, id: \.self) { index in
            if values[index].value > 0 {
                SectorMark(
                    angle: .value("Value", values[index].value),
                    innerRadius: .ratio(0.68),
                    angularInset: 1,
                )
                .cornerRadius(3)
                .foregroundStyle(palette[index])
            }
        }
        .frame(width: 112, height: 112)
        .accessibilityHidden(true)
    }
}
