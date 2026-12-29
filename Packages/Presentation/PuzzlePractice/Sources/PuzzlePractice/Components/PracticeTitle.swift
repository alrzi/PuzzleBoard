// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct PracticeTitle: View {
    @Environment(\.locale)
    private var locale

    struct Input {
        let puzzle: Puzzle
        let run: TrainingSeriesRun?
        let turnTitle: LocalizedStringResource
        let whiteToMove: Bool
        let moveProgress: LocalizedStringResource?
        let phase: PracticeControlsModel.TitlePhase
    }

    let input: Input
    let reservesHeaderSpace: Bool

    var body: some View {
        let title = input.puzzle.practiceTitle(in: locale)
        VStack(alignment: .leading, spacing: 2) {
            if let run = input.run {
                PracticeSeriesStatus(run: run)
            }
            PracticeTurnHeader(
                turnTitle: input.turnTitle,
                whiteToMove: input.whiteToMove,
                moveProgress: input.moveProgress,
                phase: input.phase,
            )
            ZStack(alignment: .leading) {
                if reservesHeaderSpace {
                    Text(title)
                        .lineLimit(2, reservesSpace: true)
                        .hidden()
                }
                Text(title)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("practice-objective")
            }
            .font(.headline)
            if reservesHeaderSpace, input.run == nil {
                // Balance the header above the objective when the turn or counter wraps.
                PracticeTurnHeader(
                    turnTitle: input.turnTitle,
                    whiteToMove: input.whiteToMove,
                    moveProgress: input.moveProgress,
                    phase: input.phase,
                )
                .hidden()
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .modifier(PracticeTitleAppearance(phase: input.phase))
    }
}
