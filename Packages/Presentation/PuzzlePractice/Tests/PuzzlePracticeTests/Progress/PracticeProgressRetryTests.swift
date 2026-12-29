// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Retrying practice progress")
struct PracticeProgressRetryTests {
    @Test
    func `retry keeps its button and prevents duplicate requests until the read finishes`() async throws {
        // Given
        let puzzle = PracticePuzzles.queenMate
        let store = FailingPracticeProgress()
        let operations = PracticeProgressOperations(logger: PracticeLoggerSpy(), puzzle: puzzle, manager: store)
        let model = PracticeProgressModel(progress: operations)
        await model.screenDidAppear()
        try #require(model.failure == .load)
        #expect(model.status == .failure(
            .load,
            isRetrying: false,
        ))

        // When
        model.retryTapped()
        model.retryTapped()

        // Then
        #expect(model.failure == .load)
        #expect(model.isRetryingLoad)
        #expect(model.status == .failure(
            .load,
            isRetrying: true,
        ))
        #expect(model.refreshRequest == 1)
        #expect(!model.canChangePuzzle)

        // When
        await store.allowReads()
        await model.screenDidAppear()

        // Then
        #expect(model.failure == nil)
        #expect(model.status == .idle)
        #expect(!model.isRetryingLoad)
        #expect(model.today == 3)
        #expect(model.canChangePuzzle)
    }
}
