// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import Testing

@Suite("Recovering malformed reports")
struct DecodingTests {
    @Test
    func `nested chart errors keep their full path`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"answer","props":{"headline":"A","chart":{"kind":"unknown"}}},
          {"type":"answer","props":{"headline":"B","chart":{"kind":"metric","title":"T","value":3,"extra":1}}},
          {"type":"answer","props":{"headline":"C","chart":{"kind":"bars","title":"T","values":[
            {"label":"A","value":3},{"label":"B","value":"bad"}]}}},
          {"type":"text","props":{"value":"Ok"}}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.root.content.count == 1)
        #expect(document.issues.map(\.path.description) == [
            "$.root.slots.content[0].props.chart.kind",
            "$.root.slots.content[1].props.chart.extra",
            "$.root.slots.content[2].props.chart.values[1].value",
        ])
    }

    @Test
    func `invalid points and modifiers are skipped with their precise locations`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"barChart","props":{"title":"By topic","values":[{"label":"A","value":"eight"}]}},
          {"type":"text","props":{"value":"Summary"},"modifiers":[
            {"type":"padding","props":{"value":-1}},
            {"type":"cornerRadius","props":{"value":8}}
          ]},
          {"type":"unknown"}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        let nodes = document.root.content
        guard case .column = document.root.component,
              case let .text(text) = nodes.first?.component,
              case let .cornerRadius(radius) = nodes.first?.modifiers.last
        else {
            Issue.record("Expected the valid text and corner radius")
            return
        }
        #expect(nodes.count == 1)
        #expect(radius.value == 8)
        #expect(text.value == "Summary")
        #expect(document.issues.map(\.path.description) == [
            "$.root.slots.content[0].props.values[0].value",
            "$.root.slots.content[1].modifiers[0].props.value",
            "$.root.slots.content[2].type",
        ])
    }

    @Test
    func `tabs accept only named pages with valid content`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"tabs","slots":{"content":[
          {"type":"text","props":{"value":"Misplaced"}},
          {"type":"tab","props":{"title":"Day"},"modifiers":[{"type":"padding","props":{"value":3}}],
           "slots":{"content":[{"type":"metric","props":{"title":"Total","value":0}}]}}
        ]}}}
        """

        // When
        let result = try ComponentCatalog<ReplyComponent>.readOnly().decode(Data(json.utf8))

        // Then
        let pages = result.root.content
        guard case .tabs = result.root.component else {
            Issue.record("Expected tabs")
            return
        }
        #expect(pages.compactMap { ($0.component.element as? ReportTab)?.title } == ["Day"])
        #expect(result.issues.map(\.path.description) == [
            "$.root.slots.content[0].type",
            "$.root.slots.content[1].modifiers",
        ])
    }

    @Test(arguments: [
        #"{"version":2,"root":{"type":"text","props":{"value":"a"}}}"#,
        #"{"version":1,"root":{"type":"tabs","slots":{"content":[]}}}"#,
        #"{"version":1,"root":{"type":"barChart","props":{"title":"Empty","values":[]}}}"#,
        #"{"version":1,"root":{"type":"metric","props":{"title":"Missing number"}}}"#,
        #"{"version":1,"root":{"type":"text","props":{"value":false}}}"#,
    ])
    func `a broken root cannot be presented as a valid answer`(_ json: String) throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()

        // When
        let result = Result { try catalog.decode(Data(json.utf8)) }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }
}
