// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct StatisticsLoading: View {
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @Environment(\.scenePhase)
    private var phase

    @State private var sequence = KnightSequence()
    @State private var start = ContinuousClock.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || phase != .active)) { _ in
            let elapsed = start.duration(to: .now) / .seconds(1)
            KnightIllustration(frame: sequence.frame(at: reduceMotion ? 0 : elapsed))
        }
        .containerRelativeFrame(.vertical) { height, _ in min(height / 2, 192) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.generating))
    }
}

#Preview(String(localized: .previewLoading)) {
    let report = StatisticsReportModel()
    StatisticsReportView(model: report) { _ in }
        .task {
            if report.messages.isEmpty {
                report.submit(String(localized: .previewQuestion))
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
}
