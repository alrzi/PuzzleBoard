// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import ReportCharts
import SwiftUI

@Component(
    name: "capabilities",
    description: "Only after list_capabilities. Give short example questions in the user's language, no findings.",
)
nonisolated struct CapabilityList: NativeUIComponent {
    @Guide(.minCount(1), .maxCount(AnswerChart.Kind.allCases.count))
    let examples: [ChartExample]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(.chartIdeas)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(examples.indices, id: \.self) { index in
                let example = examples[index]
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(verbatim: "\(index + 1).")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 4) {
                        Label(example.title, systemImage: example.symbol)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.tint)
                        Text(verbatim: example.question)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .textSelection(.enabled)
    }
}
