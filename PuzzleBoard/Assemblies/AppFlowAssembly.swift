// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Appearance
import BoardUI
import Domain
import LoggingAPI
import PuzzlePractice
import StatisticsAssistant
import TrainingHome
import TrainingSetup

struct AppFlowAssembly {
    private let publisher: any DailyProgressPublishing
    private let domain: DomainAssembly
    private let appearance: any BoardAppearanceManaging
    private let runs: any TrainingRunsManaging
    private let downloads: any PuzzleCatalogDownloading
    private let agent: any StatisticsAgent
    private let logger: any Logger

    init(
        domain: DomainAssembly,
        publisher: any DailyProgressPublishing,
        appearance: any BoardAppearanceManaging,
        runs: any TrainingRunsManaging,
        downloads: any PuzzleCatalogDownloading,
        agent: any StatisticsAgent,
        logger: any Logger,
    ) {
        self.domain = domain
        self.publisher = publisher
        self.appearance = appearance
        self.runs = runs
        self.downloads = downloads
        self.agent = agent
        self.logger = logger
    }

    func makeFlow() -> AppFlow {
        AppFlow(
            publisher: publisher,
            appearanceManager: appearance,
            appearanceFactory: AppearanceFactory(manager: appearance),
            homeFactory: makeHome(),
            flowFactory: AppFlowFactory(
                practiceFactory: makePractice(),
                setupFactory: TrainingSetupFactory(manager: domain.makeTrainingSetup(), runs: runs),
            ),
            assistantFactory: makeAssistant(),
        )
    }

    private func makeHome() -> TrainingHomeFactory {
        TrainingHomeFactory(
            logger: logger,
            dashboard: domain.makeDashboard(),
            subviewsFactory: TrainingHomeSubviewsFactory(logger: logger, downloads: downloads),
        )
    }

    private func makePractice() -> PuzzlePracticeFactory {
        let progress = domain.makePracticeProgress()
        return PuzzlePracticeFactory(
            plan: domain.makeTrainingPlan(),
            logger: logger,
            progress: progress,
            runs: runs,
            subviewsFactory: PuzzlePracticeSubviewsFactory(
                logger: logger,
                progress: progress,
                onboarding: domain.makeOnboarding(),
                clock: ContinuousClock(),
            ),
        )
    }

    private func makeAssistant() -> StatisticsAssistantFactory {
        StatisticsAssistantFactory(
            logger: logger,
            agent: agent,
            trainingManager: domain.makeTrainingSetup(),
            runs: runs,
            subviewsFactory: StatisticsAssistantSubviewsFactory(
                makeComposerModel: QuestionComposerFactory.makeQuestionComposerModel,
            ),
        )
    }
}
