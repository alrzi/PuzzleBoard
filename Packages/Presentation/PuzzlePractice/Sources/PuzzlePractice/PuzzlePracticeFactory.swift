// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI
import SwiftUI

public struct PuzzlePracticeFactory {
    private let plan: any TrainingPlan
    private let logger: any Logger
    private let progress: any PracticeProgressManaging
    private let runs: any TrainingRunsManaging
    private let subviewsFactory: PuzzlePracticeSubviewsFactory

    public init(
        plan: any TrainingPlan,
        logger: any Logger,
        progress: any PracticeProgressManaging,
        runs: any TrainingRunsManaging,
        subviewsFactory: PuzzlePracticeSubviewsFactory,
    ) {
        self.plan = plan
        self.logger = logger
        self.progress = progress
        self.runs = runs
        self.subviewsFactory = subviewsFactory
    }

    public func viewModel(mode: PracticeMode) -> PuzzlePracticeViewModel {
        let selection = runs.beginPractice(mode)
        let loader = PracticePuzzleLoader(plan: plan, logger: logger)
        let journal = PracticeJournal(progress: progress, logger: logger)
        return PuzzlePracticeViewModel(
            selection: selection,
            runs: runs,
            loader: loader,
            journal: journal,
            subviewsFactory: subviewsFactory,
        )
    }

    public static func view(
        viewModel: PuzzlePracticeViewModel,
        onTrackFinished: @escaping () -> Void,
        onThemesTapped: @escaping () -> Void,
        onSeriesFinished: @escaping () -> Void,
    ) -> some View {
        PuzzlePracticeView(viewModel: viewModel) { event in
            switch event {
            case .trackExhausted: onTrackFinished()
            case .themesTapped: onThemesTapped()
            case .seriesFinished: onSeriesFinished()
            }
        }
    }
}
