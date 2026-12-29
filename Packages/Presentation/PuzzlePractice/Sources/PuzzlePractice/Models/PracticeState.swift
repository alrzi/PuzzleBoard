// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain

enum PracticeState {
    enum Retry {
        case same
        case anyTheme
    }

    case loading
    case playing(board: PracticeBoardModel, progress: PracticeProgressModel)
    case replacing(board: PracticeBoardModel, progress: PracticeProgressModel)
    case unavailableTheme
    case failure
    case finished(board: PracticeBoardModel, progress: PracticeProgressModel)
    case exhausted

    var board: PracticeBoardModel? {
        switch self {
        case let .playing(board, _), let .replacing(board, _), let .finished(board, _): board
        default: nil
        }
    }

    var exampleSource: Puzzle? {
        guard let board, board.canBrowseMoveHistory, board.puzzle.discipline.supportsEasierExample else {
            return nil
        }
        return board.puzzle
    }

    var progress: PracticeProgressModel? {
        switch self {
        case let .playing(_, progress), let .replacing(_, progress), let .finished(_, progress): progress
        default: nil
        }
    }

    var canChangePuzzle: Bool {
        guard case let .playing(board, progress) = self else {
            return false
        }
        return board.replyStep == nil && progress.canChangePuzzle
    }

    var acceptsMoves: Bool {
        guard case let .playing(board, progress) = self else {
            return false
        }
        return board.acceptsMoves && progress.acceptsMoves
    }

    var canLeavePuzzle: Bool {
        guard case let .playing(_, progress) = self else {
            return true
        }
        return progress.canLeavePuzzle
    }

    var hasUnfinishedPuzzle: Bool {
        guard case let .playing(board, _) = self else {
            return false
        }
        return !board.isComplete
    }

    var isLoading: Bool {
        switch self {
        case .loading, .replacing: true
        default: false
        }
    }

    func replay() -> Puzzle? {
        guard case let .playing(board, progress) = self, board.isComplete, progress.canChangePuzzle else {
            return nil
        }
        progress.replayStarted()
        board.replayStarted()
        return board.puzzle
    }

    mutating func advance(from boardID: ObjectIdentifier, finishAfter: (Puzzle, Int) -> Bool) -> Bool {
        guard case let .playing(board, progress) = self, ObjectIdentifier(board) == boardID else {
            return false
        }
        if finishAfter(board.puzzle, board.session.mistakeCount) {
            self = .finished(board: board, progress: progress)
            return false
        }
        self = .replacing(board: board, progress: progress)
        return true
    }

    mutating func retry(_ action: Retry, onAnyThemeSelected: () -> Void) -> Bool {
        switch (self, action) {
        case (.failure, .same): break
        case (.unavailableTheme, .anyTheme): onAnyThemeSelected()
        default: return false
        }
        self = .loading
        return true
    }

    func boardHint(using hint: (PuzzleSession) -> BoardHint) -> BoardHint {
        guard case let .playing(board, _) = self, board.replyStep == nil else {
            return .hidden
        }
        return hint(board.session)
    }

    func hintDescription(_ describe: (ChessPromotion?) -> String?) -> String? {
        guard case let .playing(board, _) = self else {
            return nil
        }
        if case .incorrect = board.feedback {
            return nil
        }
        return describe(board.session.expectedPromotion)
    }
}
