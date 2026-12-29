// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import PuzzlePractice
import SwiftUI
import Testing

@Suite("Landscape practice controls")
struct PracticeNavigationLayoutTests {
    @Test
    func `loading keeps the same navigation footprint and disables board actions`() async throws {
        // Given
        let store = FailingPracticeProgress()
        await store.allowReads()
        let practice = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: store)
        let pending = PracticeNavigationControls.Input(
            state: .loading,
            isChangingPuzzle: false,
            onHistoryStepTapped: { _ in },
            onOptionsTapped: {},
        )
        let ready = PracticeNavigationControls.Input(
            state: practice.screen.state,
            isChangingPuzzle: false,
            onHistoryStepTapped: { _ in },
            onOptionsTapped: {},
        )

        // When
        let proposal = CGSize(width: 264, height: 320)
        let loading = UIHostingController(rootView: PracticeLandscapeNavigation(canLeave: true, navigation: pending))
        let playing = UIHostingController(rootView: PracticeLandscapeNavigation(canLeave: true, navigation: ready))

        // Then
        #expect(!pending.canStepBack)
        #expect(!pending.canStepForward)
        #expect(!pending.optionsEnabled)
        #expect(ready.optionsEnabled)
        #expect(loading.sizeThatFits(in: proposal) == playing.sizeThatFits(in: proposal))
    }

    @Test(arguments: DynamicTypeSize.allCases)
    func `navigation leaves vertical space for the puzzle`(size: DynamicTypeSize) {
        // Given
        let controls = PracticeNavigationControls.Input(
            canStepBack: true,
            canStepForward: true,
            optionsEnabled: true,
            onHistoryStepTapped: { _ in },
            onOptionsTapped: {},
        )
        let navigation = PracticeLandscapeNavigation(canLeave: true, navigation: controls)
            .environment(\.locale, Locale(identifier: "ru"))
            .dynamicTypeSize(size)
            .fixedSize(horizontal: false, vertical: true)

        // When
        let bounds = UIHostingController(rootView: navigation).sizeThatFits(in: CGSize(width: 264, height: 320))

        // Then
        #expect(bounds.width <= 264, "Width: \(bounds.width)")
        #expect(bounds.height <= 96)
    }
}
