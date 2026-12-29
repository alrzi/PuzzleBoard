// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import LoggingAPI
import ReportCharts

struct StatisticsConversation {
    struct Message: Identifiable {
        let id = UUID()
        let actions = ChatActionHandler()
        let question: String
        var reply: Document<ReplyComponent>?
    }

    private let replyCatalogResult: Result<ReplyCatalog, any Error>
    private let logger: any Logger
    private let agent: any StatisticsAgent
    private let report: StatisticsReportModel
    private var chartOrder = AnswerChart.Kind.allCases.shuffled()

    private(set) var history: [StatisticsExchange] = []
    var messages: [Message] {
        report.messages
    }

    var pending: ArraySlice<Message> {
        report.pending
    }

    init(
        logger: any Logger,
        agent: any StatisticsAgent,
        report: StatisticsReportModel,
        replyCatalogResult: Result<ReplyCatalog, any Error>,
    ) {
        self.report = report
        self.replyCatalogResult = replyCatalogResult
        self.logger = logger
        self.agent = agent
    }

    mutating func clear() {
        report.clear()
        history.removeAll()
        chartOrder.shuffle()
    }

    mutating func submit(_ question: String) {
        report.submit(question)
    }

    mutating func removePending() {
        report.removePending()
    }

    mutating func complete(_ id: Message.ID, with reply: StatisticsReply) {
        guard let question = report.complete(id, with: reply) else {
            return
        }
        history.append(StatisticsExchange(question: question, answer: reply.answer))
        history = StatisticsRequest.recentHistory(history)
        for kind in reply.charts {
            chartOrder.removeAll { $0 == kind }
            chartOrder.append(kind)
        }
    }

    func reply(to question: String) async throws -> StatisticsReply {
        try await logger.trace {
            try await requestReply(to: question)
        }
    }

    private func requestReply(to question: String) async throws -> StatisticsReply {
        let replyCatalog: ReplyCatalog
        do {
            replyCatalog = try replyCatalogResult.get()
        }
        catch {
            if !Task.isCancelled, !(error is CancellationError) {
                logger.error(ConversationLogEvent.replyCatalogFailed)
            }
            throw error
        }
        let request = StatisticsRequest(
            question: question,
            history: history,
            format: replyCatalog.format(charts: chartOrder.map(\.rawValue)),
            language: Bundle.main.preferredLocalizations.first ?? "en",
        )
        let response = try await agent.report(request)
        try Task.checkCancellation()
        do {
            switch response {
            case let .report(data): return try await replyCatalog.decodeResponse(data)
            }
        }
        catch {
            if !Task.isCancelled, !(error is CancellationError) {
                logger.error(ConversationLogEvent.replyDecodingFailed)
            }
            throw error
        }
    }
}
