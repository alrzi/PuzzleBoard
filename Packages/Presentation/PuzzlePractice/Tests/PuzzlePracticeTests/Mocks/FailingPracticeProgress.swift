// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

actor FailingPracticeProgress: PracticeProgressManaging {
    private var canRead = false
    private(set) var recordedHint = false
    private(set) var outcomes: [TrainingOutcome] = []

    func allowReads() {
        canRead = true
    }

    func solvedCount(on _: Date, calendar _: Calendar) async throws -> Int {
        guard canRead else {
            throw CocoaError(.fileReadUnknown)
        }
        return 3
    }

    func record(_ event: TrainingEvent) async throws {
        if case .reveal = event.action {
            throw CancellationError()
        }
        if case .hint = event.action {
            recordedHint = true
        }
    }

    func start(_: Puzzle) async throws {}

    func submit(_: Puzzle, result: TrainingAttemptResult) async throws -> Bool {
        outcomes.append(result.outcome)
        return true
    }
}
