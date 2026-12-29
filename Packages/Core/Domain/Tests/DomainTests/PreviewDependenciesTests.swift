// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    @testable import Domain
    import Foundation
    import Testing

    struct PreviewDependenciesTests {
        @Test
        func `previews load the sample dashboard and practice puzzle`() async throws {
            // Given
            let loader = PreviewOverview()
            let plan: any TrainingPlan = PreviewPlan()

            // When
            let dashboard = try await loader.load(on: .now, calendar: .current, knownTotals: [:])
            let puzzle = try await plan.next(in: .chess)

            // Then
            #expect(dashboard.tracks.first { $0.discipline == .chess }?.solved == 24)
            #expect(puzzle?.id == "queen-mate")
        }

        @Test
        func `changing the theme affects only the current preview`() async {
            // Given
            let first = PreviewAppearance()
            let second = PreviewAppearance()

            // When
            await first.set(.theme(.ocean))

            // Then
            let selected = await first.lastSelectedAppearance
            let original = await second.lastSelectedAppearance
            #expect(selected.theme == .ocean)
            #expect(original.theme == .forest)
        }

        @Test
        func `a stale update cannot replace the current preview run`() throws {
            // Given
            let runs = PreviewRuns()
            let series = try #require(TrainingSeries(
                discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
            ))
            let previous = TrainingSeriesRun(series: series)
            let current = TrainingSeriesRun(series: series)
            runs.start(previous)

            // When
            runs.start(current)
            runs.update(previous)

            // Then
            #expect(runs.current[.chess]?.id == current.id)
        }

        @Test
        func `statistics previews use the supplied report`() async throws {
            // Given
            let agent = PreviewAgent { .report(Data($0.question.utf8)) }
            let request = StatisticsRequest(
                question: "Preview",
                history: [],
                format: StatisticsReportFormat(componentGuide: "", charts: []),
                language: "en",
            )

            // When
            let response = try await agent.report(request)

            // Then
            switch response {
            case let .report(data): #expect(data == Data(request.question.utf8))
            }
        }
    }
#endif
