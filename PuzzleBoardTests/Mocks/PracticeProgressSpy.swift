// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleData

final nonisolated class PracticeProgressSpy: PracticeProgressManaging {
    enum Failure {
        case submit
        case refresh
    }

    private let storage: TrainingProgress
    private var failure: Failure?
    private(set) var submissions = 0
    private(set) var events: [TrainingEvent] = []

    init(storage: TrainingProgress, failure: Failure?) {
        self.storage = storage
        self.failure = failure
    }

    func record(_ event: TrainingEvent) async throws {
        try await storage.record(event)
        events.append(event)
    }

    func start(_ puzzle: Puzzle) async throws {
        try await storage.remember(puzzle)
    }

    func solvedCount(on date: Date, calendar: Calendar) async throws -> Int {
        if submissions > 0, failure == .refresh {
            failure = nil
            throw CocoaError(.fileReadUnknown)
        }
        return try await storage.count(on: date, calendar: calendar)
    }

    func submit(_ puzzle: Puzzle, result: TrainingAttemptResult) async throws -> Bool {
        submissions += 1
        if failure == .submit {
            failure = nil
            throw CocoaError(.fileWriteUnknown)
        }
        return try await storage.record(puzzle, result: result)
    }
}
