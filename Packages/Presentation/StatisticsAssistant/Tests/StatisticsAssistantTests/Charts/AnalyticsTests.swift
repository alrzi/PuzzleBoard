// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@Suite("Analytics components")
struct AnalyticsTests {
    @Test(arguments: ["barChart", "columnChart", "donutChart"], ["Fork", " Fork ", "   "])
    func `invalid category points to the second label`(kind: String, label: String) throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"\(kind)","props":{"title":"Topics","values":[
          {"label":"Fork","value":2},{"label":"\(label)","value":3}
        ]}}}
        """
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()

        // When
        do {
            _ = try catalog.decode(Data(json.utf8))
            Issue.record("Expected distinct categories")
        }
        catch let issue as UIIssue {
            // Then
            let expected = UIPath.root[.props].appending(BarChart.Field.values)[1].appending(ChartPoint.Field.label)
            #expect(issue.path == expected)
            #expect(issue.path.description == "$.root.props.values[1].label")
        }
    }

    @Test
    func `the standard schema includes all six elements and allows missing heatmap observations`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()

        // When
        let data = try catalog.jsonSchema()
        let schema = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let types = try #require(schema["$defs"] as? [String: Any])

        // Then
        for key in ["row", "grid", "sparkline", "trend", "donutChart", "heatmap"] {
            #expect(types["component-" + key] != nil)
        }
        let heatmap = try #require(types["component-heatmap"])
        let json = try JSONSerialization.data(withJSONObject: heatmap)
        #expect(String(data: json, encoding: .utf8)?.contains(#""type":"null""#) == true)
    }

    @Test
    func `a missing observation stays distinct from zero after decoding`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"heatmap","props":{"title":"By hour","columns":["12","13","14"],
          "rows":[{"label":"Mon","values":[null,0,50]}],"minimum":0,"maximum":100}}}
        """

        // When
        let decoded = try ComponentCatalog<ReplyComponent>.readOnly().decode(Data(json.utf8))

        // Then
        guard case let .chart(.heatmap(result)) = decoded.root.component else {
            Issue.record("Expected a heatmap")
            return
        }
        #expect(result.rows.first?.values == [nil, 0, 50])
        #expect(decoded.issues.isEmpty)
    }

    @Test
    func `an invalid matrix and a negative slice do not hide the valid metric`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"grid","props":{"columns":2},"slots":{"content":[
          {"type":"heatmap","props":{"title":"Score","columns":["a","b"],"rows":[{"label":"x","values":[1]}],"minimum":0,"maximum":2}},
          {"type":"donutChart","props":{"title":"Count","values":[{"label":"a","value":2},{"label":"b","value":-1}]}},
          {"type":"metric","props":{"title":"Total","value":6}}
        ]}}}
        """

        // When
        let report = try ComponentCatalog<ReplyComponent>.readOnly().decode(Data(json.utf8))

        // Then
        let nodes = report.root.content
        guard case .grid = report.root.component, case .chart(.metric) = nodes.first?.component else {
            Issue.record("Expected the valid metric in the grid")
            return
        }
        #expect(nodes.count == 1)
        #expect(report.issues.map(\.path.description) == [
            "$.root.slots.content[0].props.rows[0].values",
            "$.root.slots.content[1].props.values[1].value",
        ])
    }

    @Test(arguments: [
        #"{"type":"grid","props":{"columns":0},"slots":{"content":[{"type":"text","props":{"value":"X"}}]}}"#,
        #"{"type":"sparkline","props":{"title":"Score","values":[1]}}"#,
        #"{"type":"trend","props":{"title":"Score","value":1,"favorable":"up"}}"#,
        #"{"type":"donutChart","props":{"title":"Count","values":[{"label":"a","value":0},{"label":"b","value":0}]}}"#,
        #"{"type":"heatmap","props":{"title":"X","columns":["A"],"rows":[{"label":"Y","values":[3]}],"minimum":0,"maximum":2}}"#,
        #"{"type":"heatmap","props":{"title":"X","columns":["A"],"rows":[{"label":"Y","values":[0]}],"minimum":0,"maximum":0}}"#,
    ])
    func `invalid root values are rejected`(_ node: String) throws {
        // Given
        let json = Data(#"{"version":1,"root":\#(node)}"#.utf8)

        // When
        let result = Result { try ComponentCatalog<ReplyComponent>.readOnly().decode(json) }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }

    @Test(arguments: [280, 390])
    @MainActor
    func `a nested report fits the proposed width`(_ width: Int) throws {
        // Given
        let url = try #require(Bundle.module.url(forResource: "WeeklyReport", withExtension: "json"))
        let data = try Data(contentsOf: url)

        // When
        let report = try ComponentCatalog<ReplyComponent>.readOnly().decode(data)
        let renderer = ImageRenderer(content: DocumentView(document: report, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: CGFloat(width), height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        #expect(report.issues.isEmpty)
        #expect(image.width == width)
        #expect(image.height > 220)
    }
}
