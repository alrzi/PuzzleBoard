// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

extension TrainingActivity {
    func trainingWeek(on date: Date, calendar: Calendar) async throws -> TrainingWeek {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date),
              let day = calendar.dateInterval(of: .day, for: date)
        else {
            throw CocoaError(.formatting)
        }
        let dates = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
        let interval = DateInterval(start: week.start, end: day.end)
        let counts = try await completionCounts(in: interval, calendar: calendar)
        let days = dates.map { date in
            TrainingWeek.Day(
                date: date,
                solved: date > day.start ? nil : counts[date, default: [:]].values.reduce(0, +),
            )
        }
        let active = days.filter { $0.date <= day.start }
        // A day still in progress doesn't break yesterday's streak.
        let completed = active.last?.solved == 0 ? active.dropLast() : active[...]
        var streak = completed.reversed().prefix { ($0.solved ?? 0) > 0 }.count
        if streak == completed.count {
            streak += try await precedingStreak(before: week.start, calendar: calendar)
        }
        return TrainingWeek(today: day.start, days: days, streak: streak)
    }

    private func precedingStreak(before start: Date, calendar: Calendar) async throws -> Int {
        var end = start
        var pageStart = start
        var counts: [Date: [Discipline: Int]] = [:]
        var length = 0
        while let previous = calendar.date(byAdding: .day, value: -1, to: end) {
            if previous < pageStart {
                try Task.checkCancellation()
                guard let earlier = calendar.date(byAdding: .day, value: -28, to: end) else {
                    break
                }
                counts = try await completionCounts(in: DateInterval(start: earlier, end: end), calendar: calendar)
                pageStart = earlier
            }
            guard counts[previous]?.values.contains(where: { $0 > 0 }) == true else {
                break
            }
            length += 1
            end = previous
        }
        return length
    }
}
