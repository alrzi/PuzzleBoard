// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

final class PracticeProgressManager: PracticeProgressManaging {
    private let storage: any TrainingPracticeProgress

    init(storage: any TrainingPracticeProgress) {
        self.storage = storage
    }

    func record(_ event: TrainingEvent) async throws {
        try await storage.record(event)
    }

    func start(_ puzzle: Puzzle) async throws {
        try await storage.remember(puzzle)
    }

    func solvedCount(on date: Date, calendar: Calendar) async throws -> Int {
        try await storage.count(on: date, calendar: calendar)
    }

    @discardableResult
    func submit(_ puzzle: Puzzle, result: TrainingAttemptResult) async throws -> Bool {
        try await storage.record(puzzle, result: result)
    }
}
