// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import StatisticsAssistant

func makeConversation(agent: StubStatisticsAgent) -> StatisticsConversation {
    StatisticsConversation(
        logger: TestLogger(),
        agent: agent,
        report: StatisticsReportModel(),
        replyCatalogResult: Result { try ReplyCatalog() },
    )
}
