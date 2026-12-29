// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

struct PracticeTransition {
    let state: PracticeState
    let selection: PracticeSelection
    let journal: PracticeJournal
    let coach: PracticeCoachModel

    func prepare(_ action: PracticePuzzleAction, run: TrainingSeriesRun?) async -> Bool {
        guard case let .playing(board, progress) = state, board.replyStep == nil,
              let preparation = selection.preparation(for: action, session: board.session, run: run)
        else {
            return false
        }
        switch preparation {
        case .solved:
            guard await progress.completionSaved() else {
                return false
            }

        case let .skipped(result):
            guard await progress.skipPuzzle(result) else {
                return false
            }
            journal.record(.skipped)
            coach.clearHint()
        }
        return !Task.isCancelled
    }
}
