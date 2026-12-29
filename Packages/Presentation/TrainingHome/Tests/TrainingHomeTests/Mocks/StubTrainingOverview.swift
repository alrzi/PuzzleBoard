// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import Synchronization

final nonisolated class StubTrainingOverview: TrainingOverview {
    private let today: Mutex<[Discipline: Set<Puzzle.ID>]>

    init(today: [Discipline: Set<Puzzle.ID>]) {
        self.today = Mutex(today)
    }

    func complete(_ id: Puzzle.ID, in discipline: Discipline) {
        _ = today.withLock { $0[discipline, default: []].insert(id) }
    }

    func completedPuzzleIDs() async -> [Discipline: Set<Puzzle.ID>] {
        today.withLock { $0 }
    }

    func completionCounts(in interval: DateInterval, calendar: Calendar) -> [Date: [Discipline: Int]] {
        let date = calendar.startOfDay(for: .now)
        guard interval.start <= date, date < interval.end else {
            return [:]
        }
        return [date: today.withLock { $0.mapValues(\.count) }]
    }
}
