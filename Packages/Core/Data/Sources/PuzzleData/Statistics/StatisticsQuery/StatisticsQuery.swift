// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

protocol StatisticsQuery: Sendable {
    associatedtype Bucket: FetchableRecord, Encodable, Sendable

    func groupedStatistics(for filter: StatisticsFilter) -> SQL
}
