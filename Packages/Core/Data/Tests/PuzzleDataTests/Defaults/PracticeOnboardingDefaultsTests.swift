// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import KeyValueStorage
@testable import PuzzleData
import Testing

@Suite("Practice onboarding preferences")
struct PracticeOnboardingDefaultsTests {
    @Test
    func `the first selection persists in the same preferences store`() {
        // Given
        let store = PreferencesStore.inMemory()
        let onboarding = PracticeOnboardingDefaults(store: store)
        #expect(!onboarding.hasSelectedPiece)

        // When
        onboarding.recordPieceSelection()

        // Then
        #expect(PracticeOnboardingDefaults(store: store).hasSelectedPiece)
        #expect(!PracticeOnboardingDefaults(store: .inMemory()).hasSelectedPiece)
    }
}
