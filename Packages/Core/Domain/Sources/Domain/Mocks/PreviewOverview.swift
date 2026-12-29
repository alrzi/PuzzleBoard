// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import Foundation

    struct PreviewOverview: TrainingDashboardLoading, TrainingActivity {
        func load(
            on date: Date,
            calendar: Calendar,
            knownTotals: [Discipline: Int],
        ) async throws -> TrainingDashboard {
            let solved: [Discipline: Int] = [.chess: 24, .russian: 3]
            let tracks = Discipline.allCases.map { discipline in
                TrackProgress(
                    discipline: discipline,
                    solved: solved[discipline, default: 0],
                    total: knownTotals[discipline] ?? 120,
                )
            }
            return try await TrainingDashboard(week: trainingWeek(on: date, calendar: calendar), tracks: tracks)
        }

        func completionCounts(in interval: DateInterval, calendar: Calendar) -> [Date: [Discipline: Int]] {
            var counts: [Date: [Discipline: Int]] = [:]
            let today = calendar.startOfDay(for: .now)
            for (offset, solved) in [4, 6, 2, 0, 5, 3, 4].enumerated() {
                if let day = calendar.date(byAdding: .day, value: -offset, to: today), interval.contains(day) {
                    counts[day] = [.chess: solved]
                }
            }
            return counts
        }
    }
#endif
