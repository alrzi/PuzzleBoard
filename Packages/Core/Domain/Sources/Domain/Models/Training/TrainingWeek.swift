// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct TrainingWeek: Sendable {
    public struct Day: Identifiable, Sendable {
        public let date: Date
        public let solved: Int?

        public var id: Date {
            date
        }
    }

    public let today: Date
    public let days: [Day]
    public let streak: Int

    public var total: Int {
        days.compactMap(\.solved).reduce(0, +)
    }

    public var todayCount: Int {
        days.first { $0.date == today }?.solved ?? 0
    }
}
