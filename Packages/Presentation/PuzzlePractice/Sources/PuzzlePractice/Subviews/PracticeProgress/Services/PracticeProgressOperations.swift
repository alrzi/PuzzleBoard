// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import LoggingAPI

struct PracticeProgressOperations {
    let logger: any Logger
    let puzzle: Puzzle
    let manager: any PracticeProgressManaging

    func start() async throws {
        try await logger.trace {
            try await manager.start(puzzle)
        }
    }

    func solvedCount(on date: Date, calendar: Calendar) async throws -> Int {
        try await logger.trace {
            do {
                return try await manager.solvedCount(on: date, calendar: calendar)
            }
            catch {
                if !(error is CancellationError), !(error is LoggedError) {
                    logger.error(PracticeLogEvent.progressFailed)
                }
                throw error
            }
        }
    }

    @discardableResult
    func submit(result: TrainingAttemptResult) async throws -> Bool {
        try await logger.trace {
            try await manager.submit(puzzle, result: result)
        }
    }
}
