// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI
import SwiftUI

public struct TrainingHomeFactory {
    private let logger: any Logger
    private let dashboard: any TrainingDashboardLoading
    private let subviewsFactory: TrainingHomeSubviewsFactory

    public init(
        logger: any Logger,
        dashboard: any TrainingDashboardLoading,
        subviewsFactory: TrainingHomeSubviewsFactory,
    ) {
        self.subviewsFactory = subviewsFactory
        self.logger = logger
        self.dashboard = dashboard
    }

    public func viewModel() -> TrainingHomeViewModel {
        TrainingHomeViewModel(logger: logger, dashboard: dashboard, subviewsFactory: subviewsFactory)
    }

    public static func view(
        viewModel: TrainingHomeViewModel,
        onDisciplineSelected: @escaping (Discipline) -> Void,
        onAppearanceTapped: @escaping () -> Void,
        onInputTapped: @escaping () -> Void,
        onVoiceTapped: @escaping () -> Void,
        onChatTapped: @escaping () -> Void,
    ) -> some View {
        TrainingHomeView(viewModel: viewModel) { event in
            switch event {
            case let .disciplineSelected(discipline): onDisciplineSelected(discipline)
            case .appearanceTapped: onAppearanceTapped()
            case .inputTapped: onInputTapped()
            case .voiceTapped: onVoiceTapped()
            case .chatTapped: onChatTapped()
            }
        }
    }
}
