// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

public struct TrainingSetupFactory {
    private let manager: any TrainingSetupManaging
    private let runs: any TrainingRunsProviding

    public init(manager: any TrainingSetupManaging, runs: any TrainingRunsProviding) {
        self.runs = runs
        self.manager = manager
    }

    public func viewModel(discipline: Discipline) -> TrainingSetupViewModel {
        TrainingSetupViewModel(discipline: discipline, run: runs.current[discipline], manager: manager)
    }

    public static func view(
        viewModel: TrainingSetupViewModel,
        onCloseTapped: @escaping () -> Void,
        onStartTapped: @escaping (TrainingSeries) -> Void,
        onReviewTapped: @escaping () -> Void,
    ) -> some View {
        TrainingSetupView(viewModel: viewModel) { event in
            switch event {
            case .closeTapped: onCloseTapped()
            case let .startTapped(series): onStartTapped(series)
            case .reviewTapped: onReviewTapped()
            }
        }
    }
}
