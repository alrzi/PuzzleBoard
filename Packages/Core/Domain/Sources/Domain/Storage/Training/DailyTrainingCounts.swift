// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol DailyTrainingCounts {
    func counts(on date: Date, calendar: Calendar) async throws -> [Discipline: Int]
}

public extension DailyTrainingCounts {
    func counts(on date: Date) async throws -> [Discipline: Int] {
        try await counts(on: date, calendar: .autoupdatingCurrent)
    }

    func count(on date: Date, calendar: Calendar) async throws -> Int {
        try await counts(on: date, calendar: calendar).values.reduce(0, +)
    }
}
