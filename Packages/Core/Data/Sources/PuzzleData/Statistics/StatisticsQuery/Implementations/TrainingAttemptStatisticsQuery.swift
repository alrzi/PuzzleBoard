// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

struct TrainingAttemptStatisticsQuery: StatisticsQuery {
    struct Bucket: Codable, FetchableRecord {
        enum CodingKeys: String, CodingKey, CaseIterable {
            case bucket
            case attempts
            case independent
            case hinted
            case revealed
            case skipped
            case mistakes
            case independentPercent
        }

        let bucket: String
        let attempts: Int
        let independent: Int
        let hinted: Int
        let revealed: Int
        let skipped: Int
        let mistakes: Int
        let independentPercent: Double
    }

    let grouping: SQL

    func groupedStatistics(for filter: StatisticsFilter) -> SQL {
        """
        SELECT \(literal: grouping) AS bucket,
               COUNT(*) AS attempts,
               SUM(outcome = 'independent') AS independent,
               SUM(outcome = 'hinted') AS hinted,
               SUM(outcome = 'revealed') AS revealed,
               SUM(outcome = 'skipped') AS skipped,
               SUM(mistake_count) AS mistakes,
               ROUND(100.0 * SUM(outcome = 'independent') / COUNT(*), 1) AS independentPercent
        FROM training_attempt
        WHERE \(literal: filter.predicate)
        GROUP BY bucket ORDER BY bucket
        """
    }
}
