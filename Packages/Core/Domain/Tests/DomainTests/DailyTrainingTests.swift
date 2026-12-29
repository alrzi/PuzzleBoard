// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Testing

@Suite("Daily training goal")
struct DailyTrainingTests {
    @Test
    func `progress fills proportionally and stops at the goal`() {
        // Given
        let goal = DailyTraining.goal

        // When
        let progress = [0, goal / 2, goal - 1, goal, goal + 1].map(DailyTraining.fraction(solved:))

        // Then
        #expect(progress == [0, 0.5, Double(goal - 1) / Double(goal), 1, 1])
    }
}
