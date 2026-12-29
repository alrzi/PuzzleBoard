// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct TrainingInventory: Sendable {
    public let counts: [TrainingTheme: Int]
    public let isPartial: Bool

    public init(counts: [TrainingTheme: Int], isPartial: Bool) {
        self.counts = counts
        self.isPartial = isPartial
    }
}
