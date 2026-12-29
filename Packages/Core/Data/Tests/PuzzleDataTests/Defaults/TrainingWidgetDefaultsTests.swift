// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import KeyValueStorage
@testable import PuzzleData
import Testing

@Suite("Training widget progress")
struct TrainingWidgetDefaultsTests {
    @Test
    func `another reader sees the daily count and keeps the goal after midnight`() throws {
        // Given
        let domain = PreferencesDomain.suite(UUID().uuidString)
        let store = try PreferencesStore.standard.scoped(to: domain)
        defer { try? store.removeAll() }
        let day = Date(timeIntervalSince1970: 0)
        let writer = TrainingWidgetDefaults(store: store)

        // When
        writer.save(day: day, solved: 7, goal: 15)
        let reader = try TrainingWidgetDefaults(store: PreferencesStore.standard.scoped(to: domain))
        let today = reader.progress(for: day)
        let tomorrow = reader.progress(for: day.addingTimeInterval(86400))

        // Then
        #expect(today.solved == 7)
        #expect(today.goal == 15)
        #expect(tomorrow.solved == 0)
        #expect(tomorrow.goal == 15)
    }

    @Test
    func `an empty store starts with the default goal`() {
        // Given
        let defaults = TrainingWidgetDefaults(store: .inMemory())

        // When
        let progress = defaults.progress(for: .now)

        // Then
        #expect(progress.solved == 0)
        #expect(progress.goal == 20)
    }

    @Test(arguments: [0, -1])
    func `the goal stays positive`(goal: Int) {
        // Given
        let day = Date(timeIntervalSince1970: 0)
        let defaults = TrainingWidgetDefaults(store: .inMemory())
        defaults.save(day: day, solved: 4, goal: goal)

        // When
        let progress = defaults.progress(for: day)

        // Then
        #expect(progress.solved == 4)
        #expect(progress.goal == 1)
    }
}
