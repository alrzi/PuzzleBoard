// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol PracticeProgressManaging {
    func record(_ event: TrainingEvent) async throws
    func start(_ puzzle: Puzzle) async throws
    func solvedCount(on date: Date, calendar: Calendar) async throws -> Int

    @discardableResult
    func submit(_ puzzle: Puzzle, result: TrainingAttemptResult) async throws -> Bool
}
