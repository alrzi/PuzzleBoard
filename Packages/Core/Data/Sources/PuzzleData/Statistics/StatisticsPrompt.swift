// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

struct StatisticsPrompt {
    private let timeZone: TimeZone

    init(timeZone: TimeZone) {
        self.timeZone = timeZone
    }

    func make(format: StatisticsReportFormat, language: String, now: Date) -> String {
        let clock = ISO8601DateFormatter()
        clock.timeZone = timeZone
        return """
        Return only compact JSON in the language of the question. Omit defaults and unused fields.
        Training report components and modifiers:
        \(format.componentGuide)

        \(TrainingReportInstructions(format: format).text)
        For all requests: default language \(language), local time \(clock.string(from: now)),
        time zone \(timeZone.identifier).
        """
    }
}
