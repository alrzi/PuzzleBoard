// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct TrainingAttemptResult: Sendable {
    public let outcome: TrainingOutcome
    public let mistakeCount: Int
    public let date: Date

    public init(outcome: TrainingOutcome, mistakeCount: Int, date: Date) {
        self.outcome = outcome
        self.mistakeCount = mistakeCount
        self.date = date
    }
}
