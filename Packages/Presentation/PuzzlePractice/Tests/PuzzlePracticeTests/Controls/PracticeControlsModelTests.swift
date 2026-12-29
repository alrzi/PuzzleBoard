// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Practice controls")
struct PracticeControlsModelTests {
    @Test
    func `the title animates on both visits to the same puzzle`() async throws {
        // Given
        let clock = PracticeTestClock()
        let model = PracticeControlsModel(clock: clock)

        for _ in 0..<2 {
            // When
            try #require(model.titlePhase == .waiting)
            let task = Task { await model.titleAppearanceTaskStarted() }
            defer { task.cancel() }
            try await waitForPractice { clock.hasTimer(in: .milliseconds(500)) }
            clock.advance(by: .milliseconds(500))
            try await waitForPractice { clock.hasTimer(in: .milliseconds(950)) }

            // Then
            #expect(model.titlePhase == .appearing)
            clock.advance(by: .milliseconds(950))
            try await waitForPractice { model.titlePhase == .visible }
            await task.value
            #expect(model.titlePhase == .visible)
            model.screenDidDisappear()
        }
    }

    @Test
    func `interacting before the title appears skips its animation`() async throws {
        // Given
        let clock = PracticeTestClock()
        let model = PracticeControlsModel(clock: clock)

        // When
        let task = Task { await model.titleAppearanceTaskStarted() }
        defer { task.cancel() }
        try await waitForPractice { clock.hasTimer(in: .milliseconds(500)) }
        model.finishTitleAppearance()

        clock.advance(by: .milliseconds(500))
        await task.value

        // Then
        #expect(model.titlePhase == .visible)
    }

    @Test
    func `an unsuccessful action can be retried and a prepared action is delivered once`() async throws {
        // Given
        let model = PracticeControlsModel(clock: PracticeTestClock())

        // When
        model.puzzleActionTapped(.harder, canChangePuzzle: true)
        let firstRequest = try #require(model.request)
        model.puzzleActionTapped(.skip, canChangePuzzle: true)

        // Then
        #expect(model.isChangingPuzzle)
        #expect(model.request == firstRequest)

        // When
        var delivered: [PracticePuzzleAction] = []
        await model.puzzleActionTaskStarted(prepare: { _ in false }, onPuzzleActionDidPrepare: { delivered.append($0) })

        // Then
        #expect(!model.isChangingPuzzle)
        #expect(delivered.isEmpty)

        // When
        model.puzzleActionTapped(.harder, canChangePuzzle: true)

        // Then
        #expect(model.request?.id != firstRequest.id)

        // When
        await model.puzzleActionTaskStarted(prepare: { _ in true }, onPuzzleActionDidPrepare: { delivered.append($0) })
        await model.puzzleActionTaskStarted(prepare: { _ in true }, onPuzzleActionDidPrepare: { delivered.append($0) })

        // Then
        #expect(delivered == [.harder])
        #expect(model.isChangingPuzzle)

        // When
        model.screenDidDisappear()

        // Then
        #expect(!model.isChangingPuzzle)
    }

    @Test
    func `a finished action from a closed screen leaves a newer request intact`() async {
        // Given
        let model = PracticeControlsModel(clock: PracticeTestClock())

        // When
        model.puzzleActionTapped(.harder, canChangePuzzle: true)

        await model.puzzleActionTaskStarted { _ in
            model.screenDidDisappear()
            model.puzzleActionTapped(.skip, canChangePuzzle: true)
            return true
        } onPuzzleActionDidPrepare: { _ in
            Issue.record("The closed screen must not deliver its action")
        }

        // Then
        #expect(model.request?.action == .skip)
    }
}
