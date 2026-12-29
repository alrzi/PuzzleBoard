// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol TrainingActivity {
    func completionCounts(in interval: DateInterval, calendar: Calendar) async throws -> [Date: [Discipline: Int]]
}
