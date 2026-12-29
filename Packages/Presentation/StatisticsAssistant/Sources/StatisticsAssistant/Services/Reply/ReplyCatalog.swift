// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import ReportCharts

struct ReplyCatalog {
    private nonisolated struct ParsedReply {
        let document: AgentUI.Document<ReplyComponent>
        let source: String
    }

    private let guide: String
    var practiceControls: PracticeControls?
    let reports: ComponentCatalog<ReplyComponent>

    init() throws {
        reports = try ComponentCatalog.standard(actions: ChatActionHandler.names, flags: ChatActionHandler.names)
        guide = reports.guide.joined(separator: "\n")
    }

    func decodeResponse(_ data: Data) async throws -> StatisticsReply {
        let parsed = try await Self.parseResponse(data, reports: reports)
        try Task.checkCancellation()
        return try StatisticsReply(document: parsed.document, source: parsed.source, controls: practiceControls)
    }

    func format(charts: [String]) -> StatisticsReportFormat {
        StatisticsReportFormat(componentGuide: guide, charts: charts)
    }

    func decode(_ data: Data) throws -> StatisticsReply {
        let parsed = try Self.parse(data, reports: reports)
        return try StatisticsReply(document: parsed.document, source: parsed.source, controls: practiceControls)
    }

    @concurrent
    private static func parseResponse(
        _ data: Data,
        reports: ComponentCatalog<ReplyComponent>,
    ) async throws -> ParsedReply {
        try Task.checkCancellation()
        return try parse(data, reports: reports)
    }

    private nonisolated static func parse(
        _ data: Data,
        reports: ComponentCatalog<ReplyComponent>,
    ) throws -> ParsedReply {
        let document = try reports.decode(data)
        guard document.issues.isEmpty, let source = String(data: data, encoding: .utf8) else {
            throw StatisticsAgentError.invalidReport
        }
        return ParsedReply(document: document, source: source)
    }
}
