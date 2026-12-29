// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

/// Keep event writes in input order, even when the user immediately leaves the screen.
final class PracticeJournal {
    private let progress: any PracticeProgressManaging
    private let logger: any Logger
    private var session = TrainingSession()
    private var pending: Task<Void, Never>?

    init(progress: any PracticeProgressManaging, logger: any Logger) {
        self.logger = logger
        self.progress = progress
    }

    func start(_ puzzle: Puzzle, difficulty: TrainingDifficulty, replay: Bool) {
        enqueue(session.start(puzzle, difficulty: difficulty, replay: replay))
    }

    func activityChanged(_ active: Bool) {
        record(active ? .resumed : .paused)
    }

    func screenDidDisappear() {
        record(.exited)
    }

    func hintShown(_ mode: CoachMode, number: Int) {
        switch mode {
        case .origin: record(.hint(number: number))
        case .route: record(.reveal(number: number))
        case .off: break
        }
    }

    func puzzleChanged(_ action: PracticePuzzleAction, difficulty: TrainingDifficulty, theme: TrainingTheme?) {
        if action == .harder {
            record(.selection(.init(difficulty: difficulty, theme: theme)))
        }
    }

    func record(_ action: TrainingEvent.Action) {
        if let event = session.record(action) {
            enqueue(event)
        }
    }

    func flush() async {
        await pending?.value
    }

    private func enqueue(_ event: TrainingEvent) {
        pending = Task { [pending, progress, logger] in
            await pending?.value
            await logger.trace {
                // Storage reports the failure. Keep the queue running for subsequent actions.
                _ = try? await progress.record(event)
            }
        }
    }
}
