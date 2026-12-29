// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingCapabilities: Encodable {
    let charts: [String]
    let games = TrainingStatisticsParameters.Game.allCases.map(\.rawValue)
    let attempts = TrainingAttemptStatisticsQuery.Bucket.CodingKeys.allCases.filter { $0 != .bucket }
        .map(\.rawValue)
    let events = TrainingEventStatisticsQuery.Bucket.CodingKeys.allCases.filter { $0 != .bucket }.map(\.rawValue)
    var attemptGroupings: [String] = []
    var eventGroupings: [String] = []

    init(charts: [String]) {
        self.charts = charts
        for grouping in TrainingStatisticsParameters.Grouping.allCases {
            switch grouping.source {
            case .attempts: attemptGroupings.append(grouping.rawValue)
            case .events: eventGroupings.append(grouping.rawValue)
            }
        }
    }
}
