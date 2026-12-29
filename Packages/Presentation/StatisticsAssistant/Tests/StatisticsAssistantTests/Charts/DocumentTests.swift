// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@Suite("Report documents")
struct DocumentTests {
    @Test
    func `copying a document preserves its identity and decoding creates a new one`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let url = try #require(Bundle.module.url(forResource: "WeeklyReport", withExtension: "json"))
        let data = try Data(contentsOf: url)
        let document = try catalog.decode(data)

        // When
        let copy = document
        let reopened = try catalog.decode(data)

        // Then
        #expect(copy.id == document.id)
        #expect(reopened.id != document.id)
    }

    @Test
    func `decoding preserves tab titles and modifier order`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let url = try #require(Bundle.module.url(forResource: "WeeklyReport", withExtension: "json"))

        // When
        let document = try catalog.decode(Data(contentsOf: url))

        // Then
        #expect(document.issues.isEmpty)
        guard case .card = document.root.component, let tabs = document.root.content.first,
              case .tabs = tabs.component
        else {
            Issue.record("Expected a card with tabs")
            return
        }
        let pages = tabs.content
        #expect(pages.compactMap { ($0.component.element as? ReportTab)?.title } == ["По темам", "По дням"])
        guard let metric = pages.first?.content.first, case .chart(.metric) = metric.component,
              metric.modifiers.count == 3,
              case .padding = metric.modifiers[0],
              case .background = metric.modifiers[1],
              case .cornerRadius = metric.modifiers[2]
        else {
            Issue.record("Expected padding, background and corner radius on the metric")
            return
        }
    }
}
