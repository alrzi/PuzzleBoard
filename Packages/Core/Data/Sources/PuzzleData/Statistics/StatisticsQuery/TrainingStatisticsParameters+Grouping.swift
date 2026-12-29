// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

extension TrainingStatisticsParameters.Grouping {
    enum Source {
        case attempts(SQL)
        case events(SQL)
    }

    private static let timeBands: SQL = """
    CASE WHEN thinking_seconds < 2 THEN '0-2'
         WHEN thinking_seconds < 5 THEN '2-5'
         WHEN thinking_seconds < 10 THEN '5-10'
         WHEN thinking_seconds < 30 THEN '10-30'
         WHEN thinking_seconds IS NOT NULL THEN '30+' END
    """

    var source: Source {
        switch self {
        case .total: .attempts("'total'")
        case .discipline: .attempts("discipline")
        case .hour: .attempts("strftime('%H', occurred_at, 'unixepoch', 'localtime')")
        case .day: .attempts("strftime('%Y-%m-%d', occurred_at, 'unixepoch', 'localtime')")
        case .weekday: .attempts("strftime('%w', occurred_at, 'unixepoch', 'localtime')")
        case .weekdayHour: .attempts("strftime('%w-%H', occurred_at, 'unixepoch', 'localtime')")
        case .theme: .attempts("theme")
        case .ratingBand: .attempts("CAST(rating / 100 * 100 AS TEXT)")
        case .events: .events("'total'")
        case .eventDay: .events("strftime('%Y-%m-%d', occurred_at, 'unixepoch', 'localtime')")
        case .eventHour: .events("strftime('%H', occurred_at, 'unixepoch', 'localtime')")
        case .eventTheme: .events("theme")
        case .difficulty: .events("difficulty")
        case .moveNumber: .events("move_number")
        case .sessionMinutes: .events("CAST(session_seconds / 300 AS INTEGER) * 5")
        case .replay: .events("CASE WHEN is_replay THEN 'replay' ELSE 'original' END")
        case .skipMistakes: .events("CASE WHEN kind = 'skipped' THEN mistakes END")
        case .piece: .events("CASE WHEN thinking_seconds IS NOT NULL THEN piece END")
        case .selection: .events("selected_difficulty || '/' || COALESCE(selected_theme, 'any')")
        case .thinkingTime: .events(Self.timeBands)
        }
    }
}
