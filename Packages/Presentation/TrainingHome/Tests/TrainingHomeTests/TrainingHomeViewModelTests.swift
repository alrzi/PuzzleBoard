// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing
@testable import TrainingHome

@Suite("Home training progress")
struct TrainingHomeViewModelTests {
    @Test
    func `download progress and pause leave the training list unchanged`() async {
        // Given
        let catalog = StubPuzzleCatalog(
            available: [.chess: ["first"]],
            updates: [.available(bytes: 100), .preparing, .downloading(percent: 7), .paused(percent: 7), .preparing],
        )
        let home = TrainingHomeFactory(
            logger: TestLogger(),
            dashboard: TrainingDashboardLoader(puzzleCatalog: catalog, progress: StubTrainingOverview(today: [:])),
            subviewsFactory: TrainingHomeSubviewsFactory(logger: TestLogger(), downloads: catalog),
        ).viewModel()
        await home.screenLoadTaskStarted()
        let attempt = home.loadAttempt

        // When
        await home.downloadUpdatesStarted()

        // Then
        #expect(home.loadAttempt == attempt)
        #expect(home.trackList.downloadState == .paused(percent: 7))
        #expect(await catalog.countReads == Discipline.allCases.count)
    }

    @Test
    func `installing the full catalog refreshes cached chess totals`() async {
        // Given
        let catalog = StubPuzzleCatalog(available: [.chess: ["first"]])
        let dashboard = TrainingDashboardLoader(puzzleCatalog: catalog, progress: StubTrainingOverview(today: [:]))
        let home = TrainingHomeFactory(
            logger: TestLogger(),
            dashboard: dashboard,
            subviewsFactory: TrainingHomeSubviewsFactory(logger: TestLogger(), downloads: catalog),
        ).viewModel()
        await home.screenLoadTaskStarted()
        let attempt = home.loadAttempt

        // When
        await home.downloadUpdatesStarted()
        await home.screenLoadTaskStarted()

        // Then
        #expect(home.trackList.downloadState == .installed)
        #expect(home.loadAttempt != attempt)
        #expect(await catalog.countReads == Discipline.allCases.count + 1)
    }

    @Test
    func `tracks count available puzzles while the daily total includes removed puzzles`() async {
        // Given
        let first: Puzzle.ID = "first"
        let second: Puzzle.ID = "second"
        let removed: Puzzle.ID = "removed"
        let catalog = StubPuzzleCatalog(available: [.chess: [first, second]])
        let progress = StubTrainingOverview(today: [.chess: [first, removed]])

        // When
        let dashboard = TrainingDashboardLoader(puzzleCatalog: catalog, progress: progress)
        let home = TrainingHomeFactory(
            logger: TestLogger(),
            dashboard: dashboard,
            subviewsFactory: TrainingHomeSubviewsFactory(logger: TestLogger(), downloads: catalog),
        ).viewModel()

        // Then
        guard case .loading = home.loadState else {
            Issue.record("Expected loading before the first read")
            return
        }
        #expect(await catalog.countReads == 0)

        // When
        await home.screenLoadTaskStarted()

        // Then
        #expect(home.trackList.tracks.first { $0.discipline == .chess }?.solved == 1)
        #expect(home.loadState.overview?.week.todayCount == 2)

        // When
        progress.complete(second, in: .chess)
        home.dayMayHaveChanged()
        await home.screenLoadTaskStarted()

        // Then
        #expect(home.trackList.tracks.first { $0.discipline == .chess }?.solved == 2)
        #expect(home.loadState.overview?.week.todayCount == 3)
        #expect(await catalog.countReads == Discipline.allCases.count)
    }

    @Test
    func `a failed first read can be retried on the same screen`() async {
        // Given
        let catalog = StubPuzzleCatalog(available: [:])
        let dashboard = TrainingDashboardLoader(puzzleCatalog: catalog, progress: StubTrainingOverview(today: [:]))
        let logger = TestLogger()
        let home = TrainingHomeFactory(
            logger: logger,
            dashboard: dashboard,
            subviewsFactory: TrainingHomeSubviewsFactory(logger: logger, downloads: catalog),
        ).viewModel()
        let initialAttempt = home.loadAttempt
        await catalog.failNextRead()

        // When
        await home.screenLoadTaskStarted()

        // Then
        guard case .failure(previous: nil) = home.loadState else {
            Issue.record("Expected a failed first read without a previous overview")
            return
        }

        // When
        home.retryTapped()
        await home.screenLoadTaskStarted()

        // Then
        #expect(logger.entries.map(\.event.description) == ["dashboard_load_failed"])
        #expect(logger.entries.first?.traceID != nil)
        #expect(home.loadAttempt != initialAttempt)
        guard case .content = home.loadState else {
            Issue.record("Expected the retry to display the overview")
            return
        }
        #expect(home.trackList.tracks.map(\.discipline) == Discipline.allCases)
    }

    @Test
    func `a failed refresh retains the last overview and a retry updates it`() async {
        // Given
        let catalog = StubPuzzleCatalog(available: [.chess: ["first", "second"]])
        let progress = StubTrainingOverview(today: [.chess: ["first"]])
        let dashboard = TrainingDashboardLoader(puzzleCatalog: catalog, progress: progress)
        let home = TrainingHomeFactory(
            logger: TestLogger(),
            dashboard: dashboard,
            subviewsFactory: TrainingHomeSubviewsFactory(logger: TestLogger(), downloads: catalog),
        ).viewModel()
        await home.screenLoadTaskStarted()

        // When
        progress.complete("second", in: .chess)
        home.dayMayHaveChanged()
        await catalog.failNextRead()
        await home.screenLoadTaskStarted()

        // Then
        guard case let .failure(previous) = home.loadState else {
            Issue.record("Expected the refresh error")
            return
        }
        #expect(previous?.week.todayCount == 1)
        #expect(home.trackList.tracks.first { $0.discipline == .chess }?.solved == 1)

        // When
        home.retryTapped()
        await home.screenLoadTaskStarted()

        // Then
        guard case let .content(overview) = home.loadState else {
            Issue.record("Expected the refreshed overview")
            return
        }
        #expect(overview.week.todayCount == 2)
        #expect(home.trackList.tracks.first { $0.discipline == .chess }?.solved == 2)
    }
}
