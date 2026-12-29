// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

struct PracticePuzzleLoader {
    let plan: any TrainingPlan
    let logger: any Logger

    func next(for mode: PracticeMode) async -> Result<Puzzle?, Error> {
        await load { try await fetch(mode) }
    }

    func example(for puzzle: Puzzle) async -> Result<Puzzle?, Error> {
        await load { try await plan.easierExample(for: puzzle) }
    }

    private func load(_ operation: () async throws -> Puzzle?) async -> Result<Puzzle?, Error> {
        await logger.trace {
            do {
                let puzzle = try await operation()
                try Task.checkCancellation()
                return .success(puzzle)
            }
            catch {
                if !Task.isCancelled, !(error is CancellationError), !(error is LoggedError) {
                    logger.error(PracticeLogEvent.loadFailed)
                }
                return .failure(error)
            }
        }
    }

    private func fetch(_ mode: PracticeMode) async throws -> Puzzle? {
        switch mode {
        case let .series(run):
            try await plan.next(in: run)

        case let .single(discipline, difficulty, theme):
            try await plan.next(in: discipline, difficulty: difficulty, theme: theme)
        }
    }
}
