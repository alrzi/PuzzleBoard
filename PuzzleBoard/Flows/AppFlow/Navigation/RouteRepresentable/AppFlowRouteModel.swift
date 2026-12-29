// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import StatisticsAssistant

enum AppFlowRouteModel: @MainActor RouteRepresentable {
    case practice(Discipline, TrainingFlow)
    case assistant(StatisticsAssistantViewModel)

    var route: AppFlowRoute {
        switch self {
        case let .practice(discipline, _): .practice(discipline)
        case .assistant: .assistant
        }
    }
}
