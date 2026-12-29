// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeSeriesStatus: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let run: TrainingSeriesRun

    var body: some View {
        let position = min(run.entries.count + 1, run.length)
        VStack(spacing: 5) {
            let stacked = typeSize >= .xxLarge
            let layout = stacked
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(spacing: 6))
            layout {
                if run.isReview {
                    Text(TrainingSeries.reviewTitle)
                }
                else {
                    Text(verbatim: run.series.displayTitle)
                        .foregroundStyle(palette.accent)
                    Text(run.series.difficulty.trainingTitle)
                        .foregroundStyle(.secondary)
                }
                if !stacked {
                    Spacer(minLength: 0)
                }
                Text(TrainingSeries.position(position, run.length))
                    .monospacedDigit()
                    .layoutPriority(1)
            }
            .font(.footnote.weight(.semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            ProgressView(value: Double(run.entries.count), total: Double(run.length))
                .accessibilityHidden(true)
        }
        .padding(.bottom, 6)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("practice-series")
    }
}
