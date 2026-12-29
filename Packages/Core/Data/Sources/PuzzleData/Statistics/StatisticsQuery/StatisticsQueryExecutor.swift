// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

struct StatisticsQueryExecutor {
    struct GroupLimitExceeded: Error {
        let maximumGroups: Int
    }

    private static let maximumGroups = 366
    private let connection: @Sendable () async throws -> any DatabaseReader

    init(connection: @escaping @Sendable () async throws -> any DatabaseReader) {
        self.connection = connection
    }

    func execute<Query: StatisticsQuery>(_ query: Query, filter: StatisticsFilter) async throws -> [Query.Bucket] {
        try await connection().read { database in
            // Fetch one extra group so the agent never presents a truncated report as complete.
            let groupedStatistics = query.groupedStatistics(for: filter)
            let statisticsRequest: SQLRequest<Query.Bucket> = """
            \(literal: groupedStatistics) LIMIT \(Self.maximumGroups + 1)
            """
            let groups = try statisticsRequest.fetchAll(database)
            guard groups.count <= Self.maximumGroups else {
                throw GroupLimitExceeded(maximumGroups: Self.maximumGroups)
            }
            return groups
        }
    }
}
