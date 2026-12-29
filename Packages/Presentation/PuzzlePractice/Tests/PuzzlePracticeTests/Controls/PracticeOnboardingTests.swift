// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
@testable import PuzzlePractice
import Testing

@Suite("First move tip")
struct PracticeOnboardingTests {
    @Test
    func `selecting a piece dismisses the tip for future practice screens`() {
        // Given
        let preferences = InMemoryOnboardingPreferences()
        let onboarding = PracticeOnboardingManager(preferences: preferences)
        let model = PracticeOnboardingModel(onboarding: onboarding)

        // When
        model.screenDidAppear()

        // Then
        #expect(model.showsFirstMoveTip)

        // When
        model.pieceSelected()
        let reopened = PracticeOnboardingModel(onboarding: PracticeOnboardingManager(preferences: preferences))
        reopened.screenDidAppear()

        // Then
        #expect(!model.showsFirstMoveTip)
        #expect(!reopened.showsFirstMoveTip)
    }
}
