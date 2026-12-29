// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol StatisticsSession: Actor {
    func restore() async throws -> Bool
}
