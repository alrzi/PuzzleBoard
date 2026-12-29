// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarness
import AgentHarnessAPI
import Domain
import Foundation

/// Tool results authorize replies only during the current question.
final class StatisticsReportTurn {
    private let statistics: TrainingStatisticsReader
    private let charts: [String]
    private var listedCapabilities = false

    init(statistics: TrainingStatisticsReader, charts: [String]) {
        self.statistics = statistics
        self.charts = charts
    }

    func makeTools() -> some AgentTools<Void> {
        let tools: [any AgentTool<ToolInvocation>] = [
            FunctionTool(text: readStatistics),
            FunctionTool(text: comparePeriods),
            FunctionTool(text: listCapabilities),
        ]
        return AgentHarnessFactory.makeTools(tools: tools) { invoke, _ in try await invoke() }
    }

    func response(from data: Data) throws(StatisticsAgentError) -> StatisticsResponse {
        let document = try? JSONCodec.decode(Document.self, from: data)
        let allowed = document?.root.type == "capabilities" ? listedCapabilities : statistics.hasReadStatistics
        guard allowed else {
            throw StatisticsAgentError.invalidReport
        }
        return .report(data)
    }

    private func listCapabilities(_: TrainingCapabilitiesParameters) throws -> String {
        guard !statistics.hasReadStatistics else {
            return "Return an answer using the statistics already read."
        }
        let text = try JSONCodec.string(TrainingCapabilities(charts: charts))
        listedCapabilities = true
        return text
    }

    private func readStatistics(_ query: TrainingStatisticsParameters) async throws -> String {
        guard !listedCapabilities else {
            return "Return only the requested list of examples."
        }
        return try await statistics.read(query)
    }

    private func comparePeriods(_ query: TrainingComparisonParameters) async throws -> String {
        guard !listedCapabilities else {
            return "Return only the requested list of examples."
        }
        return try await statistics.compare(query)
    }

    private struct Document: Decodable {
        struct Root: Decodable {
            let type: String
        }

        let root: Root
    }
}
