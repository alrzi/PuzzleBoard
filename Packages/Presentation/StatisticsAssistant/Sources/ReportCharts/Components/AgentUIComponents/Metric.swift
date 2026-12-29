// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(name: "metric", description: "Answer how many or how much. Include the time window in the title.")
package struct Metric: NativeUIComponent {
    package let title: String
    package let value: Double
    package let unit: String?

    package var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                Text(value, format: .number)
                if let unit {
                    Text(verbatim: unit)
                }
            }
            .font(.largeTitle.bold().monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    package init(title: String, value: Double, unit: String?) {
        self.title = title
        self.value = value
        self.unit = unit
    }
}
