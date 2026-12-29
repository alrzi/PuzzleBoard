// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import Observation

@Observable
public final class PuzzlePracticeViewModel {
    private let loader: PracticePuzzleLoader
    private let subviewsFactory: PuzzlePracticeSubviewsFactory
    private let runs: any TrainingRunsManaging
    private var selection: PracticeSelection

    let discipline: Discipline
    let journal: PracticeJournal
    let coach: PracticeCoachModel
    let controls: PracticeControlsModel
    let onboarding: PracticeOnboardingModel
    public var theme: TrainingTheme? {
        selection.theme
    }

    public var run: TrainingSeriesRun? {
        selection.run(in: runs.current)
    }

    private(set) var state = PracticeState.loading
    private(set) var example: PracticeExample?
    private(set) var loadAttempt = 0

    public var canLeavePuzzle: Bool {
        state.canLeavePuzzle
    }

    public var hasUnfinishedPuzzle: Bool {
        run.map { !$0.isFinished } ?? state.hasUnfinishedPuzzle
    }

    var buttons: PracticeControlsModel.Buttons {
        controls.buttons(isComplete: state.board?.isComplete == true, canChangePuzzle: state.canChangePuzzle, run: run)
    }

    var acceptsMoves: Bool {
        example == nil && state.acceptsMoves && !controls.isChangingPuzzle
    }

    var canRequestHint: Bool {
        acceptsMoves && state.canChangePuzzle
    }

    var boardHint: BoardHint {
        state.boardHint(using: coach.hint)
    }

    var hintDescription: String? {
        state.hintDescription { promotion in
            coach.description(of: boardHint, promotion: promotion)
        }
    }

    init(
        selection: PracticeSelection,
        runs: any TrainingRunsManaging,
        loader: PracticePuzzleLoader,
        journal: PracticeJournal,
        subviewsFactory: PuzzlePracticeSubviewsFactory,
    ) {
        self.runs = runs
        self.selection = selection
        discipline = selection.discipline
        self.loader = loader
        self.subviewsFactory = subviewsFactory
        self.journal = journal
        controls = subviewsFactory.makePracticeControlsModel()
        coach = subviewsFactory.makePracticeCoachModel(discipline: selection.discipline)
        onboarding = subviewsFactory.makePracticeOnboardingModel()
    }

    func screenLoadTaskStarted() async {
        guard state.isLoading, !Task.isCancelled else {
            return
        }
        let attempt = loadAttempt
        let result = await loader.next(for: selection.mode(in: runs.current))
        guard !Task.isCancelled, attempt == loadAttempt, state.isLoading else {
            return
        }
        switch result {
        case let .success(puzzle?): show(puzzle)
        case .success(nil): state = theme == nil ? .exhausted : .unavailableTheme
        case .failure: state = .failure
        }
    }

    func exampleTapped() {
        guard canRequestHint, let puzzle = state.exampleSource else {
            return
        }
        coach.clearHint()
        example = .loading(UUID(), puzzle)
    }

    func returnToPuzzle() {
        example = nil
    }

    func exampleTaskStarted() async {
        guard case let .loading(id, original) = example else {
            return
        }
        let result = await loader.example(for: original)
        guard !Task.isCancelled, example?.requestID == id else {
            return
        }
        switch result {
        case let .success(puzzle?): example = .playing(subviewsFactory.makePracticeBoardModel(puzzle: puzzle))
        case .success(nil): example = .unavailable
        case .failure: example = .failure
        }
    }

    func puzzleActionTapped(_ action: PracticePuzzleAction) {
        controls.puzzleActionTapped(action, canChangePuzzle: example == nil && state.canChangePuzzle)
    }

    func coachTapped() {
        guard case let .playing(board, _) = state, canRequestHint else {
            return
        }
        coach.hintTapped()
        if coach.mode != .off {
            journal.hintShown(coach.mode, number: board.session.playerMoveNumber)
            board.hintShown()
        }
    }

    func replayTapped() {
        guard !controls.isChangingPuzzle, let puzzle = state.replay() else {
            return
        }
        journal.start(puzzle, difficulty: selection.difficulty, replay: true)
        coach.puzzleStarted()
    }

    func preparePuzzleAction(_ action: PracticePuzzleAction) async -> Bool {
        let transition = PracticeTransition(state: state, selection: selection, journal: journal, coach: coach)
        guard example == nil else {
            return false
        }
        return await transition.prepare(action, run: run)
    }

    func puzzleActionDidPrepare(_ action: PracticePuzzleAction, from boardID: ObjectIdentifier) {
        let needsPuzzle = state.advance(from: boardID) { puzzle, mistakes in
            runs.advance(&selection, action: action, puzzle: puzzle, mistakes: mistakes)
        }
        if needsPuzzle {
            journal.puzzleChanged(action, difficulty: selection.difficulty, theme: theme)
            loadAttempt += 1
        }
    }

    func retryTapped(_ action: PracticeState.Retry) {
        if state.retry(action, onAnyThemeSelected: { runs.selectAnyTheme(&selection) }) {
            loadAttempt += 1
        }
    }

    func boardEventReceived(_ input: PracticeBoardModel.Input, from boardID: ObjectIdentifier) {
        guard example == nil, case let .playing(board, current) = state, ObjectIdentifier(board) == boardID,
              !controls.isChangingPuzzle
        else {
            return
        }
        if case .squareTapped = input, acceptsMoves {
            controls.finishTitleAppearance()
        }
        for event in board.handle(input, acceptsMoves: acceptsMoves) {
            switch event {
            case .pieceSelected:
                onboarding.pieceSelected()

            case let .activity(action):
                journal.record(action)
                coach.activityRecorded(action)

            case let .solved(mistakes):
                let result = TrainingAttemptResult(outcome: coach.solveOutcome, mistakeCount: mistakes, date: .now)
                journal.record(.solved(coach.solveOutcome))
                current.puzzleCompleted(selection.solved(result))
                coach.clearHint()
            }
        }
    }

    private func show(_ puzzle: Puzzle) {
        coach.puzzleStarted()
        journal.start(puzzle, difficulty: selection.difficulty, replay: run?.isReview == true)
        controls.reset()
        state = .playing(
            board: subviewsFactory.makePracticeBoardModel(puzzle: puzzle),
            progress: subviewsFactory.makePracticeProgressModel(puzzle: puzzle),
        )
    }
}
