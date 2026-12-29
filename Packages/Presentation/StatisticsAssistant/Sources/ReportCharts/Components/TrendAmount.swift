// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct TrendAmount: View {
    @Environment(\.colorScheme)
    private var scheme

    private var tint: Color {
        guard value != 0, let favorable else {
            return .primary
        }
        let improved = (value > 0) == (favorable == .increase)
        if scheme == .dark {
            return improved ? .mint : .orange
        }
        return improved ? Color(red: 0, green: 0.36, blue: 0.36) : Color(red: 0.67, green: 0.22, blue: 0.04)
    }

    let direction: String
    let unit: String?
    let value: Double
    let favorable: Trend.Favorable?

    var body: some View {
        HStack(spacing: 4) {
            Text(verbatim: direction)
                .accessibilityHidden(true)
            Text(abs(value), format: .number)
                .accessibilityLabel(Text(value, format: .number.sign(strategy: .always(includingZero: false))))
            if let unit {
                Text(verbatim: unit)
            }
        }
        .font(.headline.monospacedDigit())
        .foregroundStyle(tint)
    }
}
