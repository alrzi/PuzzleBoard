// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

final class TrainingStatisticsReader {
    private let queryExecutor: StatisticsQueryExecutor
    private let now: Date

    private(set) var hasReadStatistics = false

    init(queryExecutor: StatisticsQueryExecutor, now: Date) {
        self.queryExecutor = queryExecutor
        self.now = now
    }

    func read(_ query: TrainingStatisticsParameters) async throws -> String {
        let formatter = ISO8601DateFormatter()
        guard let start = query.start.isEmpty ? Date.distantPast : formatter.date(from: query.start),
              let end = query.end.isEmpty ? now : formatter.date(from: query.end),
              start < end
        else {
            return "Invalid time interval. Use ISO 8601 with seconds and time zone or empty strings."
        }
        let filter = StatisticsFilter(discipline: query.discipline, interval: DateInterval(start: start, end: end))
        do {
            let statistics: String = switch query.grouping.source {
            case let .attempts(grouping):
                try await encodedStatistics(TrainingAttemptStatisticsQuery(grouping: grouping), filter: filter)

            case let .events(grouping):
                try await encodedStatistics(TrainingEventStatisticsQuery(grouping: grouping), filter: filter)
            }
            hasReadStatistics = true
            return statistics
        }
        catch let error as StatisticsQueryExecutor.GroupLimitExceeded {
            return "More than \(error.maximumGroups) groups. Narrow the time range or choose another grouping."
        }
    }

    func compare(_ query: TrainingComparisonParameters) async throws -> String {
        let formatter = ISO8601DateFormatter()
        guard let start = formatter.date(from: query.start),
              let split = formatter.date(from: query.split),
              let end = formatter.date(from: query.end),
              start < split, split < end
        else {
            return "Expected start < split < end in ISO 8601."
        }
        let reader = TrainingStatisticsReader(queryExecutor: queryExecutor, now: now)
        let previous = try await reader.read(.init(
            discipline: query.discipline, grouping: query.grouping, start: query.start, end: query.split,
        ))
        guard reader.hasReadStatistics else {
            return previous
        }
        reader.hasReadStatistics = false
        let current = try await reader.read(.init(
            discipline: query.discipline, grouping: query.grouping, start: query.split, end: query.end,
        ))
        guard reader.hasReadStatistics else {
            return current
        }
        hasReadStatistics = true
        return #"{"previous":\#(previous),"current":\#(current)}"#
    }

    private func encodedStatistics(_ query: some StatisticsQuery, filter: StatisticsFilter) async throws -> String {
        let groups = try await queryExecutor.execute(query, filter: filter)
        return try JSONCodec.string(groups)
    }
}
