// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Testing

struct StatisticsRequestTests {
    @Test
    func `a request retains only the eight latest exchanges in order`() {
        // Given
        let history = (0..<12).map { StatisticsExchange(question: String($0), answer: "Answer") }

        // When
        let request = StatisticsRequest(
            question: "Next",
            history: history,
            format: StatisticsReportFormat(componentGuide: "", charts: []),
            language: "en",
        )

        // Then
        #expect(request.history.map(\.question) == (4..<12).map(String.init))
    }
}
