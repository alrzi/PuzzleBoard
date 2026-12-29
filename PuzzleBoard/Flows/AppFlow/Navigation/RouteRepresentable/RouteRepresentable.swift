// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

protocol RouteRepresentable {
    associatedtype Route: Hashable

    var route: Route { get }
}
