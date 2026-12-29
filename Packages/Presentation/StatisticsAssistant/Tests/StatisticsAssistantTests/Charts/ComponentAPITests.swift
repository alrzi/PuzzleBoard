// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import Testing

struct ComponentAPITests {
    @Test
    func `registered types match the typed document`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"metric","props":{"title":"Week","value":5}},
          {"type":"text","props":{"value":"Total"}}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))
        let children = document.root.content

        // Then
        guard case .column = document.root.component,
              case let .chart(.metric(metric)) = children.first?.component,
              case let .text(text) = children.last?.component
        else {
            Issue.record("Unexpected layout")
            return
        }
        #expect(metric.title == "Week")
        #expect(metric.value == 5)
        #expect(text.value == "Total")
        #expect(AnalyticsChart.componentTypes.contains { $0 == Metric.self })
        #expect(document.issues.isEmpty)
    }
}
