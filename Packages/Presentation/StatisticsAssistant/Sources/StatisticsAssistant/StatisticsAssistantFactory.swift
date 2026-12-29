// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import LoggingAPI
import ReportCharts
import SwiftUI

public struct StatisticsAssistantFactory {
    private let logger: any Logger
    private let agent: any StatisticsAgent
    private let practice: PracticeAvailability
    private let subviewsFactory: StatisticsAssistantSubviewsFactory

    public init(
        logger: any Logger,
        agent: any StatisticsAgent,
        trainingManager: any TrainingSetupManaging,
        runs: any TrainingRunsProviding,
        subviewsFactory: StatisticsAssistantSubviewsFactory,
    ) {
        practice = PracticeAvailability(manager: trainingManager, runs: runs)
        self.subviewsFactory = subviewsFactory
        self.logger = logger
        self.agent = agent
    }

    public func viewModel(initialInput: ChatInput?) -> StatisticsAssistantViewModel {
        StatisticsAssistantViewModel(
            logger: logger,
            agent: agent,
            initialInput: initialInput,
            practice: practice,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: subviewsFactory,
        )
    }

    public static func view(
        viewModel: StatisticsAssistantViewModel,
        onPracticeTapped: @escaping (TrainingSeries) -> Void,
        onDoneTapped: @escaping () -> Void,
    ) -> some View {
        StatisticsAssistantView(viewModel: viewModel) { event in
            switch event {
            case let .practiceTapped(series): onPracticeTapped(series)
            case .doneTapped: onDoneTapped()
            }
        }
    }
}
