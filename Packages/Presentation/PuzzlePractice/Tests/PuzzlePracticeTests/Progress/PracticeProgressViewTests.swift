// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import PuzzlePractice
import SwiftUI
import Testing

@Suite("Daily progress under the board")
struct PracticeProgressViewTests {
    @Test
    func `progress appears only after the first successful read and stays visible during refresh`() async {
        // Given
        let puzzle = PracticePuzzles.queenMate
        let store = FailingPracticeProgress()
        await store.allowReads()
        let operations = PracticeProgressOperations(logger: PracticeLoggerSpy(), puzzle: puzzle, manager: store)
        let model = PracticeProgressModel(progress: operations)

        // When
        let initialHeight = height(of: model)

        // Then
        #expect(initialHeight == 0)

        // When
        await model.screenDidAppear()
        let loadedHeight = height(of: model)
        model.dayMayHaveChanged()

        // Then
        #expect(model.today == 3)
        #expect(loadedHeight > 0)
        #expect(height(of: model) == loadedHeight)
    }

    private func height(of model: PracticeProgressModel) -> CGFloat {
        let view = PracticeProgressView(
            viewModel: model,
            onRetryTapped: model.retryTapped,
        )
        return UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 320, height: 500)).height
    }
}
