// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol TrainingDashboardLoading {
    func load(on date: Date, calendar: Calendar, knownTotals: [Discipline: Int]) async throws -> TrainingDashboard
}
