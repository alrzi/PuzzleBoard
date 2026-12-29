// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

final class TrainingDashboardLoader: TrainingDashboardLoading {
    private let puzzleCatalog: any PuzzleCatalog
    private let progress: any TrainingOverview

    init(puzzleCatalog: any PuzzleCatalog, progress: any TrainingOverview) {
        self.puzzleCatalog = puzzleCatalog
        self.progress = progress
    }

    func load(
        on date: Date,
        calendar: Calendar,
        knownTotals: [Discipline: Int],
    ) async throws -> TrainingDashboard {
        let completed = try await progress.completedPuzzleIDs()
        let week = try await progress.trainingWeek(on: date, calendar: calendar)
        var tracks: [TrackProgress] = []
        for discipline in Discipline.allCases {
            try Task.checkCancellation()
            let total: Int = if let cached = knownTotals[discipline] {
                cached
            }
            else {
                try await puzzleCatalog.puzzleCount(in: discipline)
            }
            let ids = completed[discipline, default: []]
            let missing = try await puzzleCatalog.missingCount(in: discipline, among: ids)
            tracks.append(TrackProgress(discipline: discipline, solved: ids.count - missing, total: total))
        }
        return TrainingDashboard(week: week, tracks: tracks)
    }
}
