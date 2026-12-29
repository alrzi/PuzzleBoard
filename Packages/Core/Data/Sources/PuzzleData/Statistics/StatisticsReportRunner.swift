// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarness
import AgentHarnessAPI
import Domain
import Foundation

struct StatisticsReportRunner {
    private let queryExecutor: StatisticsQueryExecutor
    private let model: any AgentModel
    private let prompt: StatisticsPrompt

    init(
        queryExecutor: StatisticsQueryExecutor,
        model: any AgentModel,
        prompt: StatisticsPrompt,
    ) {
        self.prompt = prompt
        self.queryExecutor = queryExecutor
        self.model = model
    }

    func run(_ request: StatisticsRequest, modelSlug: String) async throws -> StatisticsResponse {
        let now = Date()
        let instructions = prompt.make(format: request.format, language: request.language, now: now)
        let turn = StatisticsReportTurn(
            statistics: TrainingStatisticsReader(queryExecutor: queryExecutor, now: now),
            charts: request.format.charts,
        )
        let previous = request.history.flatMap { exchange -> [AgentMessage] in
            [
                .user(.init(content: [.text(.init(value: exchange.question))])),
                .assistant(.init(text: exchange.answer)),
            ]
        }
        var session = AgentHarnessFactory.makeSession(
            model: model,
            tools: turn.makeTools(),
            instructions: instructions,
            maxRounds: 6,
            retainImagesInHistory: false,
            initialHistory: previous,
        )
        let result = try await session.run([.text(.init(value: request.question))], modelID: modelSlug, context: ())
        try Task.checkCancellation()
        guard case let .reply(reply) = result else {
            throw StatisticsAgentError.invalidReport
        }
        return try turn.response(from: Data(reply.text.utf8))
    }
}
