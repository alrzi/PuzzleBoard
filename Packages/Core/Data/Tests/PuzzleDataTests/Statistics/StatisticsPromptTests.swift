// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzleData
import Testing

@Suite("Training report instructions")
struct StatisticsPromptTests {
    @Test
    func `the prompt uses the supplied clock and the component guide exactly once`() {
        // Given
        let format = StatisticsReportFormat(componentGuide: "report-schema", charts: ["bars"])
        let timeZone = TimeZone.gmt
        let prompt = StatisticsPrompt(timeZone: timeZone)

        // When
        let text = prompt.make(format: format, language: "ru", now: Date(timeIntervalSince1970: 0))

        // Then
        #expect(text.components(separatedBy: "report-schema").count == 2)
        #expect(text.contains("default language ru, local time 1970-01-01T00:00:00Z"))
        #expect(text.contains("time zone \(timeZone.identifier)"))
    }
}
