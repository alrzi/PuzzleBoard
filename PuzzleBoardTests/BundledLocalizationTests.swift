// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import Testing

@Suite("Home translations embedded in the app")
struct BundledLocalizationTests {
    @Test(arguments: [
        ("ru_US", ["Шахматы", "Русские шашки", "Международные шашки", "11 задач"]),
        ("en_RU", ["Chess", "Russian draughts", "International draughts", "11 puzzles"]),
    ])
    func `the shipped board resources translate all three names and the daily count`(
        language: String,
        expected: [String],
    ) {
        // Given
        let locale = Locale(identifier: language)

        // When
        let resources = Discipline.allCases.map { BoardNotation.name(of: $0) } + [TrainingCountText.puzzles(11)]
        let strings = resources.map { resource in
            var translated = resource
            translated.locale = locale
            return String(localized: translated)
        }

        // Then
        #expect(strings == expected)
    }
}
