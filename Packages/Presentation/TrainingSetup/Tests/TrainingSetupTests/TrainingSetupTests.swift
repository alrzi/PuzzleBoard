// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing
@testable import TrainingSetup

@Suite("Training setup")
struct TrainingSetupTests {
    @Test
    func `a series distributes remaining puzzles in selection order`() throws {
        // Given
        let draft = SeriesDraft(discipline: .chess, previous: nil)

        // When
        let series = try #require(draft.series(length: 5))

        // Then
        #expect(series.taskCount(for: .fork) == 3)
        #expect(series.taskCount(for: .pin) == 2)
    }

    @Test
    func `starting saves settings only for the chosen discipline`() async throws {
        // Given
        let manager = StubSetupManager(counts: nil)
        let factory = TrainingSetupFactory(manager: manager, runs: TrainingRuns())
        let model = factory.viewModel(discipline: .chess)
        await model.screenLoadTaskStarted()

        // When
        model.themeTapped(.pin)
        model.difficultySelected(.harder)
        model.lengthSelected(15)
        #expect(manager.lastStartedSeries(in: .chess) == nil)
        let chosen = try #require(model.startTapped())
        let checkers = factory.viewModel(discipline: .russian)
        await checkers.screenLoadTaskStarted()

        // Then
        #expect(manager.lastStartedSeries(in: .russian) == nil)
        #expect(checkers.draft.themes == [.capture, .kings])
        #expect(manager.lastStartedSeries(in: .chess) == chosen)

        // When
        model.lengthSelected(20)
        model.difficultySelected(.easier)
        model.themeTapped(.mate)
        let reopened = factory.viewModel(discipline: .chess)
        await reopened.screenLoadTaskStarted()

        // Then
        #expect(chosen.themes == [.fork])
        #expect(chosen.length == 15)
        #expect(chosen.difficulty == .harder)
        #expect(reopened.configuration == chosen)
    }

    @Test
    func `resuming an active run preserves saved settings until a replacement starts`() async throws {
        // Given
        let manager = StubSetupManager(counts: nil)
        let runs = TrainingRuns()
        let factory = TrainingSetupFactory(manager: manager, runs: runs)
        let model = factory.viewModel(discipline: .chess)
        await model.screenLoadTaskStarted()
        let saved = try #require(model.startTapped())
        model.lengthSelected(15)
        let active = try #require(model.configuration)
        runs.start(TrainingSeriesRun(series: active))

        // When
        let reopened = factory.viewModel(discipline: .chess)
        await reopened.screenLoadTaskStarted()
        let resumed = reopened.startTapped()

        // Then
        #expect(resumed == active)
        #expect(manager.lastStartedSeries(in: .chess) == saved)
        reopened.lengthSelected(20)
        let replacement = try #require(reopened.startTapped())
        #expect(replacement.length == 20)
        #expect(manager.lastStartedSeries(in: .chess) == replacement)
    }

    @Test
    func `selecting all adjusts the length and clearing preserves the last start`() async throws {
        // Given
        let manager = StubSetupManager(counts: nil)
        let factory = TrainingSetupFactory(manager: manager, runs: TrainingRuns())
        let model = factory.viewModel(discipline: .chess)
        await model.screenLoadTaskStarted()
        model.lengthSelected(5)
        let saved = try #require(model.startTapped())

        // When
        model.allTapped()
        #expect(model.configuration?.length == 10)
        #expect(model.configuration?.themes.count == 8)
        model.allTapped()

        // Then
        #expect(!model.canStart)
        #expect(model.startTapped() == nil)
        #expect(manager.lastStartedSeries(in: .chess) == saved)
    }

    @Test
    func `select all skips unavailable topics and rejects lengths that cannot fit`() async {
        // Given
        let manager = StubSetupManager(counts: [.fork: 3, .mate: 2])
        let model = TrainingSetupFactory(manager: manager, runs: TrainingRuns()).viewModel(discipline: .chess)
        await model.screenLoadTaskStarted()
        #expect(model.draft.themes == [.fork])

        // When
        model.allTapped()
        model.themeTapped(.pin)
        model.lengthSelected(10)

        // Then
        #expect(model.configuration?.themes == [.fork, .mate])
        #expect(model.configuration?.length == 5)
        model.allTapped()
        #expect(model.draft.themes.isEmpty)
        #expect(!model.canStart)
    }
}
