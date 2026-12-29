// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import KeyValueStorage
@testable import PuzzleData
import Testing

@Suite("Last started series")
struct TrainingSeriesDefaultsTests {
    @Test
    func `starting another series preserves other disciplines and theme order`() throws {
        // Given
        let store = PreferencesStore.inMemory()
        let preferences = TrainingSeriesDefaults(store: store)
        let chess = try #require(TrainingSeries(
            discipline: .chess,
            themes: [.pin, .fork],
            length: 15,
            difficulty: .harder,
        ))
        let russian = try #require(TrainingSeries(
            discipline: .russian,
            themes: [.kings],
            length: 5,
            difficulty: .easier,
        ))

        let replacement = try #require(TrainingSeries(
            discipline: .russian,
            themes: [.capture, .promotion],
            length: 10,
            difficulty: .standard,
        ))
        preferences.saveLastStartedSeries(chess)
        preferences.saveLastStartedSeries(russian)

        // When
        let reopened = TrainingSeriesDefaults(store: store)
        #expect(reopened.lastStartedSeries(in: .russian) == russian)
        reopened.saveLastStartedSeries(replacement)

        // Then
        #expect(preferences.lastStartedSeries(in: .chess) == chess)
        #expect(preferences.lastStartedSeries(in: .russian) == replacement)
        #expect(preferences.lastStartedSeries(in: .international) == nil)
    }
}
