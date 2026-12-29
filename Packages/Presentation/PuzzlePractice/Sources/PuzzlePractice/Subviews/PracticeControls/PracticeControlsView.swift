// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeControlsView: View {
    let viewModel: PracticeControlsModel.Buttons
    let onActionTapped: (PracticePuzzleAction) -> Void
    let onReplayTapped: () -> Void

    var body: some View {
        if viewModel.isComplete {
            PracticeOptionButton(
                title: .replay,
                compactTitle: .replay,
                symbol: .arrowClockwise,
                isLoading: false,
                canTap: viewModel.canChangePuzzle,
                onTapped: onReplayTapped,
            )
            .accessibilityIdentifier("practice-replay")
            PracticeOptionButton(
                title: viewModel.isLast ? .seriesResults : .nextPuzzle,
                compactTitle: viewModel.isLast ? .seriesResults : .next,
                symbol: .arrowForward,
                isLoading: viewModel.pendingAction == .next,
                canTap: viewModel.canChangePuzzle,
            ) {
                onActionTapped(.next)
            }
            .accessibilityIdentifier("practice-next")
        }
        else {
            PracticeOptionButton(
                title: .skipPuzzle,
                compactTitle: .skip,
                symbol: .skipForward,
                isLoading: viewModel.pendingAction == .skip,
                canTap: viewModel.canChangePuzzle,
            ) {
                onActionTapped(.skip)
            }
            .accessibilityIdentifier("practice-skip")
        }
    }
}
