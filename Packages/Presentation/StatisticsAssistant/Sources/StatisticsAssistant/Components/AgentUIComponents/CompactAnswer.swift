// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import ReportCharts
import SwiftUI

@Component(
    name: "answer",
    description: "Default concise reply. Headline up to 70 characters, optional detail up to 140 and one optional chart.",
)
nonisolated struct CompactAnswer: NativeUIComponent {
    let headline: String
    let detail: String?
    let chart: AnswerChart?

    var isInteractive: Bool {
        chart?.element.isInteractive == true
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: headline)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(verbatim: detail)
                    .foregroundStyle(.secondary)
            }
            if let chart {
                Divider()
                chart.body
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .textSelection(.enabled)
    }
}
