// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol TrainingPracticeProgress: DailyTrainingCounts {
    func record(_ event: TrainingEvent) async throws
    func remember(_ puzzle: Puzzle) async throws
    @discardableResult
    func record(_ puzzle: Puzzle, result: TrainingAttemptResult) async throws -> Bool
}
