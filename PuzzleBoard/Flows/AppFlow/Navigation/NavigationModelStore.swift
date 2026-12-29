// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Observation

@MainActor
@Observable
final class NavigationModelStore<Value: RouteRepresentable> {
    private var values: [Value.Route: Value] = [:]

    private(set) var path: [Value.Route] = []

    func updatePath(_ newPath: [Value.Route]) {
        path = newPath
        let activeRoutes = Set(newPath)
        values = values.filter { activeRoutes.contains($0.key) }
    }

    func value(for route: Value.Route) -> Value? {
        values[route]
    }

    func show(_ value: Value) {
        values[value.route] = value
        if path.last != value.route {
            updatePath(path + [value.route])
        }
    }
}
