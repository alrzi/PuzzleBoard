// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import BoardUI
import Domain
import SwiftUI

package struct PracticeSuggestion: View {
    private enum Phase {
        case loading
        case ready([Int])
        case failed
    }

    @State private var phase = Phase.loading
    @State private var attempt = 0
    @State private var choice = PracticeChoice()
    @State private var expanded = false

    let card: PracticeExercise
    let controls: PracticeControls?

    package var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                AnalyticsHeading(title: card.title)
                Text(verbatim: card.subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            let labels = [
                BoardNotation.name(of: card.discipline),
                card.theme.trainingTitle,
                card.difficulty.trainingTitle,
            ]
            Text(verbatim: labels.map { String(localized: $0) }.joined(separator: " · "))
                .font(.subheadline.weight(.medium))
            switch phase {
            case .loading:
                ProgressView()

            case .failed:
                Button(.retryPractice) { attempt += 1 }

            case let .ready(lengths):
                PracticeOptions(choice: $choice, lengths: lengths, card: card, controls: controls)
            }

            DisclosureGroup(isExpanded: $expanded) {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(card.steps.indices, id: \.self) { index in
                        Text(verbatim: "\(index + 1). \(card.steps[index])")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .font(.subheadline)
                .padding(.top, 6)
            } label: {
                Text(verbatim: card.stepsLabel)
                    .font(.body.weight(.semibold))
                    .frame(minHeight: 44)
            }
        }
        .task(id: attempt) {
            guard let controls else {
                phase = .ready(TrainingSeries.lengths)
                return
            }
            phase = .loading
            do {
                let lengths = try await controls.availability.lengths(for: card)
                guard !Task.isCancelled else {
                    return
                }
                choice.refresh(lengths)
                phase = .ready(lengths)
            }
            catch {
                if !Task.isCancelled {
                    phase = .failed
                }
            }
        }
    }
}

private struct PracticeOptions: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize
    @Binding var choice: PracticeChoice
    let lengths: [Int]
    let card: PracticeExercise
    let controls: PracticeControls?

    var body: some View {
        if let length = choice.length(in: lengths) {
            Text(verbatim: card.lengthLabel).font(.subheadline)
            let columns = typeSize.isAccessibilitySize ? 2 : min(4, lengths.count)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: columns)) {
                ForEach(lengths, id: \.self) { count in
                    Button {
                        choice.select(count, from: lengths)
                    } label: {
                        Text(count, format: .number)
                            .font(.body.weight(.semibold).monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(.primary)
                            .background(.tint.opacity(count == length ? 0.12 : 0), in: .rect(cornerRadius: 10))
                            .background(.primary.opacity(0.05), in: .rect(cornerRadius: 10))
                            .overlay {
                                if count == length {
                                    RoundedRectangle(cornerRadius: 10).strokeBorder(.tint, lineWidth: 2)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(count == length ? .isSelected : [])
                }
            }
            let target = (length * card.targetPercent + 99) / 100
            RateDetail(text: "\(card.targetLabel) · \(target) / \(length)")
            if let controls, let series = card.series(length: length) {
                PracticeLaunch(choice: $choice, controls: controls, series: series)
            }
        }
        else {
            Text(.practiceUnavailable)
        }
    }
}
