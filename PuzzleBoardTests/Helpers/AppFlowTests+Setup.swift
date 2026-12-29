// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Appearance
import BoardUI
@testable import Domain
import Foundation
@testable import PuzzleBoard
@testable import PuzzleData
@testable import PuzzlePractice
import StatisticsAssistant
import Testing
import TrainingHome
import TrainingSetup

extension AppFlowTests {
    func makePuzzleCatalog() throws -> SQLitePuzzleCatalog {
        let files = PuzzleCatalogFiles(storage: LocalFileStorage())
        let puzzleDatabase = PuzzleCatalogDatabase(installedURL: files.installed, expectedBytes: files.release.bytes)
        return try SQLitePuzzleCatalog(database: puzzleDatabase.openStarter())
    }

    func activePractice(in flow: AppFlow) throws -> PuzzlePracticeViewModel {
        let model: PuzzlePracticeViewModel? = if case let .practice(_, training) = flow.currentRouteModel {
            training.practice
        }
        else {
            nil
        }
        return try #require(model)
    }

    func solve(_ current: PracticeBoardModel, in practice: PuzzlePracticeViewModel) {
        for (ply, move) in current.puzzle.solution.enumerated() where ply.isMultiple(of: 2) {
            let path = current.session.expectedPath
            for square in path {
                practice.boardEventReceived(.squareTapped(square), from: ObjectIdentifier(current))
            }
            if let promotion = move.promotion, let landing = path.last {
                practice.boardEventReceived(.promotionSelected(promotion, at: landing), from: ObjectIdentifier(current))
            }
            for _ in current.session.replySteps {
                practice.boardEventReceived(.replyLanded, from: ObjectIdentifier(current))
            }
        }
    }

    func progressAppeared(in practice: PuzzlePracticeViewModel) async throws {
        let progress: PracticeProgressModel? = if case let .playing(_, model) = practice.state {
            model
        }
        else {
            nil
        }
        try await #require(progress).screenDidAppear()
    }

    func board(in practice: PuzzlePracticeViewModel) throws -> PracticeBoardModel {
        let board: PracticeBoardModel? = if case let .playing(model, _) = practice.state {
            model
        }
        else {
            nil
        }
        return try #require(board)
    }

    func makeAppearanceFlow() throws -> AppFlow {
        let progress = try TrainingProgress.inMemory()
        let puzzleCatalog = try makePuzzleCatalog()
        return makeFlow(plan: StubTrainingPlan(result: .success(nil)), puzzleCatalog: puzzleCatalog, progress: progress)
    }

    func makeFlow(
        plan: any TrainingPlan,
        puzzleCatalog: SQLitePuzzleCatalog,
        progress: TrainingProgress,
    ) -> AppFlow {
        makeFlow(
            plan: plan,
            puzzleCatalog: puzzleCatalog,
            progress: progress,
            practiceProgress: PracticeProgressManager(storage: progress),
            agent: StubStatisticsAgent(),
        )
    }

    func makeFlow(
        plan: any TrainingPlan,
        puzzleCatalog: SQLitePuzzleCatalog,
        progress: TrainingProgress,
        practiceProgress: any PracticeProgressManaging,
        agent: any StatisticsAgent,
    ) -> AppFlow {
        let manager = BoardAppearanceManager(preferences: StubAppearancePreferences())
        let runs = TrainingRuns()
        let trainingManager = TrainingSetupManager(puzzleCatalog: puzzleCatalog, preferences: StubSeriesPreferences())
        let subviews = PuzzlePracticeSubviewsFactory(
            logger: FlowTestLogger(),
            progress: practiceProgress,
            onboarding: StubPracticeOnboarding(),
            clock: ContinuousClock(),
        )
        return AppFlow(
            publisher: progress,
            appearanceManager: manager,
            appearanceFactory: AppearanceFactory(manager: manager),
            homeFactory: TrainingHomeFactory(
                logger: FlowTestLogger(),
                dashboard: TrainingDashboardLoader(puzzleCatalog: puzzleCatalog, progress: progress),
                subviewsFactory: TrainingHomeSubviewsFactory(
                    logger: FlowTestLogger(),
                    downloads: StubCatalogDownloads(),
                ),
            ),
            flowFactory: AppFlowFactory(
                practiceFactory: PuzzlePracticeFactory(
                    plan: plan,
                    logger: FlowTestLogger(),
                    progress: practiceProgress,
                    runs: runs,
                    subviewsFactory: subviews,
                ),
                setupFactory: TrainingSetupFactory(
                    manager: trainingManager,
                    runs: runs,
                ),
            ),
            assistantFactory: StatisticsAssistantFactory(
                logger: FlowTestLogger(),
                agent: agent,
                trainingManager: trainingManager,
                runs: runs,
                subviewsFactory: StatisticsAssistantSubviewsFactory(
                    makeComposerModel: QuestionComposerFactory.makeQuestionComposerModel,
                ),
            ),
        )
    }

    func waitUntil(_ description: String, _ predicate: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(5)
        while !predicate(), ContinuousClock.now < deadline {
            try Task.checkCancellation()
            await Task.yield()
        }
        try #require(predicate(), Comment(rawValue: description))
    }
}
