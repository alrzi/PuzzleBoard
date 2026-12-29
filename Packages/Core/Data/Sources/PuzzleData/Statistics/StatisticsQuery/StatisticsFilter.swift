// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import GRDB

struct StatisticsFilter {
    let discipline: TrainingStatisticsParameters.Game
    let interval: DateInterval

    var predicate: SQL {
        """
        occurred_at >= \(interval.start.timeIntervalSince1970) AND occurred_at < \(interval.end.timeIntervalSince1970)
        AND (\(discipline.rawValue) = 'all' OR discipline = \(discipline.rawValue))
        """
    }
}
