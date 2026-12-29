// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Observation

@Observable
final class AppNavigation {
    let routes = NavigationModelStore<AppFlowRouteModel>()

    var path: [AppFlowRoute] {
        get { routes.path }
        set {
            guard newValue != routes.path else {
                return
            }
            if case let .practice(_, training) = currentRouteModel {
                guard training.canLeave else {
                    return
                }
                training.closed()
            }
            routes.updatePath(newValue)
        }
    }

    var currentRouteModel: AppFlowRouteModel? {
        routes.path.last.flatMap { routes.value(for: $0) }
    }
}
