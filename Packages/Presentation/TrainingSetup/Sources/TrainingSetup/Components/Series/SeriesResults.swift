// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct SeriesResults: View {
    private struct Counts {
        var total = 0
        var solved = 0
    }

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    private let run: TrainingSeriesRun
    private let skipped: Int
    private let review: Int
    private let counts: [TrainingTheme: Counts]
    let onNewTapped: () -> Void
    let onReviewTapped: () -> Void

    init(run: TrainingSeriesRun, onNewTapped: @escaping () -> Void, onReviewTapped: @escaping () -> Void) {
        self.run = run
        self.onNewTapped = onNewTapped
        self.onReviewTapped = onReviewTapped
        var skippedCount = 0
        var reviewCount = 0
        var byTheme: [TrainingTheme: Counts] = [:]
        for entry in run.entries {
            let theme = entry.puzzle.theme
            byTheme[theme, default: Counts()].total += 1
            if entry.outcome == .skipped {
                skippedCount += 1
            }
            else {
                byTheme[theme]?.solved += 1
            }
            if entry.needsReview {
                reviewCount += 1
            }
        }
        self.skipped = skippedCount
        self.review = reviewCount
        self.counts = byTheme
    }

    var body: some View {
        let stacked = typeSize >= .xxLarge
        let metrics = stacked
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top))
        ScrollView {
            VStack(spacing: 16) {
                BoardPiece(
                    piece: Piece(kind: run.series.discipline == .chess ? .king : .crowned, isWhite: true),
                    pieceSet: .classic,
                )
                .frame(width: 72, height: 72)
                .accessibilityHidden(true)
                Text(.setupFinish).font(.title.bold()).multilineTextAlignment(.center)
                Text(verbatim: run.series.displayTitle).foregroundStyle(.secondary)
                metrics {
                    SeriesMetric(title: .setupSolved, count: run.length - skipped)
                    SeriesMetric(title: .setupClean, count: run.length - review)
                    SeriesMetric(title: .setupSkipped, count: skipped)
                }
                .padding()
                .background(BoardPalette.panel, in: .rect(cornerRadius: 16))
                ForEach(run.series.themes, id: \.self) { theme in
                    if let count = counts[theme] {
                        metrics {
                            Text(theme.trainingTitle)
                            if !stacked {
                                Spacer()
                            }
                            Text(TrainingSeries.position(count.solved, count.total))
                                .font(.headline)
                        }
                        Divider()
                    }
                }
                if stacked || verticalSizeClass == .compact {
                    SeriesResultActions(review: review, onNewTapped: onNewTapped, onReviewTapped: onReviewTapped)
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            if !stacked, verticalSizeClass != .compact {
                SeriesResultActions(review: review, onNewTapped: onNewTapped, onReviewTapped: onReviewTapped)
                    .padding(.horizontal)
            }
        }
    }
}

private struct SeriesResultActions: View {
    let review: Int
    let onNewTapped: () -> Void
    let onReviewTapped: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            if review > 0 {
                Text(.setupMistakes).font(.footnote).foregroundStyle(.secondary)
                SeriesStartButton(
                    title: .repeatSeries(review),
                    enabled: true,
                    onStartTapped: onReviewTapped,
                )
            }
            Button(action: onNewTapped) {
                Text(.setupNew)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
            .tint(.primary)
        }
    }
}

private struct SeriesMetric: View {
    let title: LocalizedStringResource
    let count: Int

    var body: some View {
        VStack {
            Text(count, format: .number).font(.title2.bold())
            Text(title).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
