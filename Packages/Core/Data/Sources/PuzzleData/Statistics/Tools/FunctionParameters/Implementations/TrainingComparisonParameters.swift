// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingComparisonParameters: FunctionParameters {
    enum CodingKeys: String, CodingKey, CaseIterable {
        case discipline
        case grouping
        case start
        case split
        case end
    }

    static let name = "compare_training_periods"
    static let toolDescription = """
    Compare adjacent training periods [start, split) and [split, end) with the same discipline and grouping.
    Provide three strictly increasing ISO 8601 timestamps with seconds and offsets. Use comparable durations.
    Returns previous and current aggregates. Empty groups mean insufficient evidence.
    """
    static let schema = FunctionSchema.object(CodingKeys.self) { key in
        switch key {
        case .discipline: .choices(TrainingStatisticsParameters.Game.self)
        case .grouping: .choices(TrainingStatisticsParameters.Grouping.self)
        case .start, .split, .end: .string
        }
    }

    let discipline: TrainingStatisticsParameters.Game
    let grouping: TrainingStatisticsParameters.Grouping
    let start: String
    let split: String
    let end: String
}
