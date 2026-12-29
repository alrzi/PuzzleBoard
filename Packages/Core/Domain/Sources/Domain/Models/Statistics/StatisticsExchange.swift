// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct StatisticsExchange: Sendable {
    public let question: String
    public let answer: String

    public init(question: String, answer: String) {
        self.question = question
        self.answer = answer
    }
}
