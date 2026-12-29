// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct StatisticsRequest: Sendable {
    public let question: String
    public let history: [StatisticsExchange]
    public let format: StatisticsReportFormat
    public let language: String

    public init(question: String, history: [StatisticsExchange], format: StatisticsReportFormat, language: String) {
        self.question = question
        self.history = Self.recentHistory(history)
        self.format = format
        self.language = language
    }

    public static func recentHistory(_ exchanges: [StatisticsExchange]) -> [StatisticsExchange] {
        Array(exchanges.suffix(8))
    }
}
