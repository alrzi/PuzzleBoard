// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "trend",
    description: "A signed change supplied by the caller. Specify the unit and comparison period. Growth is not always an improvement.",
)
package struct Trend: NativeUIComponent {
    package enum Favorable: String, CaseIterable, Generable {
        case increase
        case decrease
    }

    private var direction: String {
        if value == 0 {
            return "→"
        }
        return value > 0 ? "↑" : "↓"
    }

    package let title: String
    package let value: Double
    package let unit: String?
    package let favorable: Favorable?

    package var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TrendAmount(
                direction: direction,
                unit: unit,
                value: value,
                favorable: favorable,
            )
            Text(verbatim: title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    package init(title: String, value: Double, unit: String?, favorable: Favorable?) {
        self.title = title
        self.value = value
        self.unit = unit
        self.favorable = favorable
    }
}
