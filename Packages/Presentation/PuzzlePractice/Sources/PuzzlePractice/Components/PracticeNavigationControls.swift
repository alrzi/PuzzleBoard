// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct PracticeNavigationControls: View {
    struct Input {
        let canStepBack: Bool
        let canStepForward: Bool
        let optionsEnabled: Bool
        let onHistoryStepTapped: (PuzzleSession.HistoryStep) -> Void
        let onOptionsTapped: () -> Void
    }

    let input: Input

    var body: some View {
        PracticeHistoryButton(
            direction: .backward,
            isEnabled: input.canStepBack,
            onHistoryStepTapped: input.onHistoryStepTapped,
        )
        PracticeHistoryButton(
            direction: .forward,
            isEnabled: input.canStepForward,
            onHistoryStepTapped: input.onHistoryStepTapped,
        )
        PracticeOptionsButton(isEnabled: input.optionsEnabled, onOptionsTapped: input.onOptionsTapped)
    }
}

extension PracticeNavigationControls.Input {
    init(
        state: PracticeState,
        isChangingPuzzle: Bool,
        onHistoryStepTapped: @escaping (PuzzleSession.HistoryStep) -> Void,
        onOptionsTapped: @escaping () -> Void,
    ) {
        let board = state.board
        let progress = state.progress
        let canBrowse = !isChangingPuzzle && board?.canBrowseMoveHistory == true && progress?.isSaving == false
        self.init(
            canStepBack: canBrowse && board?.session.canStepBackward == true,
            canStepForward: canBrowse && board?.session.canStepForward == true,
            optionsEnabled: !isChangingPuzzle && board?.replyStep == nil && progress?.canChangePuzzle == true,
            onHistoryStepTapped: onHistoryStepTapped,
            onOptionsTapped: onOptionsTapped,
        )
    }
}
